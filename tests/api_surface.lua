local ht = assert(hyprtoolkit)

assert(type(ht.version) == "string")
assert(ht.HT_SIZE_ABSOLUTE == 0)
assert(ht.HT_SIZE_PERCENT == 1)
assert(ht.HT_SIZE_AUTO == 2)
assert(ht.HT_WINDOW_TOPLEVEL == 0)
assert(ht.HT_MODIFIER_CTRL == 4)
assert(ht.HT_POINTER_PROGRESS > ht.HT_POINTER_MOVE)
assert(ht.HT_LAYOUT_ALIGN_STRETCH == 3)
assert(ht.HT_LAYOUT_JUSTIFY_SPACE_BETWEEN == 3)
assert(ht.HT_LAYER_OVERLAY == 3)
assert(ht.HT_LAYER_ANCHOR_ALL == 15)
assert(ht.HT_LAYER_KEYBOARD_ON_DEMAND == 2)

local vector = ht.vec2(12.5, -4)
assert(vector.x == 12.5 and vector.y == -4)
assert(vector[1] == vector.x and vector[2] == vector.y)

local size = ht.dynamic_size(ht.HT_SIZE_PERCENT, ht.HT_SIZE_ABSOLUTE, vector)
assert(type(size) == "userdata")
assert(type(ht.DynamicSize.new(ht.HT_SIZE_AUTO, ht.HT_SIZE_AUTO, 1, 1)) == "userdata")
assert(type(ht.font_size(ht.HT_FONT_TEXT, 1.5)) == "userdata")

local color = ht.color(0xFF336699)
assert(color:get_as_hex() == 0xFF336699)
assert(math.abs(color.r - 0.2) < 0.01)
assert(math.abs(color.g - 0.4) < 0.01)
assert(math.abs(color.b - 0.6) < 0.01)
assert(color.a == 1)
assert(color:strip_a().a == 1)
assert(type(color:brighten(0.1)) == "userdata")
assert(type(color:darken(0.1)) == "userdata")
assert(type(color:mix(ht.color(0, 0, 0, 1), 0.5)) == "userdata")
assert(type(color:as_rgb()) == "table")
assert(type(color:as_oklab()) == "table")
assert(type(color:as_hsl()) == "table")
assert(not pcall(function()
    color.r = 0
end))
assert(not pcall(function()
    ht.color(0 / 0, 0, 0)
end))
assert(not pcall(function()
    ht.LineBuilder.begin():thick(math.maxinteger)
end))
assert(not pcall(function()
    ht.spring_animation({stiffness = math.huge})
end))
assert(not pcall(function()
    ht.RectangleBuilder.begin():commence()
end))

assert(ht.no_animation().type == "none")
assert(ht.bezier_animation(200).type == "bezier")
assert(ht.spring_animation().type == "spring")
assert(not pcall(function()
    ht.Animation.slow.stiffness = 0
end))

for _, name in ipairs({"slow", "medium", "fast", "snappy", "bouncy"}) do
    local preset = ht.Animation[name]
    local copy = ht.spring_animation(preset)

    for _, field in ipairs({"stiffness", "damping", "mass", "value_epsilon", "velocity_epsilon"}) do
        assert(copy[field] == preset[field], name .. "." .. field)
    end
end

local builders = {
    "TextBuilder",
    "RectangleBuilder",
    "CheckboxBuilder",
    "ProgressBarBuilder",
    "ScrollAreaBuilder",
    "SpinboxBuilder",
    "SliderBuilder",
    "ComboboxBuilder",
    "ButtonBuilder",
    "TextboxBuilder",
    "RowLayoutBuilder",
    "ImageBuilder",
    "ColumnLayoutBuilder",
    "NullBuilder",
    "LineBuilder",
}

for _, name in ipairs(builders) do
    assert(type(ht[name]) == "table", name)
    assert(type(ht[name].begin) == "function", name .. ".begin")
    assert(type(ht[name].begin()) == "userdata", name .. " builder")
end

