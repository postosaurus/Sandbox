local Log = {}

Log.dict = {
    [0] = "Error",
    [1] = "Warning",
    [2] = "Info",
    [3] = "Debug",
    [4] = "Verbose"
}

Log.ERROR   = 0     -- red bold
Log.WARN    = 1     -- red
Log.INFO    = 2     -- white
Log.DEBUG   = 3     -- cyan
Log.VERBOSE = 4     -- white

Log.enabled             = true
Log.showSubsystem       = false
Log.width               = 120   -- column the source label is right-aligned to

Log.levels = {
    default = Log.INFO
} 

local COLORS = {
    [0]     = "\27[31m",            -- red bold     -> error
    [1]     = "\27[31m",            -- red          -> warning
    [2]     = "\27[32m",            -- green        -> Info
    [3]     = "\27[36m",            -- cyan         -> debug    
}

-- inline color tags usable inside a message, e.g. log(1, ":", "ok @green yes @reset done")
local TAGS = {
    red     = "\27[31m",
    green   = "\27[32m",
    yellow  = "\27[33m",
    blue    = "\27[34m",
    magenta = "\27[35m",
    cyan    = "\27[36m",
    white   = "\27[37m",
    dim     = "\27[2m",
    bold    = "\27[1m",
    reset   = "\27[0m",
}

local SYMBOL_LEVEL = {
    ["x"] = Log.ERROR,
    ["!"] = Log.WARN,
    [":"] = Log.INFO,    
    [">"] = Log.DEBUG,
    ["-"] = Log.VERBOSE,
}

function Log.getLevel(subsystem)
    return Log.levels[subsystem] or Log.levels["default"]
end

-- length of a string ignoring ANSI escape codes (they take no visible space)
local function visLen(s)
    return #(s:gsub("\27%[[%d;]*m", ""))
end

function log(depth, symbol, label, ...)
    if not Log.enabled then return end

    local args = { ... }
    
    local subSystemLabel = ""
    local subsystem = "default"
    if #args > 0 and type(args[#args]) == "string" and args[#args]:sub(1,1) == "@"
       and not TAGS[args[#args]:sub(2)] then
        subsystem = args[#args]:sub(2)
        subSystemLabel = tostring(args[#args])        
        args[#args] = nil
    end
    
    
    local msgLevel = SYMBOL_LEVEL[symbol] or Log.INFO
    if msgLevel > Log.getLevel(subsystem) then return end

    local color = COLORS[msgLevel] or "\27[37m"

    local parts  = {}
    local indent = string.rep("  ", depth)
    for _, v in ipairs(args) do
        table.insert(parts, tostring(v))
    end
    local suffix = #parts > 0 and ("  " .. table.concat(parts, "  ")) or ""

    -- expand inline color tags; @reset returns to the line's base level color
    local body = (tostring(label) .. suffix):gsub("@(%a+)", function(name)
        if name == "reset" then return color end
        return TAGS[name] or ("@" .. name)
    end)

    local line = color .. indent .. symbol .. " " .. body

    if subSystemLabel ~= "" then
        local pad = Log.width - visLen(line) - #subSystemLabel
        if pad < 1 then pad = 1 end
        line = line .. string.rep(" ", pad) .. "\27[2m" .. subSystemLabel
    end

    print(line .. "\27[0m")
end

function Log.focus(...)
    local level = Log.VERBOSE
    for _, name in ipairs({...}) do

        if type(name) == "number" then
            level = name    
        end
        Log.levels[name] = level
    end
end

function Log.quiet(...)
    for _, name in ipairs({...}) do
        Log.levels[name] = Log.WARN
    end
end

function Log.reset()
    Log.levels = { default = Log.INFO }
end

return Log
