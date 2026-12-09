---Counts every entry of a table, including the ones with non-integer keys
---@param T table Table to count
---@return integer count Number of entries in the table
function tablelength(T)
  local count = 0
  for _ in pairs(T) do count = count + 1 end
  return count
end

---Copies a table, recursively copying the tables inside it (metatables are not copied)
---@param table table Table to copy
---@return table copy A new table with the same content
function deepcopy(table)
    local copy = {}
    for k, value in pairs(table) do
        if type(value) == "table" then
            copy[k] = deepcopy(value)
        else
            copy[k] = value
        end
    end

    return copy
end

---Iterates over a list from the last item to the first, as a replacement for `ipairs`
---@param t any[] List to iterate over
---@return fun(t: any[], i: integer): integer?, any iterator Iterator that returns the index and the item
---@return any[] t The list
---@return integer startIndex Initial control value (one past the last index)
function ipairs_reverse(t)
    local function iter(t, i)
        i = i - 1
        if i > 0 then
            return i, t[i]
        end
    end
    return iter, t, #t + 1
end

---Appends the items of a list to another one
---@param T any[] List that receives the items
---@param other any[] List whose items are appended
---@return any[] T The list that received the items
function push(T, other)
    for i, item in ipairs(other) do
        table.insert(T, item)
    end

    return T
end

---Copies every key/value pair of a table into another one, overwriting equal keys (shallow copy)
---@param T table Table that receives the pairs
---@param other table Table whose pairs are copied
---@return table T The table that received the pairs
function push_with_keyvalue(T, other)
    for key, value in pairs(other) do
        T[key] = value
    end

    return T
end

---Compares two values by content: tables are equal if they have the same keys with equal values, recursively
---@param a any First value
---@param b any Second value
---@param seen table<table, table>? Pairs of tables already being compared, to survive cyclic references. Internal use
---@return boolean areEqual `true` if both values are equal; `false` if not
function table.deepEquals(a, b, seen)
    if a == b then return true end
    if type(a) ~= 'table' or type(b) ~= 'table' then return false end

    seen = seen or {}
    if seen[a] == b then return true end
    seen[a] = b

    for key, value in pairs(a) do
        if not table.deepEquals(value, b[key], seen) then return false end
    end
    for key in pairs(b) do
        if a[key] == nil then return false end
    end

    return true
end

---Checks if a list has an item, comparing by reference or, optionally, by content
---@param T any[] List to search
---@param item any Item to look for
---@param deep boolean? If items are also compared by content (`table.deepEquals`). Default: `false`
---@return boolean contains `true` if the list has the item; `false` if not
function table.contains(T, item, deep)
    for i, value in ipairs(T) do
        if value == item or (deep and table.deepEquals(value, item)) then
            return true
        end
    end

    return false
end
