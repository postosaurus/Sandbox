-- clickComponent.lua
-- Component for Panels: turns the parent into a clickable target. Fires onSelect
-- on a press+release that both land inside the parent, and (if given a
-- clickColor) tints while held. It only paints its tint when clicked -- the
-- panel resets to its resting colour each frame, so attach Click AFTER Hover and
-- the precedence falls out as click > hover > rest with no shared-field fight.

local log                     =   require "foundation.log"

local Component               =   require "modules.component"
local ClickComponent          =   setmetatable({}, { __index = Component })
ClickComponent.__index        =   ClickComponent
ClickComponent.name           =   "ClickComponent"

function ClickComponent:new(def)
    def = def or {}
        def.name                = def.name              or ClickComponent.name
        def.clicked             = false                 -- pressed down on this widget right now
        def.clickColor          = def.clickColor        or def.color   -- optional
        def.onSelect            = def.onSelect          or function() log(3, ">", "onSelect", "@clickComponent") end        

    return Component.new(self, def)
end

function ClickComponent:update(dt, input)
    local mX, mY = input:getMouse()
    local over   = self.parent:contains(mX, mY)

    if input:mouseWasPressed(1) and over then
        self.clicked = true
    end

    -- release is checked unconditionally (not gated by `over`), so a press that
    -- drags off and releases outside clears cleanly instead of sticking.
    
    -- we need input/event control
    if input:mouseWasReleased(1) then
        if self.clicked and over then 
            -- self:onSelect() 
            log(0, "x", "Line 39: we need an action system tehre is no more onSelect function")
        end
        self.clicked = false
    end

    if self.clicked and over and self.clickColor then
        self.parent:setBackgroundColor(self.clickColor)
    end
end

return ClickComponent
