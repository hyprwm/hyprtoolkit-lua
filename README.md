## hyprtoolkit-lua

Lua 5.5 bindings for [Hyprtoolkit](https://github.com/hyprwm/hyprtoolkit). The
bindings use the Lua C API directly and can be used either as a native Lua
module or through the included script runner.

## Building

```sh
cmake -S . -B build -DBUILD_TESTING=ON
cmake --build build
ctest --test-dir build --output-on-failure
```

Deps:
- hyprtoolkit
- Lua 5.5
- libdrm
- CMake
- pkg-config

The build produces:

- `hyprtoolkit-lua`: the C++ library;
- `hyprtoolkit.so`: the module loaded by `require("hyprtoolkit")`;
- `hyprtoolkit-lua`: a script runner which preloads the module globally.

The module is installed to `${CMAKE_INSTALL_LIBDIR}/lua/5.5`. A Nix package and
development shell are also available from the flake.

## Example

```lua
local ht = require("hyprtoolkit")

local backend, err = ht.Backend.create()
assert(backend, err)

local window = assert(ht.WindowBuilder.begin()
    :app_title("Hyprtoolkit Lua")
    :app_class("hyprtoolkit-lua-example")
    :preferred_size(ht.vec2(420, 160))
    :commence())

local button = ht.ButtonBuilder.begin()
    :label("Close")
    :on_main_click(function()
        window:close()
        backend:destroy()
    end)
    :commence()

window:root():add_child(button)
window:open()
backend:enter_loop()
```

## API overview

Construct values with `vec2`, `dynamic_size`, `font_size`, `color`,
`no_animation`, `bezier_animation`, and `spring_animation`. Animation presets
are available under `Animation.slow`, `medium`, `fast`, `snappy`, and `bouncy`.

Functions, methods, and fields are named in `snake_case`. The following builders
use the fluent option names of their Hyprtoolkit C++ counterparts, e.g.
`fontSize` becomes `font_size`:

- `TextBuilder`, `RectangleBuilder`, `CheckboxBuilder`, `ProgressBarBuilder`;
- `ScrollAreaBuilder`, `SpinboxBuilder`, `SliderBuilder`, `ComboboxBuilder`;
- `ButtonBuilder`, `TextboxBuilder`, `RowLayoutBuilder`, `ColumnLayoutBuilder`;
- `ImageBuilder`, `NullBuilder`, `LineBuilder`, and `WindowBuilder`.

Call `:commence()` to obtain an element or window. Elements expose the common
layout, visibility, measuring, input, animation, child-management, and rebuild
methods. Concrete element operations such as `set_text`, `set_state`,
`set_value`, `set_scroll`, `ensure_visible`, `set_current`, and `focus`
validate the element type at runtime.

Mouse button callbacks receive `(button, down, pos, mod_mask, click_count)`,
and axis callbacks `(axis, delta, value120, source)`. A window key filter set
with `set_key_filter` consumes a key by returning `true`.

Other entry points include:

- `Backend.create()`, one-shot and repeating timers, idles, file-descriptor
  callbacks, logging, outputs, system icons, palettes, and session locking;
- `Palette.empty()` with `color`, `set_color`, `var`, and `set_var`;
- `RadioGroup.create()`; passing `nil` to `set_selected` clears the selection;
- `Markup.escape(text)` and `DesktopMethods.open_link(url)`, which returns
  `true` or `nil` and an error;
- connection objects returned by signals, with `connected()` and
  `disconnect()`.

Spinbox, combobox, and `insert_child` indexes are one-based in Lua. Textbox
cursor and selection positions, including those passed to `set_selection`, are
zero-based UTF-8 byte offsets, matching Hyprtoolkit; `-1` denotes no selection.
Boxes are tables with `x`, `y`, `w`, and `h` fields.

## Callback and lifetime rules

- Keep signal connection objects alive for as long as the listener is needed.
  Dropping or disconnecting a connection removes the listener.
- Callbacks execute on the main Lua thread and cannot yield, including
  callbacks registered from a coroutine.
- Clear persistent callbacks with the corresponding setter and `nil`, and
  disconnect signal callbacks which capture their own connection. Capturing an
  owning element or connection in its callback can otherwise create an
  ownership cycle.
- `add_timer` timers fire once and `add_repeating_timer` timers fire until
  cancelled. `cancel()` releases their Lua callback immediately.
- Close windows and release backend-dependent resources before destroying the
  backend. Once destroyed, that backend cannot be recreated in the same Lua
  state and backend-dependent wrappers reject further method calls.

Callback errors are caught and written to standard error instead of unwinding
through Hyprtoolkit.
