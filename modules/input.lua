-- modules/input.lua   (require "modules.input")
--
-- Edge-triggered keyboard + mouse input. The HOST wires LÖVE's events to an
-- instance (see main.lua) -- this module never defines love.* callbacks itself,
-- so it stays portable and you could run more than one instance.
--
-- deps: foundation.log
local log = require "foundation.log"

local Input = {}
Input.__index = Input

function Input:new(def)
    def = def or {}
        def.keysPressed     = {}        -- keys     that went down THIS frame
        def.mousePressed    = {}        -- buttons  that went down THIS frame
        def.mouseReleased   = {}        -- buttons  released       THIS frame    
    return setmetatable(def, self)
end

-- #region Keyboard
    -- True only on the frame the key went down (edge). Reset by :clear().
    function Input:wasPressed(key)
        return self.keysPressed[key] == true
    end

    -- True every frame the key is held (continuous). Passthrough to LÖVE.
    function Input:isDown(key)
        return love.keyboard.isDown(key)
    end

    -- The host calls these from love.keypressed / love.keyreleased.
    function Input:keypressed(key)
        log(3, "-", key .. " pressed", "@Input")
        self.keysPressed[key] = true
    end
    function Input:keyreleased(key)
        log(3, "-", key .. " released", "@Input")
        self.keysPressed[key] = nil
    end
-- #endregion

-- #region Mouse
    -- LÖVE buttons: 1 = left, 2 = right, 3 = middle.

    -- True only on the frame the button went down (edge). Reset by :clear().
    function Input:mouseWasPressed(button)
        return self.mousePressed[button] == true
    end

    -- True only on the frame the button was released (edge). Reset by :clear().
    function Input:mouseWasReleased(button)
        return self.mouseReleased[button] == true
    end

    -- True every frame the button is held (continuous). Passthrough to LÖVE.
    function Input:mouseDown(button)
        return love.mouse.isDown(button)
    end

    -- Current cursor position. Returns TWO values: x, y
    --   local mx, my = game.input:getMouse()
    function Input:getMouse()
        return love.mouse.getPosition()
    end

    -- The host calls these from love.mousepressed / love.mousereleased.
    function Input:mousepressed(x, y, button)
        log(3, "-", "mouse " .. tostring(button) .. " pressed at " .. x .. "," .. y, "@Input")
        self.mousePressed[button] = true
    end
    function Input:mousereleased(x, y, button)
        log(3, "-", "mouse " .. tostring(button) .. " released at " .. x .. "," .. y, "@Input")
        self.mouseReleased[button] = true
    end
-- #endregion

-- Call once at the END of love.update to reset all per-frame edge state.
function Input:clear()
    self.keysPressed   = {}
    self.mousePressed  = {}
    self.mouseReleased = {}
end

return Input
