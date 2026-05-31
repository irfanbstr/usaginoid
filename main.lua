local helpers = require "helpers"
local bricks = require "bricks"

function _config()
  return { name = "Arkanoid Clone", game_id = "com.usagiengine.usaginoid" }
end

-- State functions as our master dictionary for game objects
State = {
  paddle = {
    x = 130,          -- Center-ish horizontally
    y = 165,          -- Tucked near the bottom edge
    w = 60,
    h = 8,
    speed = 220
  },
  ball = {
    x = 156,
    y = 90,
    w = 6,
    h = 6,
    dx = 110,         -- Horizontal speed (positive = right, negative = left)
    dy = -110,        -- Vertical speed (positive = down, negative = up)
  },
  game_mode = "PLAYING"
}

function _init()
  -- If the ball drops out of bounds, calling _init() resets its positions
  State.ball.x = 156
  State.ball.y = 90
  State.ball.dx = 110
  State.ball.dy = -110
  State.paddle.x = 130
  State.game_mode = "PLAYING"
end

function _update(dt)
  if State.game_mode == "GAMEOVER" then
    if input.key_pressed(input.KEY_R) then
      _init()
    end
    return
  end

  -- ==========================================================
  -- 1. PADDLE MOVEMENT & SCREEN BOUNDARIES
  -- ==========================================================
  if input.held(input.LEFT) then
    State.paddle.x = State.paddle.x - (State.paddle.speed * dt)
  end
  if input.held(input.RIGHT) then
    State.paddle.x = State.paddle.x + (State.paddle.speed * dt)
  end

  -- Keep paddle locked inside the 320px wide viewport
  if State.paddle.x < 0 then State.paddle.x = 0 end
  if State.paddle.x > 320 - State.paddle.w then State.paddle.x = 320 - State.paddle.w end

  -- ==========================================================
  -- 2. BALL MOVEMENT
  -- ==========================================================
  State.ball.x = State.ball.x + (State.ball.dx * dt)
  State.ball.y = State.ball.y + (State.ball.dy * dt)

  -- ==========================================================
  -- 3. WALL & CEILING BOUNCING
  -- ==========================================================
  -- Left or Right Wall hit -> Invert Horizontal Velocity (dx)
  if State.ball.x < 0 then
    State.ball.x = 0 -- Snap to edge
    State.ball.dx = -State.ball.dx
  elseif State.ball.x > 320 - State.ball.w then
    State.ball.x = 320 - State.ball.w -- Snap to edge
    State.ball.dx = -State.ball.dx
  end

  -- Ceiling hit -> Invert Vertical Velocity (dy)
  if State.ball.y < 0 then
    State.ball.y = 0 -- Snap to top
    State.ball.dy = -State.ball.dy
  end

  -- Floor hit -> Lose Condition
  if State.ball.y > 180 then
    State.game_mode = "GAMEOVER"
  end

  -- ==========================================================
  -- 4. PADDLE COLLISION BOUNCING
  -- ==========================================================
  if helpers.isColliding(State.ball, State.paddle) then
    -- Force the ball to travel UPWARD by making dy negative
    State.ball.dy = -math.abs(State.ball.dy)
    -- Snap ball directly on top of the paddle so it doesn't clip inside
    State.ball.y = State.paddle.y - State.ball.h
  end
end

function _draw()
  gfx.clear(gfx.COLOR_BLACK)

  -- Draw the Paddle (PICO-8 color 12 = Light Blue)
  gfx.rect(State.paddle.x, State.paddle.y, State.paddle.w, State.paddle.h, 12)

  -- Draw the Ball (PICO-8 color 7 = White)
  gfx.rect(State.ball.x, State.ball.y, State.ball.w, State.ball.h, 7)

  -- Game Over Display
  if State.game_mode == "GAMEOVER" then
    gfx.rect(0, 70, 320, 40, 0)
    gfx.text("BALL LOST!", 130, 75, 8) -- Red text
    gfx.text("Press 'R' to Try Again", 100, 95, 7)
  end
end