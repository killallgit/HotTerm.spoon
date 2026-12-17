# HotTerm

Hotkey terminal for macOS, using Hammerspoon.

Assign your terminal to all desktops (Dock > Options > Assign To > All Desktops), then:

```lua
local hotTerm = hs.loadSpoon("HotTerm")
hotTerm.bundleID = "net.kovidgoyal.kitty"
hotTerm.height = 2 / 3
hotTerm.args = { "--title", "HotTerm", "-o", "remember_window_size=no" }
hotTerm:bindHotkeys({ toggle = { { "cmd", "alt" }, "space" } })
```
