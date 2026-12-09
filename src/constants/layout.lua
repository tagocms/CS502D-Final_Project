---Size, in pixels, of a grid tile. Not used by the game code: `LevelGrid` has its own default (`32`)
---@type integer
TILE_SIZE = 32
---Size, in tiles, of a square grid. Not used by the game code: `LevelGrid` has its own default (`32`)
---@type integer
GRID_SIZE = 60

---Numbers that mark the content of a tile. Not used by the game code: `LevelGrid` receives its own tile values
---@type table<'FREE'|'WALL'|'ENTITY', integer>
TILE_OBJECTS = {
    ['FREE'] = 0,
    ['WALL'] = 1,
    ['ENTITY'] = 2
}