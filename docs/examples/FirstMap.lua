-- RA3E / Lua 4.0.1
-- 供作者摘用。下面只定义局部函数，单独加载不会执行查询或注册事件。
-- 在同一段脚本里放入所需的函数和调用示例。对象需已在地图上创建。

-- 可选。在地图脚本中执行一次，显示 RA3E 声明的版本。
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
