# CLAUDE.md

NixOS flake for two hosts, `ryzen-desktop` and `inspiron-15`, with Home Manager wired in as a NixOS module. The desktop is Hyprland with Dux Shell (DMS, formerly DankMaterialShell) on top.

## Commands

```bash
sudo nixos-rebuild switch --flake .#$(hostname)   # rebuild and switch
nix flake check                                   # preferred over nixos-rebuild build for checking eval
nix flake update
alejandra .                                       # formatter; a project hook also runs it on every .nix edit
```

## Things the code doesn't make obvious

- **Hyprland config is Lua.** Home Manager renders `settings` into `hl.*` calls and appends `home/modules/hyprland/hyprland.lua` verbatim. Monitors, `env`, devices and `autostart` stay in `settings` so `home/<host>.nix` can extend them, since lists merge across modules. The Lua API has no `exec-once`: `autostart` uses the `_var` form, which `hyprland.lua` loops over in its `hyprland.start` hook.
- **The workspace overview is not DMS's.** It's the standalone `quickshell-overview` input, symlinked into `~/.config/quickshell/overview`, run as its own daemon (`qs -c overview`) and toggled with Super+Tab. DMS's overview is broken on Hyprland (a focus-grab race with workspace dispatch) and hyprtasking was unreliable too, so don't suggest switching back without a strong reason. Its `config.json` is not in git.
- **Theming comes from matugen,** which DMS runs on every wallpaper change. Templates live in `home/modules/matugen/files/templates/`; `quickshell-colors.qml` is the one that colors the overview. Stylix was removed and there's no base16 layer.
- **Login screen** is Dux Greeter on greetd, running inside its own throwaway Hyprland. `configHome = "/home/panos"` copies the live DMS settings into `/var/lib/dms-greeter` so the greeter matches the desktop theme.

## Fetching upstream docs

These tools move fast, so fetch their docs from the source repos with `gh` instead of WebFetch or memory. The repos keep docs as Markdown/MDX, so `gh api` returns clean text.

```bash
gh api repos/<owner>/<repo>/git/trees/<branch>?recursive=1 --jq '.tree[] | select(.type=="blob") | .path' | grep <topic>
gh api repos/<owner>/<repo>/contents/<path> --jq '.content' | base64 -d
gh search code --repo <owner>/<repo> "<query>" --limit 30
```

| Topic | Repo | Branch | Notes |
|---|---|---|---|
| Dux Shell (DMS): IPC, settings, greeter, dgop | `duxlabs-dev/dux-docs` | `master` | Formerly `AvengeMedia/DankLinux-Docs`. Most useful page: `docs/dms/keybinds-ipc.mdx`. |
| Hyprland config syntax (Lua since 0.55) | `hyprwm/hyprland-wiki` | `main` | Pages under `content/Configuring/`. Old hyprlang docs are at `wiki.hypr.land/0.54.0/`. |
| Hyprland example config | `hyprwm/Hyprland` | `main` | `example/hyprland.lua` is the canonical reference for current syntax. |
| Home Manager Hyprland options | `nix-community/home-manager` | `master` | `modules/services/window-managers/hyprland/` (`default.nix` for options, `lib.nix` for the Lua renderer). |
| Quickshell | `quickshell-mirror/quickshell` | `master` | QML types and IPC. |

Memory may point at one of these for a topic. Treat that as a starting point and re-fetch before quoting specifics.
