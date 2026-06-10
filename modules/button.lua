-- modules/button.lua
-- A Button is a preset: a Panel that comes with hover + click behaviour already
-- attached. Order matters -- Hover restores the resting colour, Click overrides
-- it while held, giving click > hover > rest with no field collision.

local Panel          = require "modules.panel"
local HoverComponent = require "modules.components.hoverComponent"
local ClickComponent = require "modules.components.clickComponent"
local utils         = require "foundation.util"
local log           = require "foundation.log"

local Button    = setmetatable({}, { __index = Panel })
Button.__index  = Button
Button.name     = "Button"

function Button:new(def)
    def = def or {}
        def.name = def.name or Button.name
        log(1, ">", def.x , "@button")
    local button = Panel.new(self, def)

    -- defaults so a plain Button has hover + press feedback out of the box;
    -- override per button via def.hoverColor / def.clickColor
    button:attach(HoverComponent:new{ hoverColor = def.hoverColor or def.selectColor or {.4, .4, .4, .7} })
    button:attach(ClickComponent:new{ clickColor = def.clickColor or {.7, .3, .3, 1}, onSelect = def.onSelect })

    return button
end

return Button
