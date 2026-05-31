-- helpers.lua
local M = {} -- 'M' stands for Module (a common Lua convention)
-- Attach our AABB collision logic to the module table
function M.isColliding(a, b)
  return a.x < b.x + b.w and
         a.x + a.w > b.x and
         a.y < b.y + b.h and
         a.y + a.h > b.y
end
-- Crucial: You MUST return the table so other scripts can see its functions
return M

