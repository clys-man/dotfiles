# Desktop integrations

- Super + physical key below Esc (keycode 49), or Super + F12: show/hide the drop-down Alacritty. Its shell keeps running while hidden. Closing it ends that shell; the next shortcut creates another.
- Super + Ctrl + L: cycle current normal workspace through dwindle, scrolling, floating. Modes persist in ~/.local/state/hypr/workspace-layouts.tsv. Existing floating windows are retained when returning to tiling. No dock/titlebar replacement is installed.
- Super + comma: invoke default/single action on the newest live notification; show the center if multiple actions; dismiss if no actions.
- Super + Alt + comma: dismiss newest notification.
- Super + Ctrl + comma: open/close notification center.
- Super + Ctrl + Alt + comma: toggle do not disturb. Also available in notification center and by right-clicking the bell.
- Super + Ctrl + W: network panel. A detected captive portal produces an actionable notification, yellow network indicator and login/recheck buttons. Uses existing NetworkManager connectivity checks. Login opens a fixed HTTP connectivity page that the network can redirect; no login pages are opened automatically.

Implementation: ~/.config/hypr/desktop-integrations.lua and Quickshell components.
Original configuration backup: ~/.local/state/desktop-integrations-backup/{hypr,quickshell}.
Changes are mirrored in ~/Projects/personal/dotfiles.
