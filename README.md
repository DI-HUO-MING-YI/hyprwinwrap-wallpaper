# hyprwinwrap-wallpaper

Modified [hyprwinwrap](https://github.com/hyprwm/hyprland-plugins/tree/main/hyprwinwrap) plugin for Hyprland that renders windows at `RENDER_POST_WALLPAPER` stage instead of `RENDER_PRE_WINDOWS`.

## Why?

The original hyprwinwrap renders at `RENDER_PRE_WINDOWS`, which is **after** layer-shell surfaces like waybar. This means wallpaper windows can cover waybar and other background layers.

This modified version renders at `RENDER_POST_WALLPAPER`, which is:
- After the desktop background
- Before layer-shell bottom/background layers (waybar, etc.)
- Before normal windows

This is the correct layer for wallpaper applications like Wallpaper Engine.

## Hyprland Render Stages

```
RENDER_PRE             <- Before GL context
RENDER_BEGIN           <- Just when rendering begins
RENDER_POST_WALLPAPER  <- After background, before layer-shell (WE USE THIS)
RENDER_PRE_WINDOWS     <- After layer-shell (original hyprwinwrap uses this)
RENDER_POST_WINDOWS    <- After windows
RENDER_POST            <- After everything
```

## Build & Install

```bash
./build.sh
```

The script will:
1. Build the plugin
2. Ask if you want to replace hyprpm's hyprwinwrap or install separately
3. Show config example

## Configuration

In `~/.config/hypr/hyprland.conf`:

```ini
plugin {
    hyprwinwrap {
        # Match Wallpaper Engine's WorkerW window by title
        title = WineWallpaper
    }
}
```

## Usage with Wallpaper Engine + Proton

This plugin works with the modified Wine/Proton that creates a `WineWallpaper` window for Wallpaper Engine to render into. The window is an XWayland window, and this plugin captures it and renders it at the correct layer.

## Restoring Original

If you installed by replacing hyprpm's version:

```bash
sudo cp /var/cache/hyprpm/$USER/hyprland-plugins/hyprwinwrap.so.orig \
        /var/cache/hyprpm/$USER/hyprland-plugins/hyprwinwrap.so
hyprpm reload
```

Or just run `hyprpm update` to get the original back.
