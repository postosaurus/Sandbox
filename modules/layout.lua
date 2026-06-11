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
        def.margin      = def.margin        or 5        
        def.elements    = def.elements      or {} -- def table for Panel creation
        def.panels      = def.panels        or {} -- hold Panel instances                
    return setmetatable(def, self)
end

-- adds an element to the layout
function Layout:add(order, name, xFactor, yFactor)
    log(2, ">", "Layout:add()", order, name, xFactor, yFactor)
    
    log(2, ">", "Layout:add()"..tostring(order.. name.. xFactor .. yFactor), "@layout")
    table.insert(self.elements, {
        order        = order,         
        name         = name,
        xFactor      = xFactor,   -- fraction of the layout width  (0..1)
        yFactor      = yFactor,  -- fraction of the layout height (0..1)
    })
end

function Layout:update(dt, game)

    log(2, ">", "gameDimension", tostring(game), "@layout", "@Layout")
    -- grab the current window dimensions
    local w = game.w
    local h = game.h

    -- update the layout dimensions
    local posX = self.margin
    local posY = self.margin
    local layoutWidth  = w - self.margin * 2
    local layoutHeight = h - self.margin * 2

    -- update the layout debug panel
    if self.layoutPanel then
        self.layoutPanel.x = posX
        self.layoutPanel.y = posY
        self.layoutPanel.w = layoutWidth
        self.layoutPanel.h = layoutHeight
    end

    -- cursor for positioning
    local cursor = { x = posX, y = posY }

    -- update each panel
    for _, elm in ipairs(self.elements) do
        local panel = self.panels[elm.name]
        if panel then
            local width  = layoutWidth  * elm.xFactor
            local height = layoutHeight * elm.yFactor

            panel.x = cursor.x + (self.padding or 0)
            panel.y = cursor.y + (self.padding or 0)
            panel.w = width  - (self.padding or 0) * 2
            panel.h = height - (self.padding or 0) * 2

            -- move cursor
            cursor.x = cursor.x + width

            -- wrap to next row if needed
            if cursor.x >= posX + layoutWidth then
                cursor.x = posX
                cursor.y = cursor.y + height
            end
        end
    end
end

-- returns the panels ina sorted list
function Layout:make(ctx)    

    log(3, "-", "Layout:make() ctx: ", ctx and "@green true" or "@red false", "@Layout")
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

    return self:sortPanelsByOrder(self.panels)
end

function Layout:render(game)



        self.layoutPanel:render(game)
        -- draw in the order computed once by :make()
    for _, panel in pairs(self.renderOrder) do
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
