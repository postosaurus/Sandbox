--interactible.lua
-- Component for Panels, combining drag and hover to on component
-- via isDragable or showHoer flags the component can be adjusted to the need
-- while :new() call. Default everything is off.
--todo here:
-- * defaulting of flags can be safer
-- * still ondering about the order how to ask for input. which event will 
-- 'dominate' he isDown or the mousePressed?

local Component             =   require "modules.component"
local Interactable          =   setmetatable({}, { __index = Component })
Interactable.__index        =   Interactable
Interactable.name           =   "Interactable"

function Interactable:new(def)
    def = def or {}
        def.parent              = def.parent            or nil    -- a fiendly reminder
        def.name                = def.name              or Interactable.name
        def.hoverColor          = def.color             or {.0, .3, .6, .9}
        def.clickColor          = def.clickedColor      or {.7, .3, .5,  1}        
        def.isSelected          = false
        def.isClicked           = false
        def.onSelect            = def.onSelect          or function() 
                                                log(3, ">", "onSelect", "@button") end
        if def.showAll then         -- overwrite
            def.showClick = true
            def.showHover = true
        end
        def.isDragable          = def.isDragable        or false    --checking on those about defaulting
        def.showHover           = def.showHover         or false
        def.showClick           = def.showClick         or false

    return Component.new(self, def)
end

function Interactable:attach(parent)  

    self.defaultColor = {unpack(parent.backgroundColor)} 
end

function Interactable:update(dt, input)
    
    local mX, mY = input:getMouse()
    self.isSelected = self.parent:contains(mX, mY)
    if self.isSelected then  
        if self.showHover then      
            self.parent.backgroundColor = self.hoverColor          
        end
        
        -- this makes it dragable
        if self.isDragable and input:mouseDown(1) then          -- wondering about the order of the checks
            log(3, ">", "mouseDown", "@hover")
            self.parent.x  = mX - self.parent.w /2
            self.parent.y  = mY - self.parent.h /2
            self.isClicked = true
            
        -- onSelect
        elseif input:mouseWasPressed(1) and self.isSelected then        
            log(3, ">", "mouseWasPressed", "@hover")                        
            self:onSelect()                                       
            self.isClicked = true
        end

        -- letting go
        if input:mouseWasReleased(1) then
            log(3, ">", "mouseWasReleased", "@hover")
            self.isClicked = false        
            self.parent.backgroundColor = self.defaultColor
        end

        -- give visual feedback for the click event?
        if self.isClicked and self.showClick then
            self.parent.backgroundColor = self.clickColor
        end
    else
        self.parent.backgroundColor = self.defaultColor
    end

    self.isSelected = false     -- reset
end

return Interactable