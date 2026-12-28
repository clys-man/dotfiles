import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Scope {
    id: portal
    readonly property bool required: Networking.connectivity === NetworkConnectivity.Portal
    function open() {
        // Plain HTTP allows the network's login redirect. Never execute its response.
        Quickshell.execDetached(["xdg-open", "http://ping.archlinux.org/nm-check.txt"]);
    }
    function announce() {
        if (required && !notice.running) notice.running = true;
    }
    onRequiredChanged: announce()
    Component.onCompleted: announce()
    Process {
        id: notice
        command: ["notify-send", "--app-name=Network", "--expire-time=0", "--wait", "--action=open=Open sign-in", "Network sign-in required", "Open the network panel or use this notification to sign in."]
        stdout: SplitParser { onRead: data => { if (data.trim() === "open" && portal.required) portal.open(); } }
    }
    // NetworkManager updates connectivity over D-Bus; only recheck while gated.
    Timer { interval: 15000; running: portal.required; repeat: true; onTriggered: Networking.checkConnectivity() }
}
