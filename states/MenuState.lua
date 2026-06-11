local Layout                =   require "modules.layout"
local BaseState             =   require "foundation.BaseState"

local Prefab           =    require "modules.prefab"     
local Hover             = require "modules.components.hoverComponent"

local MenuState        =   setmetatable({}, { __index = BaseState })
MenuState.__index      =   MenuState
MenuState.name         =   "MenuState"

-- its panels draw text, so the host context must supply fonts (see CONTEXT.md)
MenuState.requires     =   {"fonts"}

function MenuState:new(def)
    def = def or {}
        def.panels      = def.panels        or {}
        def.layout      = def.layout        or {}
    return BaseState.new(self, def)
end

function MenuState:enter(enterParams)
    log(0, "_", "Entering MenuState", "game-reference:", self.game and "@green true" or "@red false", "@reset", "@MenuState")
    self.panels = Prefab.doTheMagic(self.game, self.name)
end

function MenuState:update(dt)
    
    for _, obj in ipairs(self.panels) do

        if obj.update then 
            obj:update(dt, self.game)
        end
    end    
end

function MenuState:render()
    
    for _, panel in ipairs(self.panels) do
        panel:render(self.game)
    end
    
end

return MenuState
