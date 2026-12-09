---Set of keys (or mouse buttons) that were interacted with
---@class KeysInteracted
---@field keysInteracted table<string|integer, boolean> Interacted keys, indexed by key (or button), valued `true`
KeysInteracted = Class{}

---Initializes a KeysInteracted object, with no key interacted
function KeysInteracted:init()
    self:clear()
end

---Forgets every interacted key
function KeysInteracted:clear()
    self.keysInteracted = {}
end

---Marks a key as interacted
---@param key string|integer Key (or mouse button) to mark
function KeysInteracted:setKeyInteracted(key)
    self.keysInteracted[key] = true
end

---Checks if a key was interacted with
---@param key string|integer Key (or mouse button) to check
---@return boolean isInteracted `true` if the key was interacted with; `false` if not
function KeysInteracted:isInteracted(key)
    return self.keysInteracted[key] or false
end

---Checks if any key was interacted with
---@return boolean hasAnyInteraction `true` if at least one key was interacted with; `false` if none
function KeysInteracted:hasAnyInteraction()
    for k, value in pairs(self.keysInteracted) do
        if value then
            return true
        end
    end

    return false
end
