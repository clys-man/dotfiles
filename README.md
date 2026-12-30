# Dotfiles

Personal configurations managed with chezmoi, using Catppuccin Mocha with a blue accent.

## Included configurations

- Hyprland, Hypridle, Hyprlock, Hyprpaper, Hyprtoolkit and Kanshi.
- Quickshell bar, notifications, calendar, agenda, weather, audio, network, Bluetooth, display and power widgets, including Python helpers and SVG icons.
- Fuzzel, Alacritty, Zsh, Starship, tmux, Neovim, btop, bat, LazyGit, LazyDocker, gh-dash, and helper scripts for screenshots (grim, slurp, satty) and clipboard history (cliphist, wl-clipboard).
- GTK 3/4, local Catppuccin theme assets, Qt environment settings and desktop portal preferences.
- VS Code settings and keybindings, OpenCode theme settings and Firefox theme overrides for the personal and work profiles.
- Existing Waybar, SwayNC and Wlogout configurations, retained for optional use.
- Wallpapers and MIME application associations.

Home directory paths use chezmoi templates. Monitor names in Kanshi and Firefox profile names remain specific to this setup and may need adjustment on another machine.

## Restore

Install chezmoi and the applications you use, then clone this repository and run:

```sh
chezmoi --source "$HOME/Projects/personal/dotfiles" diff
chezmoi --source "$HOME/Projects/personal/dotfiles" apply
```

To make this checkout the default source, set `sourceDir` in `~/.config/chezmoi/chezmoi.toml` to its absolute path.

Quickshell uses PipeWire/WirePlumber, NetworkManager, BlueZ, brightnessctl and powerprofilesctl. Its settings buttons launch pavucontrol, nm-connection-editor and bluetui; system metrics launch btop in Alacritty.

Agenda and weather integration also require GNOME Calendar's calendar service, Evolution Data Server, GNOME Online Accounts, GNOME Weather, Python GObject bindings, GWeather 4 and optionally GeoClue. Google accounts and the weather location must be configured locally. These account credentials and GNOME settings databases are not stored here.

Firefox includes Mocha Blue overrides for both its browser interface (`userChrome.css`) and internal pages (`userContent.css`) in the personal and work profiles. Restart Firefox after applying CSS changes. These profiles enable `toolkit.legacyUserProfileCustomizations.stylesheets` through `user.js`.

After installing or changing the bat theme, rebuild its cache with `bat cache --build`. The bat and btop configurations select their renamed Blue themes.

Tmux uses Catppuccin Mocha v2.3.2 while preserving the original statusline layout. Install the theme plugin before loading the tmux configuration (plugin installations are excluded from this repository):

```sh
git clone --depth 1 --branch v2.3.2 https://github.com/catppuccin/tmux.git "$HOME/.config/tmux/plugins/catppuccin/tmux"
tmux source-file "$HOME/.config/tmux/tmux.conf"
```

Tmux plugins are managed by TPM. With TPM installed at `~/.tmux/plugins/tpm`, install the configured plugins using `~/.tmux/plugins/tpm/bin/install_plugins`, then reload the configuration. The plugins include tmux-resurrect, tmux.nvim, tmux-continuum, tmux-fzf, tmux-thumbs, tmux-yank and tmux-open. Continuum loads after the statusline, saves every 15 minutes and restores on server startup.

Install `fzf`, Rust/Cargo (to build tmux-thumbs), `wl-clipboard` for Wayland copying, and `xdg-utils` for opening links. Build tmux-thumbs once with:

```sh
cargo build --release --locked --manifest-path "$HOME/.config/tmux/plugins/tmux-thumbs/Cargo.toml"
```

The prefix is `Ctrl+a`: use prefix then `F` for tmux-fzf, prefix then `Space` for tmux-thumbs, and prefix then `[` for copy mode. In copy mode, select with `Space`, copy with `y`, or open the selection with `o`.

The repository does not install applications or reproduce their account connections.

## Server profile

On openSUSE MicroOS (detected through `/etc/os-release`), the same `chezmoi apply` installs only terminal configuration: Zsh, Starship, tmux, Git, bat, btop, LazyGit and a plugin-free Neovim. `.chezmoiignore` skips everything else. New desktop configurations must be added to that list.

The server Zsh and Neovim files are in `.chezmoitemplates`. Zsh and tmux plugins are pinned to commits in `.chezmoiexternal.toml.tmpl`, so TPM, zinit and Oh My Zsh are not needed there.

A peach `homelab` label in the Starship prompt and tmux status bar tells the server apart from the desktop.

`starship.toml`, `nvim/init.lua` and `tmux/workspace.conf` are templates; use `chezmoi edit` for them, because `re-add` skips templates.

## Update

```sh
chezmoi re-add
chezmoi diff
git -C "$HOME/Projects/personal/dotfiles" status --short
```

`re-add` updates managed files while preserving templates. For a changed template, edit the source with `chezmoi edit PATH` and check `chezmoi diff`. Add new configuration files individually with `chezmoi add --secrets=error PATH`.

Caches, logs, plugin installations, browser history, notification history and credentials are excluded from the tracked configuration selection.
