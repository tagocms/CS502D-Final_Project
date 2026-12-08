---Stack of states in which only the item on top is visible (unlike `Stack`, which draws every item)
---@class NavigationStack: StateStack
NavigationStack = Class{__includes = StateStack}

---Draws only the item on top of the stack. Does nothing if the stack is empty
function NavigationStack:draw()
    if not self:getCurrentItem() then return end

    self:getCurrentItem():draw()
end

---Gets the name of this class
---@return string stateName The name `'NavigationStack'`
function NavigationStack.getName()
    return 'NavigationStack'
end
