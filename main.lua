local lovepanels = require("lovepanels")
local panels_table = require("panels_table")

local panels

function love.load()
    panels = lovepanels.process(panels_table)
end

function love.draw()
    love.graphics.clear()
    lovepanels.draw_debug(panels)
end

function love.resize()
    lovepanels.process(panels_table)
end
