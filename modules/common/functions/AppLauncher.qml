pragma Singleton
import Quickshell
import qs.services
import qs.modules.common

/**
 * Launches apps through Hyprland, so that misc:initial_workspace_tracking
 * opens them on the workspace they were launched from.
 */
Singleton {
    id: root

    function shellQuote(arg) {
        return "'" + String(arg).replace(/'/g, "'\\''") + "'";
    }

    function run(command, workingDirectory) {
        const args = Array.from(command);
        if (WM.compositor === "niri") {
            Quickshell.execDetached({ command: args, workingDirectory: workingDirectory || "" });
            return;
        }
        const cd = workingDirectory ? `cd ${root.shellQuote(workingDirectory)}; ` : "";
        const line = cd + "exec " + args.map(root.shellQuote).join(" ");
        // JSON string escapes are valid in Lua string literals for these inputs
        Quickshell.execDetached(["hyprctl", "dispatch", `hl.dsp.exec_cmd(${JSON.stringify(line)})`]);
    }

    // Desktop entry for a window class / pinned app id.
    // Reading applications.values makes bindings update once entries finish loading.
    function findEntry(appId) {
        const entries = DesktopEntries.applications.values;
        if (!appId) return null;
        const entry = DesktopEntries.heuristicLookup(appId);
        if (entry) return entry;
        // e.g. class "waterfox" -> id "net.waterfox.waterfox"
        const name = appId.toLowerCase();
        return entries.find(e => e.id.toLowerCase().split(".").pop() === name) ?? null;
    }

    // Accepts a DesktopEntry or a DesktopAction
    function launch(entry) {
        if (!entry) return;
        root.run(entry.command, entry.workingDirectory);
    }
}
