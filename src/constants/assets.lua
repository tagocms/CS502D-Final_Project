---Entity sprite sheets, indexed by texture name (the `texture` of an animation)
---@type table<string, love.Image>
TEXTURES = {
    ['player-soldier'] = love.graphics.newImage('sprites/entities/Human_Soldier_Mace_Shield/With_Shadows/Human_Soldier_Mace_Shield-Sheet.png'),
    ['enemy-fist'] = love.graphics.newImage('sprites/entities/Monster_Orc_Fist/With_Shadows/Monster_Orc_Fist-Sheet.png')
}

---Quads of each sprite sheet in `TEXTURES`, indexed by texture name and then by frame number
---@type table<string, love.Quad[]>
FRAMES = {
    ['player-soldier'] = GenerateQuads(TEXTURES['player-soldier'], ENTITIES['player'].spriteSize.width, ENTITIES['player'].spriteSize.height),
    ['enemy-fist'] = GenerateQuads(TEXTURES['enemy-fist'], ENTITIES['enemy'].spriteSize.width, ENTITIES['enemy'].spriteSize.height)
}

---Images of the mouse cursor, indexed by name (see `Cursor.imageNames`)
---@type table<string, love.ImageData>
CURSOR_IMAGE_DATA = {
    ['default'] = love.image.newImageData('sprites/cursor/mouse_icon21-Default.png'),
    ['move'] = love.image.newImageData('sprites/cursor/mouse_icon15-Directions.png'),
    ['attack'] = love.image.newImageData('sprites/cursor/mouse_icon1-SwordPointer.png'),
    ['defend'] = love.image.newImageData('sprites/cursor/mouse_icon2-Shield.png'),
    ['action-blocked'] = love.image.newImageData('sprites/cursor/mouse_icon5-Blocked.png'),
    ['grab'] = love.image.newImageData('sprites/cursor/mouse_icon3-Hand.png'),
}