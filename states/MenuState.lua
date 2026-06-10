local Layout                =   require "modules.layout"
local BaseState             =   require "foundation.BaseState"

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

    -- screen size comes from love.graphics, never from the context (CONTEXT.md)
    local screenW, screenH = love.graphics.getDimensions()
    self.layout = Layout:new({
        w                   =   screenW,
        h                   =   screenH,
        margin              =   10,
        padding             =   5
    })

    -- something buggy with the layout...
    self.layout:add(1, "inventory",    .6, .6)
    self.layout:add(2, "description",  .4, .6)
    self.layout:add(3, "help",          1, .4)
    self.layout:make()

end

function MenuState:render()
    self.layout:render(self.game)
    
end

return MenuState
