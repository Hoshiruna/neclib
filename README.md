# neclib

Lua libraries for LuaSTG Retro.

## Modular library

Use the repository root as the Lua module root. With `./?.lua` on `package.path` from that directory, `require("neclib")` loads [`neclib.lua`](neclib.lua). The Lua modules are in [`neclib/`](neclib/) and the shaders are in [`shader/`](shader/).

## Legacy THlib

Deploy the contents of [`legacy/`](legacy/) at the root of the existing LuaSTG Retro framework. Keep `THlib/`, `lib/`, `plus/`, and `cjson/` next to the entry scripts so the original script paths still resolve. The host framework supplies the configuration, `foundation` modules, and assets.

- [`legacy/core.lua`](legacy/core.lua) initializes the framework.
- [`legacy/neclib.lua`](legacy/neclib.lua) loads THlib after framework initialization.
- [`legacy/launcher.lua`](legacy/launcher.lua) is the launcher script loaded by `core.lua` in launcher mode.
