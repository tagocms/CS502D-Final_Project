--[[
    Given an "atlas" (a texture with multiple sprites), as well as a
    width and a height for the tiles therein, split the texture into
    all of the quads by simply dividing it evenly.
]]
---Splits a texture into quads, from left to right and from top to bottom
---@param atlas love.Image Texture with the sprites
---@param tilewidth integer Width, in pixels, of each sprite
---@param tileheight integer Height, in pixels, of each sprite
---@param spacing integer? Offset, in pixels, added to the origin of every quad. Default: `0`
---@return love.Quad[] spritesheet Quads indexed from `1`, in reading order
function GenerateQuads(atlas, tilewidth, tileheight, spacing)
    local spacing = spacing or 0
    local sheetWidth = atlas:getWidth() / tilewidth
    local sheetHeight = atlas:getHeight() / tileheight

    local sheetCounter = 1
    local spritesheet = {}

    for y = 0, sheetHeight - 1 do
        for x = 0, sheetWidth - 1 do
            spritesheet[sheetCounter] =
                love.graphics.newQuad(x * tilewidth + spacing, y * tileheight + spacing, tilewidth,
                tileheight, atlas:getDimensions())
            sheetCounter = sheetCounter + 1
        end
    end

    return spritesheet
end
