function love.load()
    love.window.setTitle("Monk vs Monster")
    love.window.setMode(800, 600)

    monkSheet = love.graphics.newImage("monk.png")
    monsterSheet = love.graphics.newImage("monster.png")
    bgColor = {0.1, 0.1, 0.1}

    monkFrameW = 192
    monkFrameH = 192
    monkFrames = {}
    for i = 0, 3 do
        monkFrames[i + 1] = love.graphics.newQuad(
            i * monkFrameW, 0, monkFrameW, monkFrameH, monkSheet:getDimensions()
        )
    end

    monk = {
        x = 400,
        y = 520, 
        frame = 1,
        timer = 0,
        speed = 250, 
    }

    -- Monster setup (falling, multiple)
    monsterFrameW = 192
    monsterFrameH = 192
    monsterFrames = {}
    for i = 0, 3 do
        monsterFrames[i + 1] = love.graphics.newQuad(
            i * monsterFrameW, 0, monsterFrameW, monsterFrameH, monsterSheet:getDimensions()
        )
    end

    monsters = {}
    for i = 1, 5 do -- start with 5 monsters
        table.insert(monsters, {
            x = math.random(50, 750),
            y = math.random(-600, 0),
            frame = 1,
            timer = 0,
            speed = 150 + math.random(0, 100) -- different speeds
        })
    end

    gameOver = false
    font = love.graphics.newFont(20)
    score = 0
    scale = 0.8 -- sprite scaling
end

function love.update(dt)
    if gameOver then
        if love.keyboard.isDown("r") then
            love.load()
        end
        return
    end

    -- Animate monk
    monk.timer = monk.timer + dt
    if monk.timer >= 0.12 then
        monk.frame = monk.frame % 4 + 1
        monk.timer = 0
    end

    -- Monk movement
    if love.keyboard.isDown("left") then
        monk.x = math.max(50, monk.x - monk.speed * dt)
    end
    if love.keyboard.isDown("right") then
        monk.x = math.min(750, monk.x + monk.speed * dt)
    end

    -- Update monsters
    for _, monster in ipairs(monsters) do
        -- Animate monster
        monster.timer = monster.timer + dt
        if monster.timer >= 0.15 then
            monster.frame = monster.frame % 4 + 1
            monster.timer = 0
        end

        -- Fall
        monster.y = monster.y + monster.speed * dt
        if monster.y > 600 then
            monster.y = 0
            monster.x = math.random(50, 750)
            score = score + 1
            monster.speed = monster.speed + 5
        end

        -- Collision check with smaller boxes
        local monkW, monkH = monkFrameW * scale * 0.4, monkFrameH * scale * 0.4
        local monsterW, monsterH = monsterFrameW * scale * 0.4, monsterFrameH * scale * 0.4

        if checkCollision(
            monk.x - monkW/2, monk.y - monkH/2, monkW, monkH,
            monster.x - monsterW/2, monster.y - monsterH/2, monsterW, monsterH
        ) then
            gameOver = true
        end
    end
end

function love.draw()
    love.graphics.clear(bgColor)
    love.graphics.setFont(font)

    if gameOver then
        love.graphics.setColor(1, 0, 0)
        love.graphics.printf("GAME OVER\nPress R to Restart", 0, 250, 800, "center")
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("Score: " .. score, 0, 330, 800, "center")
        return
    end

    -- Ground
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", 0, 560, 800, 40)

    -- Draw monk
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(
        monkSheet,
        monkFrames[monk.frame],
        monk.x, monk.y,
        0,
        scale, scale,
        monkFrameW / 2, monkFrameH / 2
    )

    -- Draw all monsters
    for _, monster in ipairs(monsters) do
        love.graphics.draw(
            monsterSheet,
            monsterFrames[monster.frame],
            monster.x, monster.y,
            0,
            scale, scale,
            monsterFrameW / 2, monsterFrameH / 2
        )
    end

    -- Draw score
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Score: " .. score, 10, 10)
end

function checkCollision(x1, y1, w1, h1, x2, y2, w2, h2)
    return x1 < x2 + w2 and
           x2 < x1 + w1 and
           y1 < y2 + h2 and
           y2 < y1 + h1
end
