local M = {} -- 'M' stands for Module (a common Lua convention)

function M.createBricks(State)
  State.brick_table = {}
  
  local rows = 4
  local cols = 8
  local brick_w = 32
  local brick_h = 10
  local padding = 4
  local offset_x = 20
  local offset_y = 20

  for r = 1, rows do
    for c = 1, cols do
      local bx = offset_x + (c - 1) * (brick_w + padding)
      local by = offset_y + (r - 1) * (brick_h + padding)
      
      table.insert(State.bricks, {
        x = bx,
        y = by,
        w = brick_w,
        h = brick_h,
        color = r + 2 -- Gives each row a different color index
      })
    end
  end
end

return