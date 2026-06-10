-- hoverComponent.lua
-- Component for Panels: reports whether the cursor is over its parent via the
-- `hovered` flag (keyboard support later). If given a hoverColor it tints the
-- parent while hovered. It never restores -- the panel resets to its resting
-- colour each frame, so a component only ever paints its own tint when active.

local Component               =   require "modules.component"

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

function HoverComponent:update(dt, input)
    local mX, mY = input:getMouse()
    self.hovered = self.parent:contains(mX, mY)
    if self.hovered and self.hoverColor then
        self.parent:setBackgroundColor(self.hoverColor)
    end
end

return HoverComponent
