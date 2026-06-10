-- modules/panel/init.lua   (require "modules.panel")
--
-- deps: love.*  (no foundation/module deps)
local log = require "foundation.log"

local Panel = {}
Panel.__index = Panel

-- LuaJIT/Lua 5.1 expose this as the global `unpack`; 5.2+ moved it to table.unpack
local unpack = table.unpack or unpack

-- – Default values for a plain Panel
local NAME            = "Panel"
local DEFAULT_TEXT    = false
local DRAW_LAYER      = 10                      -- for draw ordering/not yet implemented
local BG_COLOR        = {  .3, .3, .3, .7}
local TEXT_COLOR      = {   1,  1,  1, .9}
local LINE_COLOR      = {  .5, .5, .5, .8}
local LINE_WIDTH      = 2
local ROUNDED_BORDERS = 3
local ALPHA           = .7
local PANEL_MIN_WIDTH  = 100
local PANEL_MIN_HEIGHT = 32
local PADDING         = {top = 0, bottom = 0, left = 0, right = 0}
local MARGIN          = {top = 0, bottom = 0, left = 0, right = 0}

function Panel:new(def)
    def = def or {}
    local panel = {}
    log(0, "!", def.x, "@panel")

    -- copy everything from def onto the instance first
    for k, v in pairs(def) do
        panel[k] = v
    end
    -- then apply defaults for Panel's own fields if missing        
        panel.name              = panel.name            or NAME
        panel.type              = panel.type            or "Panel"
        log(0, ">", panel.name.." was created", "@panel")
        panel.layer             = panel.layer           or DRAW_LAYER
        panel.x                 = panel.x               or        0      
        panel.y                 = panel.y               or        0      
        panel.w                 = panel.w               or PANEL_MIN_WIDTH
        panel.h                 = panel.h               or PANEL_MIN_HEIGHT
        panel.roundedBorders    = panel.roundedBorders  or ROUNDED_BORDERS
        panel.layout            = panel.layout          or {widthFactor = 1, heightFactor = 1, order = 1}   -- compatibility with Layout
        panel.text              = panel.text            or DEFAULT_TEXT
        -- copy colour tables per-instance so setAlpha() doesn't mutate the shared defaults
        panel.backgroundColor   = panel.backgroundColor or {unpack(BG_COLOR)}
        panel.textColor         = panel.textColor       or {unpack(TEXT_COLOR)}
        panel.lineColor         = panel.lineColor       or {unpack(LINE_COLOR)}
        panel.alpha             = panel.alpha           or ALPHA
        panel.lineWidth         = panel.lineWidth       or LINE_WIDTH
        -- fallback if only a number was passed for padding
        if type(panel.padding) == "number" then
          local p = panel.padding
          panel.padding = {top=p, bottom=p, left=p, right=p}
        end
        panel.padding           = panel.padding         or PADDING                
        -- defaults for flags, more explicit
        if panel.visible        == nil then panel.visible       = true  end
        if panel.centered       == nil then panel.centered      = false end
        if panel.textCentered   == nil then panel.textCentered  = false end
        if panel.fullscreen     == nil then panel.fullscreen    = false end        
        -- the resting colour the panel returns to each frame; components only
        -- tint on top of this, so no component ever has to "restore" it
        panel.restingColor = { unpack(panel.backgroundColor) }

        -- components
        panel.components  = {}

    
    return setmetatable(panel, { __index = self })
end

-- attach a component
function Panel:attach(component)  -- getting a ready instance handed, here have a duck
  if type(component) ~= "table" then log(1, "!", "adding a bad component '".. self.name.."'", tostring(component), "@Panel") end

  self.components = self.components or {}
  component.parent    = self                   -- bind the instance to this panel; can't be mismatched
  if component.attach then component:attach(self) end
  table.insert(self.components, component)

  --component attached

  return component
end

function Panel:get(componentName)
  for i, c in ipairs(self.components) do
    if componentName == self.components[i].name then
      return c
    end
  end
  log(2, "!", "no component found @dim", componentName .. "@reset", "@panel")
end

function Panel:update(dt, input)
  -- reset to the resting colour first; each component re-tints when active, in
  -- attach order, so the last attached wins (e.g. click > hover > rest)
  self:setBackgroundColor(self.restingColor)
  
  for i, component in ipairs(self.components) do
  
    if component.update then component:update(dt, input) 
  
    else log(2, "!", "@yellow "..tostring(self.name).." has a bad component! No update on ".. tostring(component.name), "@panel")
  
    end
  end
end

function Panel:render(game)
  if self.visible then

    --first check if we are full screen on the first call
    if self.fullscreen then
      --apply padding
      self.x = self.padding.left
      self.y = self.padding.top
      self.w = game.w - self.padding.left - self.padding.right
      self.h = game.h - self.padding.top  - self.padding.bottom
    end

    if self.centered then self:center() end
    self:setAlpha(self.alpha)

    local posX = self.x
    local posY = self.y

    love.graphics.setColor(self.backgroundColor)
    love.graphics.rectangle('fill', posX, posY, self.w, self.h, self.roundedBorders)

    love.graphics.setColor(self.lineColor)
    love.graphics.setLineWidth(self.lineWidth)
    love.graphics.rectangle('line', posX, posY, self.w, self.h, self.roundedBorders)

    if self.text then
      
      if self.textCentered then
        local textWidth   = love.graphics.newText(game.fonts['medium'], self.text):getWidth()
        local textHeight  = love.graphics.newText(game.fonts['medium'], self.text):getHeight()        
        posX = (self.x + self.w/2) - textWidth  /2
        posY = (self.y + self.h/2) - textHeight 
      end
      
      love.graphics.setFont(game.fonts["medium"])
      love.graphics.setColor(self.textColor)
      posX    = posX + self.padding.left
      posY    = posY + self.padding.top
      love.graphics.print(self.text, posX, posY)
    end

    -- resetting values
    love.graphics.setLineWidth(1)
    love.graphics.setColor(1, 1, 1, 1)
  end
end

function Panel:setAlpha(a)
  self.backgroundColor[4] = a
  self.lineColor[4]       = a +.1
end

-- Copy an {r,g,b,a} into the panel's OWN backgroundColor table (no reference
-- swap), so tint tables never alias each other and the per-frame reset in
-- update() can't corrupt them. Components tint through this.
function Panel:setBackgroundColor(c)
  local bg = self.backgroundColor
  bg[1], bg[2], bg[3], bg[4] = c[1], c[2], c[3], c[4]
end

-- Centres the panel inside a region. The panel knows nothing about "game" or
-- any host project, so it stays reusable:
--   panel:center()                -- centre in the whole window (default)
--   panel:center(800, 600)        -- centre in an explicit width/height
--   panel:center(someLayout)      -- centre in anything carrying .w / .h

function Panel:center(width, height)
  if type(width) == "table" then
    width, height = width.w, width.h
  end
  width  = width  or love.graphics.getWidth()
  height = height or love.graphics.getHeight()
  self.x = width  / 2 - self.w / 2
  self.y = height / 2 - self.h / 2
  return self
end

function Panel:show()
  self.visible = true
end

function Panel:hide()
  self.visible = false
end

function Panel:isVisible()
  return self.visible
end

function Panel:contains(px, py)
    return px >= self.x and px <= self.x + self.w
       and py >= self.y and py <= self.y + self.h
end

return Panel
