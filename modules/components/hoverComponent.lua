-- hoverComponent.lua
-- Component for Panels: reports whether the cursor is over its parent via the
-- `hovered` flag (keyboard support later). If given a hoverColor it also owns
-- the resting<->hover colour swap, and restores the resting colour when not
-- hovered -- so it is the component that "owns" parent.backgroundColor.

local Component               =   require "modules.component"
local unpack                  =   table.unpack or unpack

local HoverComponent          =   setmetatable({}, { __index = Component })
HoverComponent.__index        =   HoverComponent
HoverComponent.name           =   "HoverComponent"

function HoverComponent:new(def)
    def = def or {}
        def.name                = def.name              or HoverComponent.name
        def.hovered             = false
        def.hoverColor          = def.hoverColor        or def.color   -- optional; nil = detection only
    return Component.new(self, def)
end

-- Called by Panel:attach once parent exists (it doesn't at :new time).
function HoverComponent:attach(parent)
    self.defaultColor = { unpack(parent.backgroundColor) }   -- the resting colour to return to
end

function HoverComponent:update(dt, input)
    local mX, mY = input:getMouse()
    self.hovered = self.parent:contains(mX, mY)

    if self.hoverColor then
        self.parent.backgroundColor = self.hovered and self.hoverColor or self.defaultColor
    end
end

return HoverComponent
