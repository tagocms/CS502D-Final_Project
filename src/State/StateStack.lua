---Stack of states: only the top item is updated, while all of them are drawn
---@class StateStack: State
---@field _activeItems State[] Items in the stack, from bottom to top
StateStack = Class{__includes = BaseState}

---@class StateStackDef: StateDef
---@field newItem State? Item to push on creation

---Initializes a Stack, pushing the first item if one is given
---@param def StateStackDef Initialization definitions for Stack class
function StateStack:init(def)
    self._activeItems = {}
    if def.newItem then
        self:pushNewItem(def.newItem)
    end
end

---Clears the stack, exiting every item
function StateStack:exit()
    self:clearStack()
end

---Pushes an item on top of the stack
---@param newItem State Item to push
function StateStack:pushNewItem(newItem)
    table.insert(self._activeItems, newItem)
end

---Exits and removes the item on top of the stack. Does nothing if the stack is empty
function StateStack:popCurrentItem()
    if not self:getCurrentItem() then return end

    self:getCurrentItem():exit()
    table.remove(self._activeItems, #self._activeItems)
end

---Pops items from the top until the item with the given name is on top. Does nothing if the stack is empty or has no such item
---@param itemName string Name (`getName()`) of the item to keep on top
function StateStack:popAllItemsTo(itemName)
    if not self:getCurrentItem() then return end
    if not self:isItemInActiveItems(itemName) then return end

    for i, item in ipairs_reverse(self._activeItems) do
        if item.getName() ~= itemName then
            self:popCurrentItem()
        else
            return
        end
    end
end

---Exits and removes every item, from top to bottom
function StateStack:clearStack()
    if not self:getCurrentItem() then return end

    for i, item in ipairs_reverse(self._activeItems) do
        self:popCurrentItem()
    end
end

---Gets the item on top of the stack
---@return State? currentItem The top item, or `nil` if the stack is empty
function StateStack:getCurrentItem()
    if not (tablelength(self._activeItems) > 0) then return nil end

    return self._activeItems[#self._activeItems]
end

---Gets every item in the stack
---@return State[] activeItems Items from bottom to top (the table itself, not a copy)
function StateStack:getActiveItems()
    return self._activeItems
end

---Checks if an item with the given name is in the stack
---@param currentItemName string Name (`getName()`) to look for
---@return boolean isInStack `true` if some item has the name; `false` if not
function StateStack:isItemInActiveItems(currentItemName)
    for i, item in ipairs(self._activeItems) do
        if item.getName() == currentItemName then
            return true
        end
    end

    return false
end

---Updates only the item on top of the stack. Does nothing if the stack is empty
---@param dt number Time, in seconds, since the last frame
---@param params table? Parameters forwarded untouched to the top item
function StateStack:update(dt, params)
    if not self:getCurrentItem() then return end

    self:getCurrentItem():update(dt, params)
end

---Draws every item in the stack. Does nothing if the stack is empty
function StateStack:draw()
    if not self:getCurrentItem() then return end

    for i, item in pairs(self._activeItems) do
        item:draw()
    end
end

---Gets the name of this class
---@return string stateName The name `'Stack'`
function StateStack.getName()
    return 'Stack'
end
