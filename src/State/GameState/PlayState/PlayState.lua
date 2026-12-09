---Game state where the level is played: owns the map, the grid, the entities, the camera and the cursor,
---and delegates the gameplay (explore, battle) to a state machine kept in a stack
---@class PlayState: State
---@field callbacks StateCallbacks Callbacks injected by the owning `StateMachine`
---@field gameMap StiMap Tiled map of the level
---@field mapSize Size Size, in pixels, of the whole map
---@field levelGrid LevelGrid Grid where collidables and entities are placed
---@field collidables Collidable[] Obstacles of the map's `'Collidable'` layer
---@field enemies Entity[] Enemies of the map's `'Enemy'` layer
---@field camera Camera Camera that follows the player
---@field cursor Cursor Mouse cursor shared with the player
---@field player Player Entity controlled by the user
---@field stateStack StateStack Stack holding the state machine with the gameplay states (`ExploreState`, `BattleState`)
---@field showDebug boolean If the LevelGrid is drawn over the map
PlayState = Class{__includes = BaseState}

---@class PlayStateDef: StateDef
---@field gameMapPath string Path to the Tiled map (STI) of the level

---Initializes the PlayState: loads the map, builds the grid, places collidables, enemies and player, and enters `ExploreState`
---@param def PlayStateDef Initialization definitions for PlayState class
function PlayState:init(def)
    self.callbacks = def.callbacks

    self.gameMap = Sti(def.gameMapPath)
    self.mapSize = {
        width = self.gameMap.width * self.gameMap.tilewidth,
        height = self.gameMap.height * self.gameMap.tileheight
    }
    self.levelGrid = LevelGrid {
        tileSize = {
            width = self.gameMap.tilewidth,
            height = self.gameMap.tileheight
        },
        gridSize = {
            width = self.gameMap.width,
            height = self.gameMap.height
        },
        freeTileValue = 0
    }

    self.collidables = {}
    for i, object in pairs(self.gameMap.layers['Collidable'].objects) do
        self.collidables[#self.collidables+1] = Collidable {
            object = object,
            levelGrid = self.levelGrid
        }
    end

    self.enemies = {}
    for i, object in pairs(self.gameMap.layers['Enemy'].objects) do
        self.enemies[#self.enemies+1] = self:createEntity('enemy', {x = object.x, y = object.y})
    end
    
    self.camera = Camera()
    self.camera.speed = 1000
    self.cursor = Cursor()

    self.player = self:createEntity(
        'player',
        {
            x = self.mapSize.width / 2 - ENTITIES['player'].size.width,
            y = self.mapSize.height - ENTITIES['player'].size.height
        }
    )

    local stateMachine = StateMachine {
        availableStates = {
            [ExploreState.getName()] = ExploreState,
            [BattleState.getName()] = BattleState
        },
        initialStateName = ExploreState.getName(),
        initialStateParams = {
            gameMap = self.gameMap,
            mapSize = self.mapSize,
            camera = self.camera,
            enemies = self.enemies,
            player = self.player,
            getScreenSize = PlayState.getScreenSize,
            isCameraLocked = true,
        }
    }
    self.stateStack = StateStack {
        newItem = stateMachine
    }

    self.showDebug = false
end

---Exits the state, clearing the state stack
function PlayState:exit()
    self.stateStack:exit()
end

---Updates the gameplay state stack with a copy of `params` plus `mousePosition` (the mouse in world space).
---Pressing `'g'` toggles the grid debug drawing
---@param dt number Time, in seconds, since the last frame
---@param params GameUpdateParams Parameters from `Game:update`; the copy forwarded to the stack is a `PlayUpdateParams`
function PlayState:update(dt, params)
    local paramsCopy = push_with_keyvalue({}, params)
    self.stateStack:update(
        dt,
        push_with_keyvalue(
            paramsCopy,
            {
                mousePosition = self:convertMousePositionToGame()
            }
        )
    )
    if params.keysPressed:isInteracted('g') then
        self.showDebug = not self.showDebug
    end
end

---Draws, through the camera, the map layers (background, enemies, player, foreground), the debug grid if enabled and the cursor
---effect; then draws the state stack in screen space (views)
function PlayState:draw()
    self.camera:attach()
        self.gameMap:drawLayer(self.gameMap.layers["Background"])
        self.gameMap:drawLayer(self.gameMap.layers["BackMiddleground"])

        for i, enemy in pairs(self.enemies) do
            enemy:draw()
        end
        self.player:draw()

        self.gameMap:drawLayer(self.gameMap.layers["Middleground"])
        self.gameMap:drawLayer(self.gameMap.layers["Foreground"])
        
        if self.showDebug then
            self.levelGrid:draw()
        end

        self.cursor:drawEffect()
    self.camera:detach()
    self.stateStack:draw()
end

---Gets the name used to register the state in a `StateMachine`
---@return string stateName The name `'PlayState'`
function PlayState.getName()
    return 'PlayState'
end

---Gets the current size of the game window
---@return Size screenSize Size, in pixels, of the window
function PlayState.getScreenSize()
    return {
        width = love.graphics.getWidth(),
        height = love.graphics.getHeight()
    }
end

---Converts the mouse position from screen space to world space, through the camera
---@return Position mousePosition Mouse position, in pixels, in world space
function PlayState:convertMousePositionToGame()
    local x, y = self.camera:mousePosition()
    return { x = x, y = y }
end

---Creates an entity from the definitions in `ENTITIES` and places it in the LevelGrid. Only the player gets the cursor
---@overload fun(self: PlayState, name: 'player', pixelPosition: Position): Player
---@param name 'player'|'enemy' Key of the entity in `ENTITIES`; `'player'` creates a `Player`, any other creates an `Entity`
---@param pixelPosition Position Position, in pixels, of the entity's top-left corner
---@return Entity entity The new entity (a `Player` if `name` is `'player'`)
function PlayState:createEntity(name, pixelPosition)
    local entityClass = name == 'player' and Player or Entity
    return entityClass {
            animations = ENTITIES[name].animations,
            defaultAnimation = ENTITIES[name].defaultAnimation,
            position = {
                x = pixelPosition.x,
                y = pixelPosition.y
            },
            size = ENTITIES[name].size,
            numberOnGrid = 1,
            levelGrid = self.levelGrid,
            cursor = name == 'player' and self.cursor or nil
        }
end