assert(ht.TextBuilder.begin()
    :text("hello")
    :color(color)
    :font_size(ht.font_size(ht.HT_FONT_ABSOLUTE, 14))
    :align(ht.HT_FONT_ALIGN_CENTER)
    :font_family("sans")
    :clamp_size(ht.vec2(100, 30))
    :callback(function() end)
    :no_ellipsize(true)
    :async(false)
    :interactable(true)
    :size(size))

assert(ht.RectangleBuilder.begin()
    :color(function()
        return color
    end)
    :border_color(color)
    :border_gradient({colors = {color, ht.color(0xFFFFFFFF)}, angle = 1.2})
    :rounding(4)
    :border_thickness(1)
    :size(size))

assert(ht.CheckboxBuilder.begin():label("check"):on_toggled(function() end):toggled(true):style(ht.HT_CHECKBOX_STYLE_RADIO):size(size))
assert(ht.ProgressBarBuilder.begin():value(0.5):indeterminate(false):size(size))
assert(ht.ScrollAreaBuilder.begin():scroll_x(true):scroll_y(true):block_user_scroll(false):show_scrollbar(true):on_scrolled(function() end):size(size))
assert(ht.SpinboxBuilder.begin():label("choice"):items({}):on_changed(function() end):fill(true):size(size))
assert(ht.SliderBuilder.begin():min(-1):max(1):val(0):snap_int(false):on_changed(function() end):on_released(function() end):size(size))
assert(ht.ComboboxBuilder.begin():items({"one", "two"}):current_item(2):on_changed(function() end):size(size))
assert(ht.ButtonBuilder.begin()
    :label("button")
    :no_border(true)
    :no_bg(false)
    :accent(true)
    :ellipsize(true)
    :enabled(true)
    :align_text(ht.HT_FONT_ALIGN_LEFT)
    :font_family("sans")
    :font_size(ht.font_size(ht.HT_FONT_TEXT))
    :on_main_click(function() end)
    :on_right_click(function() end)
    :size(size))
do
    local ok, err = pcall(function()
        ht.ButtonBuilder.begin():icon("go-home")
    end)
    assert(not ok and err:find("must be a hyprtoolkit.Icon", 1, true), err)
end
assert(ht.TextboxBuilder.begin()
    :placeholder("type")
    :default_text("")
    :on_text_edited(function() end)
    :on_submit(function() end)
    :on_focus_changed(nil)
    :multiline(false)
    :password(false)
    :eye_icon(true)
    :font_size(ht.font_size(ht.HT_FONT_SMALL))
    :size(size))
assert(ht.RowLayoutBuilder.begin():gap(4):align(ht.HT_LAYOUT_ALIGN_STRETCH):justify(ht.HT_LAYOUT_JUSTIFY_SPACE_BETWEEN):size(size))
assert(ht.ImageBuilder.begin()
    :path("image.svg")
    :a(0.5)
    :fit_mode(ht.IMAGE_FIT_MODE_CONTAIN)
    :sync(true)
    :animate(false)
    :on_loaded(function() end)
    :rounding(2)
    :size(size))
assert(ht.ImageBuilder.begin():data("\0PNG\0"))
assert(ht.ColumnLayoutBuilder.begin():gap(4):align(ht.HT_LAYOUT_ALIGN_START):justify(ht.HT_LAYOUT_JUSTIFY_END):size(size))
assert(not pcall(function()
    ht.RowLayoutBuilder.begin():align(ht.HT_LAYOUT_ALIGN_STRETCH + 1)
end))
assert(not pcall(function()
    ht.TextBuilder.begin():align(ht.HT_LAYOUT_ALIGN_STRETCH)
end))
assert(not pcall(function()
    ht.TextBuilder.begin():justify(ht.HT_LAYOUT_JUSTIFY_START)
end))

for _, name in ipairs({"TextBuilder", "ButtonBuilder", "CheckboxBuilder", "ComboboxBuilder", "SpinboxBuilder"}) do
    assert(ht[name].begin():markup(false), name .. ":markup")
