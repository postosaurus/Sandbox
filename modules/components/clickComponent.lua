-- clickComponent.lua
-- Component for Panels: turns the parent into a clickable target. Fires
-- onSelect on a press+release that both land inside the parent, and (if given a
-- clickColor) tints while held. It only writes the click colour -- restoring the
-- resting colour is HoverComponent's job -- so attach Hover BEFORE Click and the
-- precedence falls out as click > hover > rest with no shared-field fight.

local log                     =   require "foundation.log"
local unpack                  =   table.unpack or unpack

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

function ClickComponent:attach(parent)
    self.defaultColor = {unpack(self.parent.backgroundColor)}
end

function ClickComponent:update(dt, input)
    local mX, mY = input:getMouse()
    local over   = self.parent:contains(mX, mY)

    if input:mouseWasPressed(1) and over then
        self.clicked = true
    end

    -- release is checked unconditionally (not gated by `over`), so a press that
    -- drags off and releases outside clears cleanly instead of sticking.
    if input:mouseWasReleased(1) then
        if self.clicked and over then self:onSelect() end
        self.clicked = false
    end

    if self.clicked and over and self.clickColor then
        self.parent.backgroundColor = self.clickColor
    else
        self.parent.backgroundColor = self.defaultColor
    end
end

return ClickComponent
