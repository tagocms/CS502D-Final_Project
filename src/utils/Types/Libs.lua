---@meta

---Camera from the hump library (`libs/hump/camera.lua`), plus the `speed` field set by `PlayState`
---@class Camera
---@field x number Horizontal position, in pixels, of the point the camera looks at
---@field y number Vertical position, in pixels, of the point the camera looks at
---@field speed number? Camera speed, in pixels/second, when it is moved by the keyboard (set by `PlayState`)
---@field lookAt fun(self: Camera, x: number, y: number) Makes the camera look at a point of the world
---@field attach fun(self: Camera) Starts drawing in world space (through the camera)
---@field detach fun(self: Camera) Goes back to drawing in screen space
---@field mousePosition fun(self: Camera): number, number Mouse position in world space

---Layer of a Tiled map loaded by STI (`libs/sti`)
---@class StiLayer
---@field objects CollidableShape[] Objects of an object layer

---Tiled map loaded by STI (`libs/sti`)
---@class StiMap
---@field width integer Width of the map, in tiles
---@field height integer Height of the map, in tiles
---@field tilewidth integer Width of a tile, in pixels
---@field tileheight integer Height of a tile, in pixels
---@field layers table<string, StiLayer> Layers of the map, indexed by name
---@field drawLayer fun(self: StiMap, layer: StiLayer) Draws a layer of the map
