// Apply with PlasmaShell.evaluateScript. Native Plasma 6 panels; no extra daemon.
// Reuse the original task widget and move existing widgets to preserve settings.
var allPanels = panels();
var dock = null;
for (var i = 0; i < allPanels.length; i++) {
    var widgets = allPanels[i].widgets();
    for (var j = 0; j < widgets.length; j++) {
        if (widgets[j].type === "org.kde.plasma.icontasks" && allPanels[i].location === "bottom") {
            dock = allPanels[i];
            break;
        }
    }
    if (dock) break;
}
if (!dock) throw new Error("No bottom icons-only task panel found; no changes made.");

var screen = dock.screen;
var top = null;
for (var i = 0; i < allPanels.length; i++) {
    allPanels[i].currentConfigGroup = ["General"];
    if (allPanels[i].screen === screen && allPanels[i].readConfig("MacStyleRole", "") === "topbar") {
        top = allPanels[i];
        break;
    }
}
if (!top) top = new Panel;
top.screen = screen;
top.location = "top";
top.height = 32;
top.lengthMode = "fill";
top.alignment = "center";
top.offset = 0;
top.floating = false;
top.hiding = "none";
top.currentConfigGroup = ["General"];
top.writeConfig("MacStyleRole", "topbar");

var original = dock.widgets();
function moveFromDock(type) {
    for (var i = 0; i < original.length; i++) {
        if (original[i].type === type) return top.addWidget(original[i]);
    }
    return null;
}
function topHas(type) {
    var widgets = top.widgets();
    for (var i = 0; i < widgets.length; i++) if (widgets[i].type === type) return true;
    return false;
}
moveFromDock("org.kde.plasma.kickoff");
if (!topHas("org.kde.plasma.appmenu")) top.addWidget("org.kde.plasma.appmenu");
if (!topHas("org.kde.plasma.panelspacer")) {
    var spacer = top.addWidget("org.kde.plasma.panelspacer");
    spacer.currentConfigGroup = ["General"];
    spacer.writeConfig("expanding", true);
}
moveFromDock("org.kde.plasma.pager");
moveFromDock("org.kde.plasma.marginsseparator");
moveFromDock("org.kde.plasma.systemtray");
moveFromDock("org.kde.plasma.digitalclock");
moveFromDock("org.kde.plasma.showdesktop");

// Moving existing applets can retain their old indices; order explicitly so
// the expanding spacer puts status controls and the clock on the right.
var order = ["org.kde.plasma.kickoff", "org.kde.plasma.appmenu",
    "org.kde.plasma.panelspacer", "org.kde.plasma.pager",
    "org.kde.plasma.marginsseparator", "org.kde.plasma.systemtray",
    "org.kde.plasma.digitalclock", "org.kde.plasma.showdesktop"];
var topWidgets = top.widgets();
for (var i = order.length - 1; i >= 0; i--) {
    for (var j = 0; j < topWidgets.length; j++) {
        if (topWidgets[j].type === order[i]) topWidgets[j].index = 0;
    }
}

dock.location = "bottom";
dock.height = 56;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.offset = 0;
dock.floating = true;
dock.hiding = "autohide";
dock.currentConfigGroup = ["General"];
dock.writeConfig("MacStyleRole", "dock");
// Attention from background apps must not hold an auto-hide dock open.
var dockWidgets = dock.widgets();
for (var i = 0; i < dockWidgets.length; i++) {
    if (dockWidgets[i].type === "org.kde.plasma.icontasks") {
        dockWidgets[i].currentConfigGroup = ["General"];
        dockWidgets[i].writeConfig("unhideOnAttention", false);
        if (typeof dockWidgets[i].reloadConfig === "function") dockWidgets[i].reloadConfig();
    }
}
print("Top bar: " + top.id + "; auto-hide dock: " + dock.id + "; screen: " + screen);
