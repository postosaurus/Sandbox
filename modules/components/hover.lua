-- hover.lua
-- Component for Panels, receive input and returns if the point (keyboard support later)
-- is pointing at it's parent. returns flag on update and has .isSelected flag

local Component               =   require "modules.component"
local HoverComponent          =   setmetatable({}, { __index = Component })
HoverComponent.__index        =   HoverComponent
HoverComponent.name           =   "HoverComponent"

function HoverComponent:new(def)
    def = def or {}
        def.parent              = def.parent            or nil    -- a fiendly reminder
        def.name                = def.name              or HoverComponent.name        
        def.isSelected          = false        
    return Component.new(self, def)
end


function HoverComponent:update(dt, input)
    
    local mX, mY = input:getMouse()
    log(3, ">", self.parent:contains(mX, mY), "@hover")
    self.isSelected = self.parent:contains(mX, mY)

    return self.isSelected
end

return HoverComponent