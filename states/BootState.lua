    local BaseState     =   require "foundation.BaseState"
    local utils         =   require "foundation.util"

    local Prefab        =   require "modules.prefab"
    local Layout        =   require "modules.layout"
    local Button        =   require "modules.button"
    local Panel         =   require "modules.panel"
    local DragComponent =   require "modules.components.dragComponent"
    local ActionSystem  =   require "modules.actionSystem"


    local BootState = setmetatable({}, { __index = BaseState })
    BootState.__index = BootState
    BootState.name  =   "BootState"

    function BootState:new(def)
        log(3, ">", "Bootstate instance created", "@bootState")
        def = def or {}
            def.elements     = def.elements         or {}
            
        return BaseState.new(self, def)
    end

    function BootState:enter(enterParams)
         
        self.actionSystem = ActionSystem:new()
        self.actionSystem.game = self.game
        -- setting up prefab 
        local prefab    = Prefab
        -- letting prefab do its magic an voila
        self.elements = prefab.doTheMagic(self.game, self.name) 
    end

    function BootState:update(dt)
        local input = self.game.input
        local mx, my = self.game.input:getMouse()

        self.actionSystem:update(dt)
        -- log(0, "-", "input:", input and "@green true" or "@red false", "@bootSate")
        if self.elements then
            for _, elem in ipairs(self.elements) do
                if elem.update then elem:update(dt, input) end
            end        
        end
    end

    function BootState:render()
        love.graphics.clear(0,1,1,1)

        if self.elements then
            for _, elem in ipairs(self.elements) do
                if elem.render then elem:render(self.game) end
            end        
        end
    end

    return BootState
