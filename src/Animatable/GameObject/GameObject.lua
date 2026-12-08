---Animatable object of the world that is not an entity (no grid occupation yet)
---@class GameObject: Animatable
GameObject = Class{__includes = Animatable}

---@class GameObjectDef: AnimatableDef

---Initializes a GameObject object
---@param def GameObjectDef Initialization definitions for GameObject class
function GameObject:init(def)
    Animatable.init(self, def)
end

---Advances the current animation
---@param dt number Time, in seconds, since the last frame
function GameObject:update(dt)
    Animatable.update(self, dt)
end

---Draws the current frame at the object's position, without scaling
function GameObject:draw()
    Animatable.draw(self)
end