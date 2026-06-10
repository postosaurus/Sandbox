-- modules/layout/init.lua   (require "modules.layout")
--
-- deps: foundation.log, modules.panel, love.*
local Panel             =   require "modules.panel"
local log               =   require "foundation.log"
local utils             =   require "foundation.util"

local Layout            = {}
Layout.__index          = Layout

function Layout:new(def)
    log(3, "-", "new Layout instances created", "@Layout")
    def = def or {}
        def.game        = def.game                  -- needs a game reference early one
        def.w           = def.w             or 400
        def.h           = def.h             or 400
        def.margin      = def.margin        or 5
        def.padding     = def.padding       or 0    --confusing with the panel that has Vec4 padding
        def.elements    = def.elements      or {} -- def table for Panel creation
        def.panels      = def.panels        or {} -- hold Panel instances        
        def.fullscreen  = def.fullscreen    or false
    return setmetatable(def, self)
end

-- adds an element to the layout
function Layout:add(order, name, xFactor, yFactor)
    log(2, ">", "Layout:add()", order, name, xFactor, yFactor)
    
    -- log(2, ">", "Layout:add()"..tostring(order.. name.. xFactor .. yFactor), "@layout")
    table.insert(self.elements, {
        order        = order,         
        name         = name,
        xFactor      = xFactor,   -- fraction of the layout width  (0..1)
        yFactor      = yFactor,  -- fraction of the layout height (0..1)
    })
end

--makes the Layout with the elements added
function Layout:make(ctx)    
    log(3, "-", "Layout:make()", "@Layout")
    if self.fullscreen then
        self.w = ctx.w
        self.h = ctx.h
    end

    --setting margin for the layout and recalculate dimensions
    local posX = self.margin
    local posY = self.margin
    local layoutWidth   = self.w - self.margin*2
    local layoutHeight  = self.h - self.margin*2

    --Debug Panel
    self.layoutPanel    = Panel:new({
        x           = posX,
        y           = posY,
        w           = layoutWidth,
        h           = layoutHeight,
        margin     = 10,
        alpha       = .2
    })
    log(4, "-", "Debug Panel created", "@Layout")

    -- cursor persists across elements: starts at the layout's top-left margin
    local cursor = {
        x = posX,
        y = posY
    }

    -- `index` is the numeric position in self.elements; the human-readable id
    -- lives in elm.name and is what we key the panels by.
    for index, elm in ipairs(self.elements) do

        log(5, ">", "Creating panel @dim "..tostring(elm.name), "@Layout")

        --calculate the width and height from the factors given to :add()
        local width     = layoutWidth  * elm.xFactor
        local height    = layoutHeight * elm.yFactor

        -- keyed by name so panels can be looked up later: self.panels["help"]
        self.panels[elm.name] = Panel:new({
            name    = elm.name,
            order   = elm.order,
            x       = cursor.x + self.padding,
            y       = cursor.y + self.padding,
            w       = width  - self.padding*2,
            h       = height - self.padding*2,
        }) 

        -- advance the cursor to the right by this element's width
        cursor.x = cursor.x + width

        -- wrap to the next row once we pass the right edge
        if cursor.x >= self.margin + layoutWidth then
            cursor.x = self.margin        -- back to the initial x
            cursor.y = cursor.y + height  -- move down by the row height
        end

    end

    -- build the draw order once here, instead of re-sorting every frame in :render()
    self.renderOrder = self:sortPanelsByOrder(self.panels)
    log(0, "!", "made layout", "@layout")
end

function Layout:render(game)

    love.graphics.setColor(.4, 0, 0, .4)
    love.graphics.rectangle("fill", 0, 0, self.w, self.h)

    -- Debug only
    if game.debug then
        self.layoutPanel:render(game)
    end

    -- draw in the order computed once by :make()
    for _, panel in ipairs(self.renderOrder) do
        if panel.render then panel:render(game) end
    end
end

-- Returns the panels as an array sorted by their .order field.
-- table.sort only orders the *array part* of a table (sequential integer keys 1,2,3...),
-- so a name-keyed table like self.panels can't be sorted in place. We collect the
-- values into a fresh array first, then sort that.
function Layout:sortPanelsByOrder(panels)
    if not panels then
        log(0, "!", "Some reference error with panels?", "@Layout")
    end
    local sortedList = {}
    local keyed      = false
    for key, panel in pairs(panels) do
        if type(key) ~= "number" then keyed = true end
        table.insert(sortedList, panel)
    end

    if keyed then
        log(5, ">", "@yellow panels is keyed by name @reset- table.sort only sorts arrays, ordering a values-copy instead", "@Layout")
    end

    table.sort(sortedList, function (a, b)
        return (a.order or 0) < (b.order or 0)
    end)

    return sortedList
end

function Layout:get(panelName)  -- string with the name of the Box  
    if self.panels[panelName] == nil then
        log(0, "!", "@yellow Can't get a panel that don't exist!", tostring(panelName), "@Layout")
        return false
    end
    return self.panels[panelName]
end



return Layout
