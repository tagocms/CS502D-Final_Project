---Set of keys (or mouse buttons) that were interacted with
---@class KeysInteracted
---@field keysInteracted table<string|integer, boolean> Interacted keys, indexed by key (or button), valued `true`
KeysInteracted = Class{}

function KeysInteracted:init()
    self:clear()
end

function KeysInteracted:clear()
    self.keysInteracted = {}
end

function KeysInteracted:setKeyInteracted(key)
    self.keysInteracted[key] = true
end

function KeysInteracted:isInteracted(key)
    return self.keysInteracted[key]
end

function KeysInteracted:hasAnyInteraction()
    for k, value in pairs(self.keysInteracted) do
        if value then
            return true
        end
    end

    return false
end