end
assert(not pcall(function()
    ht.RectangleBuilder.begin():markup(false)
end))
assert(ht.NullBuilder.begin():size(size))
assert(ht.LineBuilder.begin():color(color):thick(2):points({ht.vec2(0, 0), ht.vec2(1, 1)}):size(size))

assert(type(ht.WindowBuilder.begin()
    :type(ht.HT_WINDOW_TOPLEVEL)
    :app_title("Lua test")
    :app_class("hyprtoolkit-lua-test")
    :preferred_size(ht.vec2(640, 480))
    :min_size(ht.vec2(100, 100))
    :max_size(ht.vec2(1920, 1080))
    :resizable(true)
    :autosize(false)
    :inhibit_shortcuts(false)
    :server_side_decorations(false)
    :pos(ht.vec2(0, 0))) == "userdata")

assert(ht.Markup.escape([[<b a="1">'&'</b>]]) == "&lt;b a=&quot;1&quot;&gt;&apos;&amp;&apos;&lt;/b&gt;")
assert(ht.Markup.escape("a\0b") == "a\0b")
-- not called, it would open the link for real
assert(type(ht.DesktopMethods.open_link) == "function")

local group = ht.RadioGroup.create()
assert(type(group) == "userdata")
group:set_selected(nil)

local palette = ht.Palette.empty()
palette:set_color("accent", color)
assert(palette:accent() == color)
palette:set_var("font_size", 13)
palette:set_var("font_family", "sans")
assert(palette:font_size() == 13)
assert(palette:font_family() == "sans")

assert(not pcall(function()
    ht.TextBuilder.begin():rounding(2)
end))

for _, builder in ipairs({"RectangleBuilder", "ImageBuilder"}) do
    assert(ht[builder].begin():rounding({top_left = 1, top_right = 2, bottom_right = 3, bottom_left = 4}):rounding({top_left = 8}))

    for _, case in ipairs({
        {{topLeft = 8}, "unknown corner radii field 'topLeft'"},
        {{8, 8, 0, 0}, "corner radii must use named fields"},
        {{top_left = 1.5}, "field 'top_left' must be an integer"},
        {{top_left = "8"}, "field 'top_left' must be an integer"},
        {{top_left = math.maxinteger}, "field 'top_left' is outside the integer range"},
        {"8", "must be an integer"},
    }) do
        local ok, err = pcall(function()
            ht[builder].begin():rounding(case[1])
        end)
        assert(not ok and err:find(case[2], 1, true), err)
    end
end

local spring = ht.spring_animation({value_epsilon = 0.25, velocity_epsilon = 0.5})
assert(spring.value_epsilon == 0.25 and spring.velocity_epsilon == 0.5)

local function assertSnakeCase(names, owner)
    for name in pairs(names) do
        assert(name:match("^[a-z][a-z0-9_]*$"), owner .. "." .. name .. " is not snake_case")
    end
end

for name, value in pairs(ht) do
    if type(value) == "table" then
        assertSnakeCase(value, name)
    elseif type(value) == "function" then
        assertSnakeCase({[name] = value}, "hyprtoolkit")
    end
end

local checkedMetatables = 0
for name, value in pairs(debug.getregistry()) do
    if type(name) == "string" and name:match("^hyprtoolkit%.") and value.__methods then
        assertSnakeCase(value.__methods, name)
        checkedMetatables = checkedMetatables + 1
    end
end
assert(checkedMetatables > 0)

local colorMetatable = debug.getmetatable(color)
colorMetatable.__gc(size)
assert(type(size:calculate(ht.vec2(100, 100))) == "table")
colorMetatable.__gc(color)
colorMetatable.__gc(color)
assert(not pcall(function()
    color:get_as_hex()
end))

collectgarbage("collect")

local context
for _, value in pairs(debug.getregistry()) do
    if type(value) == "userdata" then
        local metatable = debug.getmetatable(value)
        if metatable and metatable.__metatable == "hyprtoolkit.Context" then
            context = value
            break
        end
    end
end
assert(context)
local contextMetatable = debug.getmetatable(context)
contextMetatable.__gc(context)
contextMetatable.__gc(context)
