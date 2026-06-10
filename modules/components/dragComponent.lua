-- dragComponent.lua
-- Component attached to a Panel to make it draggable by mouse input.
-- Moves its parent during update; exposes canDrag()/dragged telling whether
-- a drag is currently in progress.

local Component         =   require "modules.component"
local DragComponent     =   setmetatable({}, { __index = Component })
DragComponent.__index   =   DragComponent
DragComponent.name      =   "DragComponent"

function DragComponent:new(def)
    def = def or {}
        def.name                = def.name              or DragComponent.name
        def.dragged             = false
        def.grabX               = 0
        def.grabY               = 0
    return Component.new(self, def)
end

function DragComponent:update(dt, input)
    local mX, mY = input:getMouse()

    if self.dragged then
        if input:mouseDown(1) then
            self.parent.x = mX - self.grabX
            self.parent.y = mY - self.grabY
        else
            self.dragged = false
        end

    elseif self.parent:contains(mX, mY) and input:mouseWasPressed(1) then
        self.dragged = true                         -- latch on, remember the grab point
        self.grabX = mX - self.parent.x
        self.grabY = mY - self.parent.y
    end
end

function DragComponent:canDrag()
    return self.dragged
end

return DragComponent
