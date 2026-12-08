--[[
    CS50 2D
    Legend of Zelda

    -- Animation Class --

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

---Sequence of frames from a texture, advanced by time
---@class Animation
---@field frames integer[] Indexes of the quads (in `FRAMES[texture]`) that make up the animation, in order
---@field interval number Time, in seconds, each frame stays on screen
---@field texture string Key of the texture (in `TEXTURES` and `FRAMES`) the frames belong to
---@field looping boolean If the animation restarts after the last frame; if `false`, it stops after playing once
---@field timer number Time, in seconds, accumulated since the current frame began
---@field currentFrame integer Position, in `frames`, of the frame currently shown
---@field timesPlayed integer Number of times the animation has gone through all of its frames
Animation = Class{}

---@class AnimationDef
---@field frames integer[] Indexes of the quads (in `FRAMES[texture]`) that make up the animation, in order
---@field interval number Time, in seconds, each frame stays on screen
---@field texture string Key of the texture (in `TEXTURES` and `FRAMES`) the frames belong to
---@field looping boolean? If the animation restarts after the last frame. Default: `true`; only an explicit `false` disables it

---Initializes an Animation object, starting on its first frame
---@param def AnimationDef Initialization definitions for Animation class
function Animation:init(def)
    self.frames = def.frames
    self.interval = def.interval
    self.texture = def.texture
    self.looping = def.looping ~= false

    self.timer = 0
    self.currentFrame = 1

    -- used to see if we've seen a whole loop of the animation
    self.timesPlayed = 0
end

---Restarts the animation: back to the first frame, with the timer and the times played reset
function Animation:refresh()
    self.timer = 0
    self.currentFrame = 1
    self.timesPlayed = 0
end

---Advances the animation. Does nothing if it is not looping and already played once, or if it has a single frame
---@param dt number Time, in seconds, since the last frame
function Animation:update(dt)
    -- if not a looping animation and we've played at least once, exit
    if not self.looping and self.timesPlayed > 0 then
        return
    end

    -- no need to update if animation is only one frame
    if #self.frames > 1 then
        self.timer = self.timer + dt

        if self.timer > self.interval then
            self.timer = self.timer % self.interval

            self.currentFrame = math.max(1, (self.currentFrame + 1) % (#self.frames + 1))

            -- if we've looped back to the beginning, record
            if self.currentFrame == 1 then
                self.timesPlayed = self.timesPlayed + 1
            end
        end
    end
end

---Gets the quad index of the frame currently shown
---@return integer frame Index of the current frame in `FRAMES[texture]`
function Animation:getCurrentFrame()
    return self.frames[self.currentFrame]
end