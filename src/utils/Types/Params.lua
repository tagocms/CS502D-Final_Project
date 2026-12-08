---@meta

---Parameters built by `Game:update` and passed down to the root state machine on every frame
---@class GameUpdateParams
---@field keysDown KeysInteracted Keys held down in the current frame (mapped to 'up', 'down', 'left' and 'right')
---@field keysPressed KeysInteracted Keys pressed in the current frame
---@field mouseButtonsDown KeysInteracted Mouse buttons held down in the current frame
---@field mouseButtonsPressed KeysInteracted Mouse buttons pressed in the current frame
---@field mouseButtonsReleased KeysInteracted Mouse buttons released in the current frame
---@field realMousePosition Position Mouse position, in pixels, relative to the window (screen space)
---@field isMouseGrabbed boolean If the mouse is currently grabbed by the window

---Parameters built by `PlayState:update`: everything from `GameUpdateParams` plus the mouse in world space
---@class PlayUpdateParams: GameUpdateParams
---@field mousePosition Position Mouse position, in pixels, converted through the camera (world space)

---Parameters built by `ExploreState:handleInput` for the player: everything from `PlayUpdateParams` plus the input permission
---@class PlayerUpdateParams: PlayUpdateParams
---@field canInput boolean `false` if the mouse is over a view (so the click must not reach the world); `true` otherwise

---Parameters built by `Player:updateCursor` for the cursor states
---@class CursorUpdateParams
---@field position Position Top-left corner, in pixels, of the tile area under the cursor
---@field size Size Size, in pixels, of the area under the cursor (the player's size)
---@field tileSize integer Size, in pixels, of a grid tile

---Callbacks injected by `StateMachine:enterNewState` into the definition of every state it creates
---@class StateCallbacks
---@field enterNewState fun(newName: string, newParams: table?) Makes the owning state machine enter another state
---@field stateMachineCallbacks function[] Callbacks that were given to the owning state machine

---Base definition received by every state's `init`; specific states extend it with their own fields
---@class StateDef
---@field callbacks StateCallbacks Callbacks injected by the owning `StateMachine`
