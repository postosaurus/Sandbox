-- modules/panel/init.lua   (require "modules.panel")
--
-- deps: love.*  (no foundation/module deps)
local Panel = {}
Panel.__index = Panel

-- LuaJIT/Lua 5.1 expose this as the global `unpack`; 5.2+ moved it to table.unpack
local unpack = table.unpack or unpack

-- – Default values for a plain Panel
NAME                  = "Panel"
DEFAULT_TEXT          = false
DRAW_LAYER            = 10                      -- for draw ordering/not yet implemented
BG_COLOR              = {  .3, .3, .3, .7}
TEXT_COLOR            = {   1,  1,  1, .9}
LINE_COLOR            = {  .5, .5, .5, .8}
LINE_WIDTH            = 2
ROUNDED_BORDERS       = 3
ALPHA                 = .7
PANEL_MIN_WIDTH       = 100
PANEL_MIN_HEIGHT      = 32
PADDING               = {top = 0, bottom = 0, left = 0, right = 0}
MARGIN                = {top = 0, bottom = 0, left = 0, right = 0}

function Panel:new(def)
    def = def or {}
    local panel = {}

    -- copy everything from def onto the instance first
    for k, v in pairs(def) do
        panel[k] = v
    end
    -- then apply defaults for Panel's own fields if missing
        -- panel.game            = panel.game            or nil
        panel.name              = panel.name            or NAME
        panel.layer             = panel.layer           or DRAW_LAYER
        panel.x                 = panel.x               or        0       --hardcoded
        panel.y                 = panel.y               or        0      --hardcoded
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
        panel.centered          = panel.centered        or false

        -- visible defaults to true, but must respect an explicit false
        if panel.visible == nil then panel.visible = true end

        -- fallback if only a number was passed for padding
        if type(panel.padding) == "number" then
          local p = panel.padding
          panel.padding = {top=p, bottom=p, left=p, right=p}
        end
        panel.padding           = panel.padding         or PADDING

    return setmetatable(panel, { __index = self })
end

function Panel:update(dt) end

function Panel:render(game)
  if self.visible then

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
