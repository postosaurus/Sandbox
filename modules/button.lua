-- modules/button.lua
-- A Button is a preset: a Panel that comes with hover + click behaviour already
-- attached. Order matters -- Hover restores the resting colour, Click overrides
-- it while held, giving click > hover > rest with no field collision.

local Panel          = require "modules.panel"
local HoverComponent = require "modules.components.hoverComponent"
local ClickComponent = require "modules.components.clickComponent"

local Button    = setmetatable({}, { __index = Panel })
Button.__index  = Button
Button.name     = "Button"

function Button:new(def)
    def = def or {}
        def.name = def.name or Button.name
    local button = Panel.new(self, def)

    button:attach(HoverComponent:new{ hoverColor = def.hoverColor or def.selectColor })
    button:attach(ClickComponent:new{ clickColor = def.clickColor, onSelect = def.onSelect })

    return button
end

return Button
