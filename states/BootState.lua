local BaseState     =   require "foundation.BaseState"
local utils         =   require "foundation.util"

local Layout        =   require "modules.layout"
local Button        =   require "modules.button"
local Panel         =   require "modules.panel"
local DragComponent =   require "modules.components.dragComponent"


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

    self.button = Button:new({
                  x     = 10,
                  y     = 10,
                  w     = 400,
                  h     = 240,
        textCentered    = true,
        text            = "Click me",
        clickColor      = {1, 0, 0, 1},
        onSelect        = function()
            -- self.game.stateMachine:change("menuMaker")
            log(2, "!", "here we need to push Actions to an actionsystem", "@BootState")
        end
    })
    -- Button already has hover + click; add drag to make it draggable too.
    self.button:attach(DragComponent:new())
end

function BootState:update(dt)
    local input = self.game.input
    local mx, my = self.game.input:getMouse()
    log(0, "-", "input:", input and "@green true" or "@red false", "@bootSate")

    self.button:update(dt, input)
end

function BootState:render()
    love.graphics.clear(0,1,1,1)

    self.layout:render(self.game)
    self.button:render(self.game)
end

return BootState
