local tileW, tileH, tileset, quads, tileTable, entityInfo, entities

function loadMap(path)
    love.filesystem.load(path)()
end

function newMap(tileWidth, tileHeight, tileSetPath, quadInfo, tileString, entInfo, entList)
    tileW = tileWidth
    tileH = tileHeight
    tileset = love.graphics.newImage(tileSetPath)
    entities = entList
    entityInfo = entInfo
    
    local tilesetW, tilesetH = tileset:getWidth(), tileset:getHeight()
    quads = {}
    for _,info in ipairs(quadInfo) do
        quads[info[1]] = love.graphics.newQuad(info[2], info[3], tileW, tileH, tilesetW, tilesetH)
    end

    for _,info in ipairs(entityInfo) do
        -- info[1] = entityName, info[2] = x, info[3] = y
        quads[info[1]] = love.graphics.newQuad(info[2], info[3], tileW,  tileH, tilesetW, tilesetH)
    end

    tileTable = {}

    local width = #(tileString:match("[^\n]+"))

    for x = 1,width,1 do tileTable[x] = {} end  

    local rowIndex,columnIndex = 1,1
    for row in tileString:gmatch("[^\n]+") do
        assert(#row == width, 'Map is not aligned: width of row ' .. tostring(rowIndex) .. ' should be ' .. tostring(width) .. ', but it is ' .. tostring(#row))
        columnIndex = 1
        for character in row:gmatch(".") do
            tileTable[columnIndex][rowIndex] = character
            columnIndex = columnIndex + 1
        end
        rowIndex=rowIndex+1
    end
end

function map2world(mx, my)
    return (mx-1)*tileW, (my-1)*tileH
end

function drawMap()
    for columnIndex,column in ipairs(tileTable) do
        for rowIndex,char in ipairs(column) do
            local x,y = map2world(columnIndex, rowIndex)
            love.graphics.draw(tileset, quads[char], x, y)
        end
    end
    for i,entity in ipairs(entities) do
        local name, x, y = entity[1], map2world(entity[2], entity[3])
      
        love.graphics.draw(tileset, quads[name], x, y)
    end
end

function isCollision(entityX, entityY)
    for i = 1, #entities do
        local entity = entities[i]
        if checkCollision(entityX, entityY, tileW, tileH, (entity[2]-1)*tileW, (entity[3]-1)*tileH, tileW, tileH) then
            return true
        end
    end
end

function checkCollision(x1,y1,w1,h1, x2,y2,w2,h2)
    return x1 < x2+w2 and
        x2 < x1+w1 and
        y1 < y2+h2 and
        y2 < y1+h1
  end