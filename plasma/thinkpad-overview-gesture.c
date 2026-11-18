// Add three-finger swipe-up -> KWin Overview on KDE Wayland.
// Read only the named touchpad, never grab input, never synthesize keys.
#include <errno.h>
#include <fcntl.h>
#include <gio/gio.h>
#include <libinput.h>
#include <linux/input.h>
#include <math.h>
#include <poll.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <unistd.h>

#define DEVICE "/dev/input/by-path/platform-i8042-serio-1-event-mouse"
#define NAME "ETPS/2 Elantech Touchpad"

static int open_device(const char *path, int flags, void *data)
{
    (void)flags;
    (void)data;
    struct stat requested, allowed;
    if (stat(path, &requested) < 0 || stat(DEVICE, &allowed) < 0 ||
        !S_ISCHR(requested.st_mode) || requested.st_rdev != allowed.st_rdev) return -EACCES;
    int fd = open(path, O_RDONLY | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0) return -errno;
    char name[256] = {0};
    if (ioctl(fd, EVIOCGNAME(sizeof(name)), name) < 0 || strcmp(name, NAME) != 0) {
        close(fd);
        return -ENODEV;
    }
    return fd;
}

static void close_device(int fd, void *data)
{
    (void)data;
    close(fd);
}

static bool is_swipe_up(int fingers, double dx, double dy, bool cancelled)
{
    // Unaccelerated deltas use normalized 1000-dpi units; 30 is about 0.8 mm.
    return fingers == 3 && !cancelled && dy <= -30 && -dy > fabs(dx) * 1.5;
}

static bool claim_swipe(int fingers, double dx, double dy, bool cancelled, bool *triggered)
{
    if (*triggered || !is_swipe_up(fingers, dx, dy, cancelled)) return false;
    *triggered = true;
    return true;
}

static void overview(GDBusConnection *bus)
{
    GError *error = NULL;
    GVariant *reply = g_dbus_connection_call_sync(bus, "org.kde.kglobalaccel",
        "/component/kwin", "org.kde.kglobalaccel.Component", "invokeShortcut",
        g_variant_new("(s)", "Overview"), NULL, G_DBUS_CALL_FLAGS_NONE,
        2000, NULL, &error);
    if (reply) {
        g_variant_unref(reply);
        puts("Three-finger swipe up: requested Overview");
    } else {
        fprintf(stderr, "Overview request failed: %s\n", error->message);
        g_error_free(error);
    }
}

int main(int argc, char **argv)
{
    if (argc == 2 && strcmp(argv[1], "--self-test") == 0) {
        if (!is_swipe_up(3, 3, -45, false) ||
            is_swipe_up(4, 10, -160, false) ||
            is_swipe_up(3, 180, -160, false) ||
            is_swipe_up(3, 0, 160, false) ||
            is_swipe_up(3, 0, -20, false) ||
            is_swipe_up(3, 0, -160, true)) return 1;
        bool triggered = false;
        if (claim_swipe(3, 0, -20, false, &triggered) || triggered ||
            !claim_swipe(3, 0, -45, false, &triggered) || !triggered ||
            claim_swipe(3, 0, -65, false, &triggered) ||
            claim_swipe(3, 0, -200, true, &triggered)) return 1;
        triggered = false; // A new gesture can trigger again.
        if (!claim_swipe(3, 0, -160, false, &triggered)) return 1;
        puts("Gesture classification and one-trigger-per-swipe self-tests passed");
        return 0;
    }
    setvbuf(stdout, NULL, _IOLBF, 0);
    GError *error = NULL;
    GDBusConnection *bus = g_bus_get_sync(G_BUS_TYPE_SESSION, NULL, &error);
    if (!bus) {
        fprintf(stderr, "Session bus: %s\n", error->message);
        g_error_free(error);
        return 1;
    }
    const struct libinput_interface iface = {
        .open_restricted = open_device, .close_restricted = close_device
    };
    struct libinput *li = libinput_path_create_context(&iface, NULL);
    if (!li) return 1;
    struct libinput_device *device = libinput_path_add_device(li, DEVICE);
    if (!device || !libinput_device_has_capability(device, LIBINPUT_DEVICE_CAP_GESTURE)) {
        fprintf(stderr, "Cannot open gesture-capable ThinkPad touchpad: %s\n", DEVICE);
        libinput_unref(li);
        g_object_unref(bus);
        return 1;
    }
    printf("Listening to %s only; three-finger swipe up opens Overview\n", NAME);
    struct pollfd pfd = {.fd = libinput_get_fd(li), .events = POLLIN};
    int fingers = 0;
    double dx = 0, dy = 0;
    bool removed = false;
    bool triggered = false;
    while (!removed && libinput_dispatch(li) == 0) {
        struct libinput_event *event;
        while ((event = libinput_get_event(li))) {
            enum libinput_event_type type = libinput_event_get_type(event);
            if (type == LIBINPUT_EVENT_GESTURE_SWIPE_BEGIN) {
                struct libinput_event_gesture *g = libinput_event_get_gesture_event(event);
                fingers = libinput_event_gesture_get_finger_count(g);
                dx = dy = 0;
                triggered = false;
            } else if (type == LIBINPUT_EVENT_GESTURE_SWIPE_UPDATE) {
                struct libinput_event_gesture *g = libinput_event_get_gesture_event(event);
                dx += libinput_event_gesture_get_dx_unaccelerated(g);
                dy += libinput_event_gesture_get_dy_unaccelerated(g);
                // Trigger while moving, not after waiting for finger release.
                if (claim_swipe(fingers, dx, dy, false, &triggered)) overview(bus);
            } else if (type == LIBINPUT_EVENT_GESTURE_SWIPE_END) {
                struct libinput_event_gesture *g = libinput_event_get_gesture_event(event);
                if (claim_swipe(fingers, dx, dy, libinput_event_gesture_get_cancelled(g), &triggered)) overview(bus);
                fingers = 0;
            } else if (type == LIBINPUT_EVENT_DEVICE_REMOVED) {
                removed = true;
            }
            libinput_event_destroy(event);
        }
        if (removed) break;
        int result;
        do { result = poll(&pfd, 1, -1); } while (result < 0 && errno == EINTR);
        if (result < 0 || (pfd.revents & (POLLERR | POLLHUP | POLLNVAL))) break;
    }
    libinput_unref(li);
    g_object_unref(bus);
    return 1; // Restart and reopen after device removal or errors.
}
