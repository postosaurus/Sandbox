    return {
        {
            type        = "Layout",
            name        = "mainLayout",
            fullscreen  = true,
            -- w = 500, h = 500,
            margin      =   10,
            padding     =   5,
            layout    = { -- needs to be renamned to elements
                    { order = 1, name = "inventory",    xFactor = .5, yFactor = .35 },
                    { order = 2, name = "description",  xFactor = .5, yFactor = .35 },
                    { order = 3, name = "help",         xFactor = 1, yFactor = .65 }
            }
        }
    }