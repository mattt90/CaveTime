require 'map-functions'

local playerX, playerY

function love.load()
    loadMap('maps/cherez.lua')
    --animation = newAnimation(love.graphics.newImage("images/oldHero16.png"), 16, 16, 1)
    animation = newAnimation(love.graphics.newImage("images/Paladin.png"), 32, 32, 1)

    playerX = 0
    playerY = 0
end

function love.update(dt)
    animation.currentTime = animation.currentTime + dt
    if (animation.currentTime >= animation.duration) then
        animation.currentTime = animation.currentTime - animation.duration
    end

    local speed = 200

    local dx,dy = 0,0
    if love.keyboard.isDown("right") then
        dx = dx + 1
    end
    if love.keyboard.isDown("left") then
        dx = dx - 1
    end
    if love.keyboard.isDown("down") then
        dy = dy + 1
    end
    if love.keyboard.isDown("up") then
        dy = dy - 1
    end
    local length = math.sqrt(dx^2+dy^2)
    if length == 0 then
        return -- means not going anywhere
    end
    dx = dx/length
    dy = dy/length

    local nplayerX = playerX + (dx * speed * dt)
    local nplayerY = playerY + (dy * speed * dt)

    if not isCollision(nplayerX, nplayerY) then
        playerX = nplayerX
        playerY = nplayerY
    end
end

function love.draw()
    drawMap()
    local spriteNum = math.floor(animation.currentTime / animation.duration * #animation.quads) + 1
    --love.graphics.draw(animation.spriteSheet, animation.quads[spriteNum], playerX, playerY, 0, 2)
    love.graphics.draw(animation.spriteSheet, animation.quads[spriteNum], playerX, playerY, 0, 1)
end

function newAnimation(image, width, height, duration)
    local animation = {}
    animation.spriteSheet = image;
    animation.quads = {};

    for y = 0, image:getHeight() - height, height do
        for x = 0, image:getWidth() - width, width do
            table.insert(animation.quads, love.graphics.newQuad(x, y, width, height, image:getDimensions()))
        end
    end

    animation.duration = duration or 1
    animation.currentTime = 0

    return animation
end