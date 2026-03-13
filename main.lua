local groundY = 500
local gravity = 1800
local jumpVelocity = -750
local maxJumpHoldTime = 0.25

local player, obstacles, speed, score, gameOver, spawnTimer, spawnInterval
local jumpHeld = false
local jumpHoldTimer = 0

local function init()
    player = { x = 80, y = groundY - 60, w = 40, h = 60, vy = 0, onGround = true }
    obstacles = {}
    speed = 300
    score = 0
    gameOver = false
    spawnTimer = 0
    spawnInterval = 1.2
    jumpHeld = false
    jumpHoldTimer = 0
end

function love.load()
    love.window.setTitle("T-Rex Clone")
    love.window.setMode(900, 600)
    init()
end

function love.update(dt)
    if gameOver then return end

    -- Speed ramp
    speed = speed + 10 * dt

    -- Score
    score = score + speed * dt / 100

    -- Variable jump: hold to jump higher
    if jumpHeld and not player.onGround and jumpHoldTimer < maxJumpHoldTime then
        if love.keyboard.isDown("space") or love.keyboard.isDown("up") then
            jumpHoldTimer = jumpHoldTimer + dt
            player.vy = jumpVelocity
        else
            jumpHeld = false
        end
    end

    -- Player physics
    if not player.onGround then
        player.vy = player.vy + gravity * dt
    end
    player.y = player.y + player.vy * dt

    if player.y >= groundY - player.h then
        player.y = groundY - player.h
        player.vy = 0
        player.onGround = true
    end

    -- Spawn obstacles
    spawnTimer = spawnTimer + dt
    if spawnTimer >= spawnInterval then
        spawnTimer = 0
        spawnInterval = math.random(80, 160) / 100  -- 0.8 to 1.6 seconds
        local h = math.random(40, 80)
        table.insert(obstacles, { x = 950, y = groundY - h, w = 30, h = h })
    end

    -- Move obstacles and check collision
    for i = #obstacles, 1, -1 do
        local o = obstacles[i]
        o.x = o.x - speed * dt

        -- AABB collision
        if player.x < o.x + o.w and player.x + player.w > o.x and
           player.y < o.y + o.h and player.y + player.h > o.y then
            gameOver = true
        end

        -- Remove off-screen
        if o.x + o.w < 0 then
            table.remove(obstacles, i)
        end
    end
end

function love.draw()
    love.graphics.clear(0.15, 0.15, 0.15)

    -- Ground
    love.graphics.setColor(1, 1, 1)
    love.graphics.line(0, groundY, 900, groundY)

    -- Player
    love.graphics.setColor(0.2, 0.8, 0.2)
    love.graphics.rectangle("fill", player.x, player.y, player.w, player.h)

    -- Obstacles
    love.graphics.setColor(0.8, 0.2, 0.2)
    for _, o in ipairs(obstacles) do
        love.graphics.rectangle("fill", o.x, o.y, o.w, o.h)
    end

    -- Score
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(string.format("Score: %d", math.floor(score)), 10, 10)

    -- Game over
    if gameOver then
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("GAME OVER", 0, 250, 900, "center")
        love.graphics.printf("Press R or Space to restart", 0, 290, 900, "center")
    end
end

function love.keypressed(key)
    if gameOver then
        if key == "r" or key == "space" then
            init()
        end
        return
    end

    if (key == "space" or key == "up") and player.onGround then
        player.vy = jumpVelocity
        player.onGround = false
        jumpHeld = true
        jumpHoldTimer = 0
    end
end
