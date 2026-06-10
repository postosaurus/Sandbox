-- drag.lua
-- Component that can be attached to a Panel to make it dragable by mouse input,
-- moves parent in update and also has a flag isReady to signalize that conditions for dragging
-- are met

local Component         =   require "modules.component"
local Dragable          =   setmetatable({}, { __index = Component })
Dragable.__index        =   Dragable
Dragable.name           =   "Dragable"

function Dragable:new(def)
    def = def or {}
        def.parent              = def.parent            or nil    -- a fiendly reminder
        def.name                = def.name              or Dragable.name
        def.isReady             = false
    return Component.new(self, def)
end

function Dragable:update(dt, input)
    local mX, mY = input:getMouse()
    if self.parent:contains(mX, mY) and input:mouseDown(1) then
        self.isReady = true
        self.parent.x = mX - self.parent.w /2
        self.parent.y = mY - self.parent.h /2
        return
    end

    self.isReady = false
end

function Dragable:canDrag()
    return self.isReady
end

return Dragable