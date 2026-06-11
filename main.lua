--main.lua
local WINDOW_WIDTH      = 700
local WINDOW_HEIGHT     = 400
local WINDOW_POS_X      = 600
local WINDOW_POS_Y      = 0

Log = require "lib.Log"     -- checked
if not Log then
    error("I couldn't find lib/Log.lua. Log is part of the foundation.")
end
print("\27[33m~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~")
print("\27[36m~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~SANDBOX RUN~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~")
print("\27[37m")
log(1, ":", "Log loaded.", "@core")
Log.levels.default = Log.VERBOSE
-- Log.focus(Log.DEBUG,  "layout")
-- Log.quiet("bootState")
--     ["x"] = Log.ERROR,
--     ["!"] = Log.WARN,
--     [":"] = Log.INFO
--     [">"] = Log.DEBUG,    
--     ["-"] = Log.VERBOSE,
local StateMachine          =   require "foundation.StateMachine"   -- checked
local Input                 =   require "modules.input"             -- checked


local BootState             =   require "states.BootState"          --
local MenuState             =   require "states.MenuState"

local states                = {    
    boot        = BootState:new(),
    menuMaker   = MenuState:new()
}

local game = {
    w           = WINDOW_WIDTH, 
    h           = WINDOW_HEIGHT,
    input       = Input:new(),
    debug       = false,
    fonts       = {
        ["medium"] = love.graphics.newFont("fonts/font.ttf")
    }
}
if not game.input then
    assert("I couldn't find modules/input.lua! We need an input module here")
else
    log(1, ":", "Input loaded", "@core")
end

local cursor = {x=0, y=0}

function love.load()    

    -- setting up window
    local window =love.window.setMode(
        game.w,
        game.h, 
        {
            fullscreen  =   false,
            vsync       =   true,
            resizable   =   true
        }
    )        
    love.window.setPosition(WINDOW_POS_X, WINDOW_POS_Y) 
    love.window.setTitle("Sandboxing darling")
    
    if not StateMachine then
        assert("I couldn't find foundation/StateMachine.lua! We need it here.")
    else
        log(1, ":", "StateMachine loaded", "@core")
    end
    game.stateMachine = StateMachine:new(states, game)
    
    game.stateMachine:change("menuMaker")

    log(0, ":", "Core successfully loaded.", "@core")
    print("\27[31m")
end

function love.update(dt)
    
    if game.input:wasPressed('escape') then
        love.event.quit()
    end
    if game.input:wasPressed('r') then
        love.event.quit('restart')
    end
    if game.input:wasPressed('q') then
        game.debug = not game.debug
        -- Log.levels.default = Log.DEBUG
        log(1, ":", game.debug and " Debug on" or "@cyan Debug off", "@core")
    end
    if game.debug then
        local log_level = Log.levels.default
        if game.input:wasPressed("+") then
            log_level = log_level + 1
            if log_level > Log.VERBOSE then
                Log.levels.default = Log.ERROR
            end            
            log(1, "!", "@white switched debug level to ", Log.dict[log_level], "@core")
            Log.levels.default = log_level
        elseif game.input:wasPressed("-") then
            log_level = log_level - 1
            if log_level < Log.ERROR then
                Log.levels.default = Log.VERBOSE
            end
            log(2, ":", "", "@core")
            log(1, "!", "@white switched debug level to ", Log.dict[log_level], "@core")
            Log.levels.default = log_level
        end
        
    end
    
   
    game.stateMachine:update(dt)

    game.input:clear()
end

function love.draw()
    love.graphics.clear(.3, .3, .3, 1)
    game.stateMachine:render()
end

-- LÖVE fires these automatically on key events; we forward them to our Input
-- instance (colon call -> self = game.input). This is the "host wires it" seam.
function love.keypressed(key)
    game.input:keypressed(key)
end

function love.keyreleased(key)
    game.input:keyreleased(key)
end

function love.mousepressed(x, y, button)
    game.input:mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
    game.input:mousereleased(x, y, button)
end

function love.resize(w, h)
    log(2, ">", "Window resized", w, h, "@core")
-- get real dimensions
  game.w = w
  game.h = h
end