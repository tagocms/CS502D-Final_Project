---Builds the animations every entity has (idle, walk, jump, block, attack-main, attack-special, hurt, death) for a texture
---@param texture string Name of the texture (key of `TEXTURES`) the frames belong to
---@return table<string, AnimationDef> animations Animation definitions, indexed by animation name
local function buildEntityAnimationsForTexture(texture)
    return {
        ['idle'] = {
            frames = {1, 2, 3, 4, 5, 6},
            interval = 0.3,
            texture = texture
        },
        ['walk'] = {
            frames = {11, 12, 13, 14, 15, 16, 17, 18},
            interval = 0.1,
            texture = texture
        },
        ['jump'] = {
            frames = {21, 22, 23, 24, 25, 26},
            interval = 0.1,
            texture = texture
        },
        ['block'] = {
            frames = {31, 32, 33, 34, 35, 36},
            interval = 0.1,
            texture = texture
        },
        ['attack-main'] = {
            frames = {41, 42, 43, 44, 45, 46, 47, 48},
            interval = 0.1,
            texture = texture
        },
        ['attack-special'] = {
            frames = {51, 52, 53, 54, 55, 56, 57, 58},
            interval = 0.1,
            texture = texture
        },
        ['hurt'] = {
            frames = {61, 62, 63, 64, 65, 66},
            interval = 0.1,
            texture = texture
        },
        ['death'] = {
            frames = {71, 72, 73, 74, 75, 76, 77, 78, 79, 80},
            interval = 0.2,
            texture = texture
        },
    }
end

---Definition of an entity kind: its animations, sprite and body size
---@class EntityDefinition
---@field animations table<string, AnimationDef> Animations, indexed by name
---@field defaultAnimation string Name of the animation the entity starts with
---@field spriteSize Size Size, in pixels, of each frame in the sprite sheet
---@field size Size Size, in pixels, of the entity's body in the world

---Entity kinds, indexed by name (`'player'`, `'enemy'`)
---@type table<'player'|'enemy', EntityDefinition>
ENTITIES = {
    ['player'] = {
        animations = buildEntityAnimationsForTexture('player-soldier'),
        defaultAnimation = 'idle',
        spriteSize = {
            width = 96,
            height = 96
        },
        size = {
            width = 96,
            height = 96
        }
    },
    ['enemy'] = {
        animations = buildEntityAnimationsForTexture('enemy-fist'),
        defaultAnimation = 'idle',
        spriteSize = {
            width = 96,
            height = 96
        },
        size = {
            width = 96,
            height = 96
        }
    }
}