local BaseState =   require "foundation.BaseState"
local Layout    =   require "modules.layout"
local Button    =   require "modules.button"
local utils     =   require "foundation.util"

local BootState = setmetatable({}, { __index = BaseState })
BootState.__index = BootState
BootState.name  =   "BootState"

function BootState:new(def)
    log(3, ">", "Bootstate instance created", "@bootState")
    def = def or {}
        def.display     = def.display       or {}

    return BaseState.new(self, def)
end

function BootState:enter(enterParams)

    self.layout = Layout:new({
        name = "LayoutPanel",
        padding = 10, x = 0, y = 0,
        w = self.game.w,
        h = self.game.h
    })

    self.layout:add(1, "box", 1, 1)
    self.layout:make()
    
    local boxPanel = self.layout:get("box")
    -- if type(boxPanel) ~= "table" then
        log(0, ">", "@yellow boxPanel = @cyan ".. utils.tprint(self.layout), "@bootState")

    self.button = Button:new({
        x = boxPanel.x + self.layout.padding,
        y = boxPanel.y + self.layout.padding,
        w = boxPanel.w - self.layout.padding*2, 
        h = boxPanel.h - self.layout.padding*2, 
        centered = true,
        text = "Click me",
        onSelect = function()
            self.game.stateMachine:change("menuMaker")
        end
    })
end

function BootState:update(dt)
    local input = self.game.input
    local mx, my = self.game.input:getMouse()

    self.button.isSelected = self.button:contains(mx, my)
    
    if input:mouseWasPressed(1) and self.button.isSelected then        
        self.button:onSelect()        
        self.button.isClicked = true
    end
    if input:mouseWasReleased(1) then
        self.button.isClicked = false        
    end
    log(2, ">", mx, my, self.button.isSelected, self.button.isClicked, "@bootState")
end

function BootState:render()
    love.graphics.clear(0,1,1,1)

    self.layout:render(self.game)
    self.button:render(self.game)
end

return BootState
