# RA3E 常用 Lua 扩展速查

[地图练习](lua.md) · [按主题查找](examples/README.md) · [RA3LuaBridge 示例](examples/Examples.lua) · [EnhancerCorona 函数与回调](examples/EnhancerCorona.lua)

| 常见需求 | 推荐入口 |
| --- | --- |
| 按地编名找单位并确认是否存活 | `GetObjectByScriptName`、`ObjectIsAlive` |
| 区分场上实例、对象模板与所属玩家 | `ObjectGetId`、`ObjectGetInstanceId`、`ObjectPlayerScriptName` |
| 筛选据点周围的步兵或特定单位 | `CreateObjectFilter`、`ObjectFindObjects` |
| 测算距离或追踪移动轨迹 | `ObjectsDistance2D`、`ObjectGetPreviousPosition` |
| 查询驻军、载具乘员与附着关系 | `ObjectGetContainedPassengers`、`ObjectGetAttachers` |
| 统计生命值、矿脉采量与部队价值 | `ObjectGetCurrentHealth`、`ObjectGetGatheredOreAmount`、`GetPlayerAllUnitsValue` |
| 在屏幕上输出本地化提示 | `TextTranslate`、`exMessageAppendToMessageArea` |

本页精选了 35 个高频接口。**无 `ex` 前缀的由 RA3LuaBridge 提供，带 `ex` 前缀的由 EnhancerCorona 提供**，均同时在对象脚本与隔离地图脚本中注册（不涵盖动画脚本）。地图脚本需开启 `isolatedLuaStateForMapScript`；调用 `ex` 系列接口还需开启 `loadEnhancerCorona` 并确保插件加载成功，配置参见 [RA3E 当前配置](../Additional/Data/Scripts/RA3LuaBridge.json)。

