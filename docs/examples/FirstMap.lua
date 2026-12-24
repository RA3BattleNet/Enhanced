-- 红警 3 地图脚本练习 / Lua 4.0.1
-- 供作者摘用。下面只定义局部函数，单独加载不会执行查询或注册事件。
-- 在同一段脚本里放入所需的函数和调用示例。对象需已在地图上创建。

-- 仅用于识别 RA3E。后面的单位查询练习不依赖这个版本标识。
-- if RA3E_VERSION and exMessageAppendToMessageArea then
--     exMessageAppendToMessageArea("RA3E " .. RA3E_VERSION)
-- end

-- 按地图编辑器中的脚本名查找单位，返回当下的编号和坐标。
local readNamed = function(name)
    if not GetObjectByScriptName or not ObjectGetId or not ObjectGetPosition then
        return nil, "Object lookup unavailable"
    end
    local object, err = GetObjectByScriptName(name)
    if object == nil then
        return nil, err
    end
    local id, idError = ObjectGetId(object)
    if id == nil then
        return nil, idError
    end
    local x, y, z, positionError = ObjectGetPosition(object)
    if x == nil then
        return nil, positionError
    end
    return { id = id, x = x, y = y, z = z }
end

-- 参数可以是当前对局中的对象编号，也可以是游戏交给回调的对象。
-- 初始生命值和当前生命值分别记录，升级后的上限可能与初始值不同。
local readHealth = function(object)
    if not ObjectGetCurrentHealth or not ObjectGetInitialHealth then
        return nil, "Health lookup unavailable"
    end
    local current, currentError = ObjectGetCurrentHealth(object)
    if current == nil then
        return nil, currentError
    end
    local initial, initialError = ObjectGetInitialHealth(object)
    if initial == nil then
        return nil, initialError
    end
    return { current = current, initial = initial }
end

-- 按两对象的当前位置计算平面距离，忽略高度。
local distance2D = function(first, second)
    if not ObjectsDistance2D then
        return nil, "Distance lookup unavailable"
    end
    return ObjectsDistance2D(first, second)
end

-- 可选。只在离线测试地图的界面加载完毕后，去掉下面这段代码的行首注释，执行一次。
-- 在地编里将两名单位的脚本名设为 ProbeA 和 ProbeB。输出需要 EnhancerCorona。
-- local a, errA = readNamed("ProbeA")
-- local b, errB = readNamed("ProbeB")
-- local message
-- if a and b then
--     local hp, healthError = readHealth(a.id)
--     local dist, distanceError = distance2D(a.id, b.id)
--     if hp and dist ~= nil then
--         message = "A HP " .. hp.current .. " / initial " .. hp.initial .. "   XY distance " .. dist
--     else
--         message = healthError or distanceError
--     end
-- else
--     message = errA or errB
-- end
-- if exMessageAppendToMessageArea then
--     exMessageAppendToMessageArea(message or "Probe unavailable")
-- end

-- 在建筑附近查找最近的存活步兵，不用在地编里给每名步兵命名。
-- 返回局内编号、平面距离。没有找到时返回 nil。
local nearestInfantry = function(name, radius)
    local anchor = GetObjectByScriptName(name)
    if not anchor then return nil end
    local x, y, z = ObjectGetPosition(anchor)
    if not x then return nil end
    local filter = CreateObjectFilter({Rule="ANY", Include="INFANTRY"})
    if not filter then return nil end
    local area = {X=x, Y=y, Z=z, Radius=radius, DistType="CENTER_2D"}
    local units, count = ObjectFindObjects(anchor, area, filter)
    if not units then return nil end
    local nearestId, best
    for i = 1, count do
        local unit = units[i]
        if ObjectIsAlive(unit) then
            local distance = ObjectsDistance2D(anchor, unit)
            if distance and (best == nil or distance < best) then
                best = distance
                nearestId = ObjectGetId(unit)
            end
        end
    end
    return nearestId, best
end

-- 在定义函数的同一段脚本里调用，留给后续地图动作按编号重新查找。
-- Oil_Id = nearestInfantry("ProbeA", 300)
-- 稍后执行时，先确认原来那名步兵依然存活。
-- local unit = Oil_Id and GetObjectById(Oil_Id)
-- if unit and ObjectIsAlive(unit) then
--     local hp = ObjectGetCurrentHealth(unit)
--     if hp and exMessageAppendToMessageArea then
--         exMessageAppendToMessageArea("HP " .. hp)
--     end
-- end
