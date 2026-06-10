-- preBootState.lua contains the prefabricated elements for the bootState

return {
    {
        name        = "Nice Screen",        
        type        = "Panel",
        padding     = 30,         
        x = 0 , y= 0,
        fullscreen  = true,        
        text= "Hello world!\nCore is running, here is not much to see.\n"
        .."Try clicking that button over there.",
        --could have a shader attached
    },
    {
        name            = "clickMe",
        type            = "Button",
                  x     = 520,
                  y     = 300,
                  w     = 140,
                  h     = 55,
        padding         = 5,
        textCentered    = true,
        text            = "Menu Maker",
        -- components        
        components = {           
            -- Hover = {hoverColor = {0, .5, .7, .8}},
            Click = {
                clickColor      = {1, 0, 0, 1},
                onSelect        = { 
                    type   = "changeState", 
                    data   = "menuMaker"
                }        
            }
        }
    }
}