如果一张地图需要同时兼容多个模组，建议先[读取 `RA3E_VERSION`](lua.md#在地图里识别-ra3e) 识别环境，再对所需函数逐一判空。

**阅读约定**：下表中的 `a`、`b`、`unit` 等对象参数通常同时接受引擎传入的对象表或局内数字对象 ID；所有示例遵循 Lua 4.0.1 语法。多数 LuaBridge 查询在失败时返回 `nil, err`——只需首返回值时可直接写 `local a = GetObjectByScriptName("ProbeA")`。布尔型查询通常返回 `1` 或 `nil`，注意在 Lua 4 中数字 `0` 同样为真。

## 查找、辨认与归属

| 调用方式 | 返回值与使用要点 |
| --- | --- |
| `GetObjectByScriptName("ProbeA")` | 按地图编辑器中的脚本名取对象表（不能传入 XML 模板名或中文显示名）。 |
| `ObjectGetId(a)` | 获取对象的局内数字 ID；同模板造出的两个单位拥有各自独立的编号。 |
| `GetObjectById(id)` | 用局内编号反查对象表；跨帧使用时请先确认对象依然存在。 |
| `ObjectIsAlive(a)` | 对象存在且未标记销毁时返回 `1`，否则返回 `nil`（不保证当前可选中或可攻击）。 |
| `ObjectIsDisabled(a)` | 命中任意禁用状态位时返回 `1`，否则返回 `nil`；第二参数可传入禁用位掩码或引擎识别的标志名。 |
| `ObjectsIsSame(a, b)` | 比较两个引用是否指向同一局内编号，一致返回 `1`，否则返回 `nil`；调用前先确保双方有效，以免将无效参数误判为相同。 |
| `ObjectPlayerScriptName(a)` | 返回所属玩家的脚本名（如 `Player_1`）；当前配置下玩家存在但无脚本名时返回空串，玩家指针无效时仍可能报错。 |
| `ObjectGetInstanceId(a)` | 返回对象所用模板的数字实例 ID；由同一模板创建的多个单位返回相同值。 |
| `ObjectGetInstanceIdHexString(a)` | 上一项的大写十六进制字符串形式，不含 `0x` 前缀，且不保证左侧补零至 8 位。 |
| `FastHash("OilDerrick")` | 计算引擎的小写快速哈希值，适合与已知模板名比对，不能用来直接查找某座具体油井。 |

例如，拿到 `a`、`b` 两个对象后，可以这样区分「是不是同一座建筑」与「是不是同一种模板」：

```lua
if a and b and ObjectIsAlive(a) and ObjectIsAlive(b) then
    local sameObject = ObjectsIsSame(a, b)
    local first = ObjectGetInstanceId(a)
    local second = ObjectGetInstanceId(b)
    local sameTemplate = first and second and first == second
end
```

## 坐标与范围筛选

| 调用方式 | 返回值与使用要点 |
| --- | --- |
| `ObjectGetPosition(a)` | 返回 `x, y, z` 三个坐标；失败时返回 `nil, nil, nil, err`。 |
| `ObjectGetPreviousPosition(a)` | 返回上一位置的三维坐标；缺少历史位置时会回落到缓存坐标，刚生成的单位不宜据此推算移速。 |
| `ObjectGetTransform(a)` | 返回含 12 个数字的表，按行存储 3×4 变换矩阵，其中第 4、8、12 项依次对应 X、Y、Z 坐标。 |
| `ObjectsDistance2D(a, b)` | 返回两点的 XY 平面直线距离（忽略高度差）。 |
| `ObjectsDistance3D(a, b)` | 返回包含高度差的三维直线距离；无论 2D 还是 3D 距离，都不能直接说明单位能否到达或开火。 |
| `CreateObjectFilter(spec)` | 根据规则表创建可复用的对象筛选器，`Include` / `Exclude` 填写 XML 中的 `KindOf` 标志。 |
| `ObjectTestTargetObjectWithFilter(a, b, filter)` | 以 `a` 所属玩家为阵营关系参照检测目标 `b`；匹配返回 `1`，不匹配返回 `nil`，参数有误时附带错误信息。 |
| `ObjectFindObjects(a, area, filter)` | 返回按对象 ID 排序的对象表数组及数量。`area` 需提供数字 `X, Y, Z, Radius` 与字符串 `DistType`；`area` 为 `nil` 时遍历全图，`filter` 为 `nil` 时不设筛选条件。 |

下面的例子统计 `ProbeA` 周围 200 范围内的所有步兵（不限阵营）。需要反复查询时，建议在同一 Lua 环境中复用筛选器；如果创建筛选器失败应立即跳过查找，避免误把 `nil` 传给 `ObjectFindObjects` 导致全类型命中：

```lua
local a = GetObjectByScriptName("ProbeA")
local infantry = CreateObjectFilter({Rule = "ANY", Include = "INFANTRY"})
if a and infantry then
    local x, y, z = ObjectGetPosition(a)
    if x then
        local area = {X = x, Y = y, Z = z, Radius = 200, DistType = "CENTER_2D"}
        local units, count = ObjectFindObjects(a, area, infantry)
        if units and exMessageAppendToMessageArea then
            exMessageAppendToMessageArea("Infantry nearby " .. count)
        end
    end
end
```

`DistType` 除 `CENTER_2D`（平面中心距）外，还支持 `CENTER_3D`、`CIRCLE`、`SPHERE` 与 `EXTENTS_3D`。底层机制上，范围查找走空间分区，全图查找走对象表，两者覆盖装饰物或特殊对象的范围可能存在差异；出于性能考虑，切忌逐帧执行全图扫描。

## 载具、驻军、附着与目标

| 调用方式 | 返回值与使用要点 |
| --- | --- |
| `ObjectGetContainerObject(unit)` | 返回当前容纳该单位的载具或建筑对象表；不在容器内时返回 `nil`。 |
| `ObjectGetContainedPassengers(transport)` | 返回乘员对象表数组与数量；不具备容纳模块时返回空表与 `0`。 |
| `ObjectGetAttachers(host)` | 返回当前附着在 `host` 上的对象数组与数量。 |
| `ObjectGetAttachees(unit)` | 返回 `unit` 通过附着模块连接的目标数组与数量（方向与上一项相反）。 |
| `ObjectGetProducerObject(unit)` | 返回仍可查到的生产者对象表；未记录或已销毁时返回 `nil`。 |
| `ObjectGetTarget(unit)` | 返回当前锁定的目标对象表；无目标对象时返回 `nil`（仅凭 `nil` 无法区分强制攻地与空闲状态）。 |

遍历载具乘员时，请先判断首返回值非空，避免查询失败时误把第二返回值的错误信息当成循环次数：

```lua
local passengers, count = ObjectGetContainedPassengers(transport)
if passengers then
    for i = 1, count do
        local passengerId = ObjectGetId(passengers[i])
        -- 在此处理当前乘员的编号
    end
end
```

## 生命值、矿脉与经济

| 调用方式 | 返回值与使用要点 |
| --- | --- |
| `ObjectGetCurrentHealth(unit)` | 返回当前生命值；缺少有效生命模块时返回 `nil, err`。 |
| `ObjectGetInitialHealth(unit)` | 返回初始生命值；升级或属性修正会改变生命上限，请勿盲目将其当作最大生命值分母。 |
| `ObjectGetInitialOreAmount(node)` | 返回矿脉模块定义的最大储量（参数应传矿脉本身，而非矿车或矿场）。 |
| `ObjectGetGatheredOreAmount(node)` | 返回该矿脉累计已采量；计算剩余储量时需结合最大储量与地图规则。 |
| `ObjectGetValue(unit)` | 按模板与所属玩家估算单位造价（可额外指定生产者与覆盖造价），结果未必等同于实际扣款。 |
| `GetPlayerAllUnitsValue(unit)` | 返回所属玩家在 `UNITS` 集合中的总价值。 |
| `GetPlayerAllUnitsStructuresValue(unit)` | 返回所属玩家在 `UNITS_AND_STRUCTURES` 集合中的总价值。这两项也支持直接传玩家脚本名；匹配到多个玩家时会累加，未匹配时返回 `0`。 |

例如，分别统计 `Player_1` 的纯部队价值与含建筑总价值（如需查询当前资金余额，请改用 `exPlayerGetCurrentMoney`）：

```lua
local units = GetPlayerAllUnitsValue("Player_1")
local total = GetPlayerAllUnitsStructuresValue("Player_1")
```

## 本地化、消息与地编数据

| 调用方式 | 返回值与使用要点 |
| --- | --- |
| `TextTranslate("NAME:AlliedEngineer")` | 按当前游戏语言查询 UTF-8 译文（不要加 APT 风格的 `$` 前缀）。缺键时可能同时返回原键名与错误信息，务必检查第二返回值。 |
| `exMessageAppendToMessageArea(text)` | 向左下角消息区追加一行文本，需等待界面加载完毕后再调用。底层固定返回 `0`，不能据此判断文字是否成功显示。 |
| `exTerrainGetHeightByPos(x, y)` | 传入地图有效 XY 坐标，返回对应位置的地形高度（不代表飞行单位的实际飞行高度）。 |
| `exCounterGetByName("ProbeCount")` | 按地编计数器名称取值；找不到该计数器时返回 `-2147483648`。 |

例如，读取当前语言包中的盟军工程师名称，并在缺键时自动回退到简短英文：

```lua
if TextTranslate and exMessageAppendToMessageArea then
    local text, err = TextTranslate("NAME:AlliedEngineer")
    exMessageAppendToMessageArea(err and "Engineer" or text)
end
```

> **联机同步提醒**：本地化文本、界面可用性、画面显示及客户端本地偏好因人而异，切勿让它们介入单位生成、伤害结算或胜负判定；调试消息也请仅用于离线验证。调用任意扩展函数前，均应确认对应插件已加载。

## 源码对应位置

- **RA3LuaBridge**（对照 RA3LuaInterop `6559876`）：函数注册与 `FastHash` 在 `RA3LuaBridge/RA3LuaBridge.cpp`，对象与玩家查询在 `GameObject.cpp`，筛选器与距离枚举在 `ObjectFilter.cpp` 与 `PartitionManager.hpp`，译文查询在 `GameText.cpp`。
- **EnhancerCorona**（对照 `c9d6395`）：环境挂载在 `Lua/Ra3Lua.cpp`，消息、地形与计数器注册在 `Lua/LuaExtRegistry.cpp`，`ex` 前缀包装与返回值转换在 `Lua/LuaFuncExt.h`。

本页基于上述源码核对签名与行为约定；不同发布版 DLL 可能存在细微差异，实际接入时请结合目标客户端逐项验证。
