-- RA3LuaBridge  |  地图与模组脚本示例  |  Lua 4.0.1
-- 沿用最初的 Examples.lua（2026-07-03 版）的 0–49 号主题和示例顺序。
-- 以原手册中的用法为主，按 RA3LuaInterop 6559876 核对。第 11 节写回矩阵是社区补充。
-- 在支持地图 Lua 的模组中，可从 ../lua.md 和 FirstMap.lua 开始。ex 开头的接口另见 EnhancerCorona.lua。
-- 地编百科参考 https://www.yuque.com/muzeqaq/ra3mapwiki/rg4gm1ibq054y6o4
--
-- 怎么查   搜函数名或中文主题。正文编号用双层方括号，例如第 20 节搜两个左方括号再接 20。
-- 怎么用   只复制需要的片段。文件开头直接返回，单独加载也不会执行示例。各小节独立。
-- 环境     地图表示启用隔离的地图脚本，对象表示游戏逻辑脚本，动画只限动画事件。
--          通用表示注册范围覆盖三类环境。只在正确上下文使用，不要让本机动画或界面状态决定同步逻辑。
-- 对象     self、other、target 代表事件对象。地图中先按脚本名查找，见第 20 节。
--          多数对象参数接受表或编号。使用数字下标依次处理列表，失败时先看首个返回值。
-- 约定     Lua 4 里数字 0 也是真值。查询 0/1 的接口要显式比较。不要将本机状态用于联机判定。
-- 示例     请在离线测试地图单独试用写入操作。日冕专属模板与示意名需改成所在模组实际提供的资源。
--          以下列出注册范围，不表示每个函数都已经过实机测试。

-- 目录
--
--  入口和玩家
--   0   地编参数与升级检查
--       EvaluateCondition  ExecuteAction  ObjectHasUpgrade
--   1   加载对象脚本文件
--       RunRA3Lua
--   2   调试输出（可选插件）
--       PrintLine
--   3   临时设置地编的 <This Player>
--       SetWorldBuilderThisPlayer
--   4   所属玩家与玩家脚本名
--       ObjectPlayerScriptName
--
--  筛选、位置和生命值
--   5   名称哈希与十六进制数字
--       FastHash  HexToUInt32
--   6   创建对象过滤器
--       CreateObjectFilter
--   7   测试单个目标
--       ObjectTestTargetObjectWithFilter
--   8   区域筛选、全图查找与遍历顺序
--       ObjectFindObjects
--   9   读取或设置坐标
--       ObjectGetPosition  ObjectSetPosition
--  10   平面距离与空间距离
--       ObjectsDistance2D  ObjectsDistance3D
--  11   变换矩阵、方向与旋转
--       ObjectGetTransform  ObjectSetTransform
--  12   局内对象编号
--       ObjectGetId
--  13   当前与初始生命值
--       ObjectGetCurrentHealth  ObjectGetInitialHealth
--
--  资源和界面
--  14   矿脉储量、开采量和枯竭播报
--       ObjectGetInitialOreAmount  ObjectGetGatheredOreAmount  ObjectResetOreNodeBehaviorEvaState
--       ObjectSetGatheredOreAmount
--  15   建造面板的下一组序号
--       ObjectGetBuildPagesNextIndices  ObjectSetBuildPagesNextIndices
--  16   渲染脚本 SCRAPE 变量
--       ScrapeSetBool  ScrapeSetFloat
--  17   调用界面 ActionScript（可选插件）
--       InvokeAptFunction
--
--  对象关系和生产
--  18   两个表是否表示同一对象
--       ObjectsIsSame
--  19   用局内编号找对象
--       GetObjectById
--  20   用地编脚本名找对象
--       GetObjectByScriptName
--  21   附着关系的两端
--       ObjectGetAttachers  ObjectGetAttachees
--  22   载具、容器与乘客
--       ObjectGetContainerObject  ObjectGetContainedPassengers
--  23   生产队列、项目和进度
--       ObjectGetProductionQueues
--  24   玩家威胁度
--       ObjectGetRedAlertCurrentThreatLevel  ObjectSetRedAlertCurrentThreatLevel
--  25   前一帧坐标与移速估算
--       ObjectGetPreviousPosition
--
--  武器、目标和经济
--  26   引爆抛射体
--       ObjectDetonateProjectile
--  27   向目标或坐标发射临时武器
--       ObjectCreateAndFireTempWeaponToTarget
--  28   当前目标与旧函数名
--       ObjectFindTarget  ObjectGetTarget
--  29   生产者与创建者
--       ObjectGetProducerObject
--  30   对象造价与价格修正
--       ObjectGetValue
--  31   玩家单位和建筑的总价值
--       GetPlayerAllUnitsValue  GetPlayerAllUnitsStructuresValue
--  32   检查注册集合的成员
--       ObjectIsInGlobalRegisteredObjectSet  ObjectIsInPlayerRegisteredObjectSet
--  33   取得整个注册集合
--       CopyGlobalRegisteredObjectSet  CopyPlayerRegisteredObjectSet
--
--  武器状态、属性与事件
--  34   武器槽、武器顺序与弹药量
--       ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount  ObjectSetWeaponSetUpdateWeaponCurrentAmmoCount
--       ObjectGetWeaponSetUpdateWeaponMaxAmmoCount
--  35   下一发使用的发射骨骼
--       ObjectGetWeaponSetUpdateWeaponCurrentWeaponLaunchBoneIndex
--  36   瘫痪状态与状态位
--       ObjectIsDisabled  ParseDisabledBitFlags
--  37   对象存活检测
--       ObjectIsAlive
--  38   属性修正的查找、应用和移除
--       FindAttributeModifier  ObjectGetAttributeModifier  ObjectLoadAttributeModifier
--       ObjectUnloadAttributeModifier
--  39   增强武器事件与回调字段
--       LuaNugget_Warhead
--  40   指定目标、自定义索敌与延迟
--       ObjectSetAssignedTarget  ObjectIsTargetAssignedTarget  ObjectSetCustomTargetChooserData
--       ObjectSetTargetChooserNextAutoAcquireDelay
--
--  性能、存档与显示
--  41   性能计时与垃圾回收
--       GarbageCollectAll  HighResolutionClock
--  42   预计伤害列表
--       ObjectGetVirtualDamages  ObjectSetVirtualDamages  ObjectAddVirtualDamage
--  43   自定义存档与恢复
--       OnSaveGame  SavedGameDataTable
--  44   翻译、格式化与显示
--       TextTranslate
--
--  调试、移动与抛射体
--  45   下一个对象编号
--       GetNextObjectId
--  46   地编队伍与 AI 调试
--       GetPlayersSquadDebugData
--  47   切换运动模式
--       ObjectChooseLocomotorSet
--  48   模板的实例哈希与十六进制表示
--       ObjectGetInstanceId  ObjectGetInstanceIdHexString
--  49   贝塞尔抛射体、轨迹和调试数据
--       ObjectGetBezierProjectileBeginPoint  ObjectGetBezierProjectileEndPoint
--       ObjectGetBezierProjectileTargetId  ObjectSetBezierProjectileBeginPoint
--       ObjectSetBezierProjectileEndPoint  ObjectSetBezierProjectileTargetId
--       ObjectForceBezierProjectileMakeNewPath  ObjectGetBezierProjectileProgress
--       ObjectSetBezierProjectileProgress  ObjectGetBezierProjectileDebugData
--       RegisterBezierModification

if 1 then return end

-- [[0]]  地编参数与升级检查
-- 开启 fixObjectHasUpgrade 时覆盖原函数    ObjectHasUpgrade
do
  -- 引擎修复
  -- RA3E 已开启 fixLuaWorldBuilderScriptApiArguments。下例演示对象、比较符和坐标。
  -- 例如，现在可以直接把单位的 table 传入 EvaluateCondition 而无需命名。
  -- 此外，Comparison 类型的参数可以直接传字符串，而不再需要传数字或是借助 CompareTable。
  -- 例如
  if EvaluateCondition("UNIT_HEALTH", self, ">", 50) then
    -- ...
  end
  -- 该版本还修复了 PositionCoordinate 类型的参数，现在可以直接以 table 的形式传入。
  -- 例如
  ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION",
    "NAME",
    "JapanAntiVehicleInfantry",
    "Player_1/teamPlayer_1",
    { X=500, Y=200, Z=300 }, -- 位置
    30 -- 朝向
  )
  -- 在 RA3E 中 fixObjectHasUpgrade 已开启。只传入当前模组里确实存在的升级名。
  -- 现在 ObjectHasUpgrade 能够正确检测单位升级以及玩家升级。
  -- 假如拥有升级，返回 1，假如没有升级，返回 nil
  if ObjectHasUpgrade(self, "Upgrade_AlliesFaction") then
    -- ...
  end
end

-- [[1]]  加载对象脚本文件
-- 仅对象    RunRA3Lua
do
  -- 只在对象脚本中注册。先把扩展脚本加入模组，路径相对于游戏虚拟文件系统。
  -- 例如把 MyUnits.lua 放入 Additional/Data/Scripts/。不要让文件循环包含。
  -- 地图作者用 docs/lua.md 的地编入口。以下调用读取模组路径。
  RunRA3Lua("Data\\Scripts\\MyUnits.lua")
end

-- [[2]]  调试输出（可选插件）
do
  -- PrintLine 来自可选的调试插件，发布环境可能没有。调用前先检查函数是否存在。
  if PrintLine then
    PrintLine("Hello World!")
  end
  -- 需要在游戏内显示消息时，另见 EnhancerCorona.lua 中的 exMessageAppendToMessageArea。
end

-- [[3]]  临时设置地编的 <This Player>
-- 对象、地图    SetWorldBuilderThisPlayer
do
  -- 对象脚本中，临时让地编动作里的 <This Player> 指向 self 的所属玩家。
  -- 地编动作自己已经建立的上下文通常不需要再设置。只在此范围内使用 previous。
  local previous, err = SetWorldBuilderThisPlayer(self)
  if previous then
    local lowPower = EvaluateCondition("PLAYER_EXCESS_POWER_COMPARE_VALUE", "<This Player>", "<=", 0)
    SetWorldBuilderThisPlayer(previous)
    if lowPower then
      -- 已经恢复原上下文，可以在这里处理结果。
    end
  end
end

-- [[4]]  所属玩家与玩家脚本名
-- 通用    ObjectPlayerScriptName
do
  -- 玩家脚本名与屏幕昵称不同。对象有效但缺少名称时，RA3E 的修复可能返回空串。
  local owner, err = ObjectPlayerScriptName(self)
  if owner == "Player_1" then
    -- ...
  end
  -- 玩家名可交给引擎解析。例如 Player_1、<1st Human Player>。
  -- <This Player> 需要地编上下文，设置和恢复见 [[3]]。复数表达式只取第一位玩家。
  local enemy = ObjectPlayerScriptName("<1st Human Player's Enemies>")
end

-- [[5]]  名称哈希与十六进制数字
-- 通用    FastHash  HexToUInt32
do
  -- FastHash 对名称按小写计算游戏哈希。模板哈希、局内对象编号是两类值，见 [[12]] 和 [[48]]。
  local templateHash = FastHash("JapanAntiVehicleInfantry")
  local sameHash = templateHash == FastHash("japanantivehicleinfantry")
  -- HexToUInt32 把十六进制字符串作为数字解析。无效输入可返回 NaN，不能仅检查 nil。
  local u = HexToUInt32("0x683C7936")   -- 1748793654
end

-- [[6]]  创建对象过滤器
-- 通用    CreateObjectFilter
do
  -- 创建过滤器
  -- 常用字段对应 XML 的 ObjectFilter。创建失败先检查返回值，不要把失败结果当作无过滤条件。
  local filter, err = CreateObjectFilter({
    Rule="ANY",
    Relationship="ENEMIES NEUTRAL ALLIES",
    Include="SMALL_MISSILE PROJECTILE",
    StatusBitFlagsExclude="IGNORING_POWER_DOWN",
    -- IncludeThing 与 ExcludeThing 可以混用模板名和模板哈希，替换为你需要的对象。
    IncludeThing={
      "SovietAntiNavyShipTech2TorpedoProjectile",
      FastHash("JapanInterceptorAircraft")
    },
    ExcludeThing={
      "JapanScoutInfantry",
      FastHash("AlliedAntiVehicleVehicle"),
    }
  })
  -- 虽然可以随时创建任意数量的过滤器，
  -- 但是还是建议提前创建好过滤器，然后重复使用已经创建好的过滤器
  -- 而不是每次都重新创建相同的过滤器
end

-- [[7]]  测试单个目标
-- 通用    ObjectTestTargetObjectWithFilter
do
  -- self 是判断敌我关系的参照对象，target 是被检测对象。filter 取自 [[6]]。
  -- 通过返回 1，未通过为 nil。第二个返回值可区分无效参数。
  if filter then
    local match, err = ObjectTestTargetObjectWithFilter(self, target, filter)
    if match == 1 then
      -- ...
    end
  end
end

-- [[8]]  区域筛选、全图查找与遍历顺序
-- 通用    ObjectFindObjects
do
  -- 区域搜索走空间分区。可找到没有 Lua 模块的对象，但 INERT、OPTIMIZED_PROP 等装饰物可能不在分区中。
  -- 先在事件中取得 self。下面只查敌方步兵，并按返回数组的数字下标依次处理。
  local filter, filterError = CreateObjectFilter({Rule="ANY", Relationship="ENEMIES", Include="INFANTRY"})
  local x, y, z, positionError = ObjectGetPosition(self)
  if x and filter then
    local matched, count = ObjectFindObjects(self, {
      X=x, Y=y, Z=z, Radius=200, DistType="CENTER_2D"
    }, filter)
    if matched then
      for i = 1, count do
        local current = matched[i]
        -- 例如读取 ObjectGetCurrentHealth(current)
      end
    end
    -- 不筛选阵营或类型时，参照对象与过滤器可传 nil。
    local nearby, nearbyCount = ObjectFindObjects(nil, {
      X=x, Y=y, Z=z, Radius=200, DistType="CENTER_2D"
    }, nil)
    -- 只有第二个参数为 nil 时才走全图搜索。含 Relationship 时要传参照对象。
    local all, total = ObjectFindObjects(self, nil, filter)
  end
  -- 查找失败时第二个值可能是错误说明，不要当作数量。查矿车等固定集合优先看 [[33]]。
  -- 避免每帧全图扫描，能复用时在同一 Lua 环境中保留过滤器。
end

-- [[9]]  读取或设置坐标
-- 通用    ObjectGetPosition
-- 对象、地图    ObjectSetPosition
do
  -- 获取失败时错误在第四个返回值。两种写法择一，省略 z 时保留被移动对象原有高度。
  local x, y, z, err = ObjectGetPosition(self)
  if x then
    local moved, why = ObjectSetPosition(other, x + 50, y)
    -- local moved, why = ObjectSetPosition(other, x + 50, y, z)
  end
end

-- [[10]]  平面距离与空间距离
-- 通用    ObjectsDistance2D  ObjectsDistance3D
do
  -- 返回两对象之间的直线距离，例子分别忽略和计入高度差。
  local planar, err2 = ObjectsDistance2D(self, other)
  local spatial, err3 = ObjectsDistance3D(self, other)
end

-- [[11]]  变换矩阵、方向与旋转
-- 通用    ObjectGetTransform
-- 对象、地图 · 社区补充    ObjectSetTransform
do
  -- 获取一个包含单位的坐标、旋转、缩放信息的矩阵
  -- 这个矩阵有 12 个元素（table[1]、table[2] …… table[12]）
  -- 可以视为一个 3 行 4 列 的矩阵
  -- ┏               ┓
  -- ┃ m11 m12 m13 X ┃
  -- ┃ m21 m22 m23 Y ┃
  -- ┃ m31 m32 m33 Z ┃
  -- ┗               ┛
  -- 在 lua 的 table 里实际上则是
  -- local table = { m11, m12, m13, X, m21, m22, m23, Y, m31, m32, m33, Z }
  -- 其中 XYZ 是单位的坐标，剩下的则是一个 3x3 矩阵，可以用来代表旋转、缩放、拉伸、扭曲、镜像翻转等，或者是这些操作的组合。
  local matrix = ObjectGetTransform(self)
  if not matrix then return end
  local x, y, z = matrix[4], matrix[8], matrix[12]
  -- 获取单位的方向向量：把单位的默认方向向量 { X=1, Y=0, Z=0, W=0 } 乘以旋转矩阵
  local direction = {
    X = (matrix[1] * 1 + matrix[2] * 0 + matrix[3] * 0 + matrix[4] * 0),
    Y = (matrix[5] * 1 + matrix[6] * 0 + matrix[7] * 0 + matrix[8] * 0),
    Z = (matrix[9] * 1 + matrix[10] * 0 + matrix[11] * 0 + matrix[12] * 0)
  }
  -- 简化之后，其实就是
  local direction = { X=matrix[1], Y=matrix[5], Z=matrix[9] }
  -- 假如无视高度，就能得到 2D 的方向向量
  local direction2D = { X=matrix[1], Y=matrix[5] }
  -- 假如需要计算 2D 角度，可以使用 atan2 函数
  local angle = atan2(direction2D.Y, direction2D.X)
  -- 3D 角度（俯仰、偏航、滚转）的计算方法则更加复杂，
  -- 可以自行在网上搜索 3D Rotation Matrix to Euler Angles，
  -- 也就是 3D 旋转矩阵转换到欧拉角的方法。
  -- 社区用例见 https://www.yuque.com/muzeqaq/ra3mapwiki/pdogu5pvyw70fkfs
  -- 先取得当前矩阵，改完再写回，保留其余 11 个分量。在对象或隔离地图脚本中使用。
  matrix[4] = x + 10
  local ok, err = ObjectSetTransform(self, matrix)
end

-- [[12]]  局内对象编号
-- 通用    ObjectGetId
do
  -- 获取单位的数字 ID，只用于当前对局。记录后再次查找时仍要检查对象是否存在
  -- 游戏自带的 ObjectDescription 返回的字符串也会包含这个 ID
  -- 但是使用这个函数比使用 ObjectDescription 更快，也更简单
  local objectId = ObjectGetId(self)
end

-- [[13]]  当前与初始生命值
-- 通用    ObjectGetCurrentHealth  ObjectGetInitialHealth
do
  -- 获取单位的血量
  local health = ObjectGetCurrentHealth(self) -- 当前血量
  local initialHealth = ObjectGetInitialHealth(self) -- 初始血量
  -- 假如单位不存在或者单位没有 ActiveBody 模块，会返回 nil
  -- 失败还可取得第二个返回值作为错误信息。初始血量与当前血量上限可能不同。
end

-- [[14]]  矿脉储量、开采量和枯竭播报
-- 通用    ObjectGetInitialOreAmount  ObjectGetGatheredOreAmount
-- 对象、地图    ObjectResetOreNodeBehaviorEvaState  ObjectSetGatheredOreAmount
do
  -- 操作矿脉，例如获取以及设置开采的矿石数量
  -- self 需要是一个有 OreNodeBody 模块的单位（例如矿脉）
  local maxOreAmount = ObjectGetInitialOreAmount(self) -- 矿脉一开始有多少矿石
  local gatheredOreAmount = ObjectGetGatheredOreAmount(self) -- 矿脉已经被开采了多少矿石
  if not maxOreAmount or not gatheredOreAmount then return end
  ObjectSetGatheredOreAmount(self, maxOreAmount) -- 让矿脉干枯
  ObjectSetGatheredOreAmount(self, 0) -- 让矿脉恢复到初始状态
  -- 上面让矿脉干枯的操作，假如重复执行，让矿脉满了又干枯，
  -- 并不会重新触发“矿脉已枯竭”的 EVA 播报。这是因为 EVA 播报默认只会播放一次。
  -- 假如想要重新播报，需要在设置矿石数量之前，重置矿脉的 EVA 播报状态。
  ObjectResetOreNodeBehaviorEvaState(self)
  ObjectSetGatheredOreAmount(self, maxOreAmount)
end

-- [[15]]  建造面板的下一组序号
-- 通用    ObjectGetBuildPagesNextIndices  ObjectSetBuildPagesNextIndices
do
  -- 已经存在的序号不会被修改，只能修改下一个序号。
  -- 调用下面这个函数能够获取 self 所属玩家的建造面板的下一组序号。
  local indices = ObjectGetBuildPagesNextIndices(self)
  if not indices then return end
  -- 这个 indices 包含所有建造类型（参见 xsd 里的 ProductionQueueType）
  indices[1] = 11 -- MAIN_STRUCTURE
  indices[2] = 13 -- OTHER_STRUCTURE
  indices[3] = 17 -- INFANTRY
  indices[4] = 19 -- VEHICLE
  -- 然后，把修改后的 indices 传回去就可以了。
  ObjectSetBuildPagesNextIndices(self, indices)
end

-- [[16]]  渲染脚本 SCRAPE 变量
-- 通用    ScrapeSetBool  ScrapeSetFloat
do
  -- 需要自己的渲染脚本已经声明 SCOPE 和 NAME。RA3E 没有日冕专用的天空盒资源。
  -- 使用 nil 关闭。此版本对数值的处理特殊，源码按绝对值小于 0.0001 视作开启。
  ScrapeSetBool("SCOPE", "NAME", nil)
  -- 从第三个参数起传一到四个连续的浮点分量。
  ScrapeSetFloat("SCOPE", "NAME", 0.5)
  ScrapeSetFloat("SCOPE", "RGBA", 1, 0.5, 0, 1)
  -- 仅限渲染表现。不要以本机渲染结果驱动游戏逻辑。
end

-- [[17]]  调用界面 ActionScript（可选插件）
do
  -- InvokeAptFunction 属于可选 RA3AptPlugin 的 newMode 路径。先确认函数存在。
  -- 第一个参数为 MovieClip 路径，第二个为 ActionScript 函数名，后续参数转成字符串。
  -- 假设已把 MyPanel 编入游戏并在面板里定义 setHp。加载与调用应分开，等待界面就绪。
  if InvokeAptFunction then
    InvokeAptFunction("_level0", "createEmptyMovieClip", "myPanel", 100)
    InvokeAptFunction("_level0.myPanel", "loadMovie", "MyPanel.swf")
    -- 面板就绪后的另一次回调中使用
    -- InvokeAptFunction("_level0.myPanel", "setHp", "100")
  end
end

-- [[18]]  两个表是否表示同一对象
-- 通用    ObjectsIsSame
do
  -- 检测两个单位的 table 是否是同一个单位
  -- 在启用了 RA3LuaBridge 的新选项之后，每次 Lua 事件被调用时，self 都是一个全新的 table
  -- 因此无法再使用 self == other 来判断两个单位是否是同一个单位了
  -- 但是，可以使用下面这个函数来判断
  -- 内部比较编号。无效参数可能都解析成 0，因此先检查两个对象。
  if ObjectIsAlive(self) and ObjectIsAlive(other) and ObjectsIsSame(self, other) then
    -- ...
  end
end

-- [[19]]  用局内编号找对象
-- 通用    GetObjectById
do
  -- 根据数字 ID 获取一个单位的 table
  -- 假如这个单位不存在，会返回 nil
  local object, err = GetObjectById(objectId)
end

-- [[20]]  用地编脚本名找对象
-- 通用    GetObjectByScriptName
do
  -- 根据地编脚本命名获取一个单位的 table
  -- 可以理解为 SET_UNIT_REFERENCE 的逆操作
  -- 假如这个单位不存在，会返回 nil
  local object, err = GetObjectByScriptName("ProbeA")
end

-- [[21]]  附着关系的两端
-- 通用    ObjectGetAttachers  ObjectGetAttachees
do
  -- 返回附着在当前单位身上的单位的列表。
  -- 例如，假如 self 是矿车，那么可能返回包含蜻蜓以及信标、钱套子之类的列表
  local table, count = ObjectGetAttachers(self)
  if not table then return end
  for i = 1, count, 1 do
    ObjectDescription(table[i])
  end
  -- 返回当前单位所附着的目标。
  -- 例如，假如 self 是蜻蜓，那么可能返回包含矿车的列表。
  -- 一般来说这个列表只会有 0 个或者 1 个单位，除非 self 有多个 AttachUpdate 模块
  local table, count = ObjectGetAttachees(self)
  if not table then return end
  for i = 1, count, 1 do
    ObjectDescription(table[i])
  end
end

-- [[22]]  载具、容器与乘客
-- 通用    ObjectGetContainerObject  ObjectGetContainedPassengers
do
  -- 返回包含当前单位的单位。
  -- 例如，假如 self 是子炮台，那么可能返回大船。
  -- 假如 self 是标枪兵，那么可能返回多功能步兵车。
  local container = ObjectGetContainerObject(self)
  if container ~= nil then
    ObjectDescription(container)
  end
  -- 返回当前单位包含的乘客列表。
  -- 例如，假如 self 是多功能步兵车，那么可能返回包含标枪兵的列表
  local table, count = ObjectGetContainedPassengers(self)
  if not table then return end
  for i = 1, count, 1 do
    ObjectDescription(table[i])
  end
end

-- [[23]]  生产队列、项目和进度
-- 通用    ObjectGetProductionQueues
do
  -- 获取建造序列信息
  local productions, count = ObjectGetProductionQueues(self)
  if not productions then return end
  -- 一个单位可能有多个建造序列，遍历所有的建造序列
  for i = 1, count, 1 do
    local production = productions[i]
    -- Id 是数字序号
    if production.Id == 1 then
      -- ...
    end
    -- ModuleId 是 XML 里模块 ID 的哈希值
    if production.ModuleId == FastHash("ModuleTag_ProductionUpdate") then
      -- ...
    end
    for j = 1, production.QueueLength, 1 do
      local item = production.Queue[j]
      -- item.Type 可能是 "Object" 或者 "Upgrade"
      if item.Type == "Object" then
        -- ...
      elseif item.Type == "Upgrade" then
        -- ...
      end
      -- item.InstanceId 正在建造的单位或者升级的哈希值
      if item.InstanceId == FastHash("AlliedConstructionYard") then
        -- ...
      end
      local progress = item.ProductionPercentage
      local perFrame = item.ProductionPercentagePerFrame
      if progress and perFrame and perFrame > 0 then
        -- ...
      end
      if (item.ProductionFrames / 15) > 10 then
        -- ...
      end
      if item.BuildCost > 2500 then
        -- ...
      end
    end
  end
end

-- [[24]]  玩家威胁度
-- 通用    ObjectGetRedAlertCurrentThreatLevel
-- 对象、地图    ObjectSetRedAlertCurrentThreatLevel
do
  -- 读取 self 所属玩家的威胁度。下面的数值仅作写入示例。
  local threat, err = ObjectGetRedAlertCurrentThreatLevel(self)
  if threat and threat > 12345 then
    ObjectSetRedAlertCurrentThreatLevel(self, 54321)
  end
  -- 玩家字符串也可用。复数表达式只取第一位，不会给全部敌人赋值。
  local first = ObjectGetRedAlertCurrentThreatLevel("<1st Human Player's Enemies>")
end

-- [[25]]  前一帧坐标与移速估算
-- 通用    ObjectGetPreviousPosition
do
  -- 获取单位在前一帧的坐标（便于计算速度）
  local px, py, pz = ObjectGetPreviousPosition(self)
  local x, y, z = ObjectGetPosition(self)
  if not px or not x then return end
  local dx, dy, dz = x - px, y - py, z - pz
  local distance = sqrt(dx * dx + dy * dy + dz * dz)
  -- 单位也有可能根本没有移动，在这种情况下，distance 会是 0
  -- 请在做除法之前进行判断，避免除以 0
  -- 如果两次采样相隔一帧且每秒有 15 个模拟帧，换算为每秒位移要乘以 15。
  local speed = distance * 15
end

-- [[26]]  引爆抛射体
-- 对象、地图    ObjectDetonateProjectile
do
  -- 引爆抛射体。
  -- 假如 self 是一个抛射体，那么这个函数会让这个抛射体爆炸，并且造成伤害
  -- target 是目标单位
  -- 【注意】抛射体必须是由武器发射，或自行触发的（例如蜻蜓本身就是抛射体，它能在特定条件下触发自身）
  -- 假如是凭空生成的抛射体，那么这个函数无法将其引爆
  ObjectDetonateProjectile(self, target)
  -- 假如没有特别指定的目标单位，那么可省略或明确传入 nil
  -- ObjectDetonateProjectile(self, nil)
end

-- [[27]]  向目标或坐标发射临时武器
-- 对象、地图    ObjectCreateAndFireTempWeaponToTarget
do
  -- 向指定目标发射临时武器。请替换示意模板名，并使用有效的发射者
  -- X、Y、Z 是目标坐标，三个参数都是必须的，否则武器不会发射
  -- target 是目标单位
  ObjectCreateAndFireTempWeaponToTarget(self, "WeaponTemplateName", {
    X=x, Y=y, Z=z
  }, target)
  -- 假如没有特别指定的目标单位，那么可传 nil。两种写法择一，返回 1 不保证造成伤害
  ObjectCreateAndFireTempWeaponToTarget(self, "WeaponTemplateName", {
    X=x, Y=y, Z=z
  }, nil)
end

-- [[28]]  当前目标与旧函数名
-- 对象、地图    ObjectFindTarget  ObjectGetTarget
do
  -- 获取单位目标，优先获取当前右键目标，在没有右键目标的情况下获取当前自动索敌目标
  -- 假如单位没有目标，会返回 nil
  local target = ObjectGetTarget(self)
  -- ObjectGetTarget 在前面的版本里被称作 ObjectFindTarget
  -- 但实际上 ObjectGetTarget 是更加准确的名字
  -- ObjectFindTarget 为了保持兼容性，依然可以使用，效果相同，但仍然建议改用 ObjectGetTarget
end

-- [[29]]  生产者与创建者
-- 通用    ObjectGetProducerObject
do
  -- 获取单位的建造者（生产者）
  -- 例如可以通过矿车找到矿场，或者通过小飞机找到航母
  -- 假如单位没有建造者，或者建造者已经不存在于地图上，会返回 nil
  local producer = ObjectGetProducerObject(self)
end

-- [[30]]  对象造价与价格修正
-- 通用    ObjectGetValue
do
  -- 获取单位造价
  -- 第二个参数是可选的，传入一个生产建筑的 table，可以获取该单位在该建筑里的造价
  -- 第三个参数也是可选的，传入一个自定义的价格，可以根据玩家以及生产建筑的各种 buff 来计算造价
  local cost = ObjectGetValue(self)
  local adjusted = ObjectGetValue(self, producer)
  -- 一般来说，下面这个就会直接返回 1000（而不是单位原来的造价），
  -- 除非有特殊的 buff
  local quoted = ObjectGetValue(self, producer, 1000)
end

-- [[31]]  玩家单位和建筑的总价值
-- 通用    GetPlayerAllUnitsValue  GetPlayerAllUnitsStructuresValue
do
  -- 根据对象确定所属玩家。也可直接传入玩家脚本名。
  local unitCost = GetPlayerAllUnitsValue(self)
  local totalCost = GetPlayerAllUnitsStructuresValue("Player_1")
  -- 复数表达式返回多人的合计。未匹配到玩家时也可能得到 0。
  local enemiesTotalCost = GetPlayerAllUnitsValue("<1st Human Player's Enemies>")
  -- 如有地编上下文，还可以使用 "<This Player>"，见 [[3]]。
end

-- [[32]]  检查注册集合的成员
-- 通用    ObjectIsInGlobalRegisteredObjectSet  ObjectIsInPlayerRegisteredObjectSet
do
  -- 集合名来自 SDK 的 RegisteredObjectSetId。以下检查矿车，正常命中为 1，未命中为 nil。
  local anyHarvester = ObjectIsInGlobalRegisteredObjectSet(self, "GLOBAL_HARVESTERS")
  local ownHarvester = ObjectIsInPlayerRegisteredObjectSet(self, "HARVESTERS")
  -- 通过另一对象指定所属玩家。不要直接传第三个字符串参数。
  local theirHarvester = ObjectIsInPlayerRegisteredObjectSet(self, "HARVESTERS", other)
  -- 已知问题，计划修复。第三个参数传玩家名时，当前版本误把第二个参数的集合名当作玩家名。
  -- 需要按名称查询时，先取玩家集合再比较对象，见 [[33]]。
  local units, count = CopyPlayerRegisteredObjectSet("Player_1", "HARVESTERS")
  if units then
    for i = 1, count do
      if ObjectsIsSame(self, units[i]) then
        -- ...
      end
    end
  end
end

-- [[33]]  取得整个注册集合
-- 通用    CopyGlobalRegisteredObjectSet  CopyPlayerRegisteredObjectSet
do
  -- 获取玩家所有某一类型的单位
  -- 根据玩家以及 RegisteredObjectSetId 来判断
  -- 关于 RegisteredObjectSetId 的值，可以参考 Mod SDK 里的相关 XSD 文件
  -- 例如，假如想要获取玩家所有的矿车，可以这样
  local harvesters, count = CopyGlobalRegisteredObjectSet("GLOBAL_HARVESTERS")
  -- 也可以获取 self 所属的玩家，所拥有的，所有的矿车
  local owned, ownedCount = CopyPlayerRegisteredObjectSet(self, "HARVESTERS")
  -- 也可以传入字符串
  local human, humanCount = CopyPlayerRegisteredObjectSet("<1st Human Player>", "HARVESTERS")
  local units, unitCount = CopyPlayerRegisteredObjectSet("Player_1", "UNITS")
  local unitStructures, unitStructureCount = CopyPlayerRegisteredObjectSet("Player_2", "UNITS_AND_STRUCTURES")
end

-- [[34]]  武器槽、武器顺序与弹药量
-- 通用    ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount  ObjectGetWeaponSetUpdateWeaponMaxAmmoCount
-- 对象、地图    ObjectSetWeaponSetUpdateWeaponCurrentAmmoCount
do
  -- 先查本模组的 WeaponSetUpdate。下列六个槽内序号只说明日冕旧例，不能套用到 RA3E。
  -- 写入值不会自动限制在弹匣容量内，通常先查询上限。各示例单独使用。
  -- 获取以及设置单位武器的弹药量
  -- 单位必须有 WeaponSetUpdate 组件
  -- 通过 WeaponSlot 的 ID、Weapon 的 Ordering 和 WeaponSlot 中武器的序号来获取武器
  -- 注意，WeaponSlot 的 ID 并不是 WeaponSlot 的序号！
  -- 武器 Ordering 对应如下
  -- PRIMARY_WEAPON → 1
  -- SECONDARY_WEAPON → 2
  -- TERTIARY_WEAPON → 3
  -- QUATERNARY_WEAPON → 4
  -- QUINARY_WEAPON → 5
  -- 而「武器的序号」指的是当前 WeaponSlot 内，
  -- 该武器在「所有 Ordering 相同的 Weapon」里的序号
  -- 举例：日冕 3.192 维护者轰炸机的 WeaponSetUpdate 代码如下
  -- <WeaponSlotHardpoint
  --   ID="1">
  --   <Weapon Ordering="PRIMARY_WEAPON" Template="AlliedAntiGroundAircraftMissilePodWeapon" />
  --   <Weapon Ordering="PRIMARY_WEAPON" Template="AlliedAntiGroundAircraftMissilePodWeapon_AirPower" />
  --   <Weapon Ordering="PRIMARY_WEAPON" Template="AlliedAntiGroundAircraftMissilePodWeaponAuto" />
  --   <Weapon Ordering="PRIMARY_WEAPON" Template="AlliedAntiGroundAircraftMissilePodWeaponAuto_AirPower" />
  --   <Weapon Ordering="PRIMARY_WEAPON" Template="AlliedAntiGroundAircraftMissilePodWeaponAI" />
  --   <Weapon Ordering="PRIMARY_WEAPON" Template="AlliedAntiGroundAircraftMissilePodWeaponAI_AirPower" />
  -- </WeaponSlotHardpoint>
  -- WeaponSlot 的 ID 是 1，
  -- WeaponSlot 中所有武器的 Ordering 都是 PRIMARY_WEAPON，
  -- 这些 PRIMARY_WEAPON 武器的序号是从 1 到 6
  -- 假如这是一架属于人类玩家的、拥有先进航空学协议的维护者轰炸机，
  -- 想要获取它的武器弹药量，可以这样写
  local ammoCount = ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount(self, 1, 1, 2)
  -- 假如这是一架属于人类玩家的、拥有先进航空学协议和自动分弹升级的维护者轰炸机，
  -- 想要设置它的武器弹药量为 1000，可以这样写
  ObjectSetWeaponSetUpdateWeaponCurrentAmmoCount(self, 1, 1, 4, 1000)
  -- 假如这是一架属于 AI 的无协议维护者轰炸机，想要设置它的武器弹药量，可以这样写
  ObjectSetWeaponSetUpdateWeaponCurrentAmmoCount(self, 1, 1, 5, 1000)
  -- 获取武器的最大弹药量
  local maxAmmoCount = ObjectGetWeaponSetUpdateWeaponMaxAmmoCount(self, 1, 1, 1)
end

-- [[35]]  下一发使用的发射骨骼
-- 通用    ObjectGetWeaponSetUpdateWeaponCurrentWeaponLaunchBoneIndex
do
  -- 获取单位武器的当前 WeaponLaunchBone 序号
  -- 参数与上面的 ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount 一致
  -- 返回的序号从 1 开始，代表武器下一发子弹的发射位置
  -- 例子
  -- <WeaponLaunchBone
  --   WeaponSlotID="1"
  --   WeaponSlotType="PRIMARY_WEAPON"
  --   BoneName="FX_Weapon_" />
  local boneIndex = ObjectGetWeaponSetUpdateWeaponCurrentWeaponLaunchBoneIndex(self, 1, 1, 1)
  -- 假如 boneIndex 为 1，那么下一发子弹将会从 FX_Weapon_01 发射
end

-- [[36]]  瘫痪状态与状态位
-- 通用    ObjectIsDisabled  ParseDisabledBitFlags
do
  -- 检测单位是否被瘫痪
  -- 停电（UNDERPOWERED）、断电（EMP）、狙白（UNMANNED）、蜘蛛 F（HELD）均是瘫痪状态
  -- 检测单位是否处于任意一种瘫痪状态
  if ObjectIsDisabled(self) then
    -- ...
  end
  -- 检测单位是否处于某些特定的瘫痪状态
  if ObjectIsDisabled(self, "EMP UNDERPOWERED UNMANNED") then
    -- 单位处于停电或者断电或者狙白状态
  end
  -- 也可以提前把瘫痪状态的字符串转换成数字，然后传入数字。这样可以在某些情况下提高性能。
  local DisabledStatus = ParseDisabledBitFlags("EMP UNDERPOWERED UNMANNED")
  local units, count = CopyPlayerRegisteredObjectSet(self, "UNITS")
  if not units then return end
  for i = 1, count do
    if ObjectIsDisabled(units[i], DisabledStatus) then
      -- 单位处于停电或者断电或者狙白状态
    end
  end
end

-- [[37]]  对象存活检测
-- 通用    ObjectIsAlive
do
  -- 检测单位是否存活
  -- 假如单位存活，会返回 1
  -- 假如单位不存在或者已经死亡，会返回 nil
  if ObjectIsAlive(self) then
    -- ...
  end
  -- 这项查询检查对象是否仍能找到以及销毁标志，不检查能否选中、攻击或载运。
end

-- [[38]]  属性修正的查找、应用和移除
-- 通用    FindAttributeModifier  ObjectGetAttributeModifier
-- 对象、地图    ObjectLoadAttributeModifier  ObjectUnloadAttributeModifier
do
  -- 只使用已编入本模组的属性修正。毕方等为日冕案例，换成自己的模板。
  -- 第三个参数是帧数，使用 XML 持续时间时直接省略，不能用 nil 代替。
  -- AttributeModifier 相关函数，获取，添加，删除各种 buff / debuff
  -- 加载一个 AttributeModifier，单位将会「享受」到被守护者技能激光指着的 debuff
  ObjectLoadAttributeModifier(self, "AttributeMod_TargetPainted")
  -- 强制潜艇上浮
  ObjectLoadAttributeModifier(self, "AttributeMod_Submarine_Float")
  -- 各种 buff / debuff 的持续时间默认为 XML 里定义的时间，
  -- 但是也可以手动指定。
  -- 强制潜艇上浮 30 帧
  ObjectLoadAttributeModifier(self, "AttributeMod_Submarine_Float", 30)
  -- 移除一个 AttributeModifier
  ObjectUnloadAttributeModifier(self, "AttributeMod_TargetPainted")
  -- 查询某个属性，具体属性类型可以参考 Mod SDK 里的相关 XSD 文件
  -- 无加成会返回 1。假如有 20% 的加成，会返回 1.2。假如出现错误会返回 nil
  local speedModifier = ObjectGetAttributeModifier(self, "SPEED")
  -- 查询加成时，可以忽略某些特定类型的 buff / debuff，
  -- 类似于 XML 里的 IncompatibleAttributeModifier
  -- 例如查询伤害加成，但是不考虑毕方的加成
  local damageModifier = ObjectGetAttributeModifier(self, "DAMAGE_MULT", {
    -- 过滤以下这些 buff / debuff
    "AttributeModifier_CelestialSupportAircraftBuffEffect", -- 普通毕方加成
    "AttributeModifier_CelestialAAVehicleAttackMoveEffect", -- 毕方对于磁弩的加成
  })
  -- 反复查询 AttributeModifier 可能比较消耗性能。
  -- 因此可以提前获取 AttributeModifier 对象，然后反复使用。
  local targetPainted = FindAttributeModifier("AttributeMod_TargetPainted")
  local celestialSupportBuffEffect = FindAttributeModifier("AttributeModifier_CelestialSupportAircraftBuffEffect")
  local celestialAAVehicleAttackMoveEffect = FindAttributeModifier("AttributeModifier_CelestialAAVehicleAttackMoveEffect")
  if targetPainted then ObjectLoadAttributeModifier(self, targetPainted) end
  if not targetPainted or not celestialSupportBuffEffect or not celestialAAVehicleAttackMoveEffect then return end
  local damageWithoutBuff = ObjectGetAttributeModifier(self, "DAMAGE_MULT", {
    celestialSupportBuffEffect,
    celestialAAVehicleAttackMoveEffect
  })
end

-- [[39]]  增强武器事件与回调字段
do
  -- 在对象脚本中定义下列回调。函数名必须与 XML 的 EventName 完全一致。
  --
  -- 原版事件依赖目标的事件绑定。
  -- 若要处理范围、过滤或没有目标的情况，
  -- 可用增强事件取得本次武器调用的参数，
  -- 再由脚本筛选受影响的对象。
  -- 下例先展示 XML，再给出对应的全局函数。
  -- 首先需要在配置文件里规定一个特殊的前缀
  -- [文件 Additional/Data/Scripts/RA3LuaBridge.json]
  -- {
  --   "enhancedLuaNuggetEventPrefix": "LuaNugget_"
  -- }
  -- 在此之后，假如 LuaEventNugget.EventName 以该前缀开头，
  -- 则会使用新的增强版 LuaEventNugget
  -- 1. 每当这个 Nugget 的增强开火处理被调用时，
  --    插件会尝试调用一次对应的 Lua 函数，
  --    不会按范围中的对象数量重复调用。
  -- 2. 它将会调用名字与 LuaEventNugget.EventName 相符的函数
  -- 3. 可以在 Lua 脚本里自己用 SpecialObjectFilter 对单位进行过滤（见下方示例）
  -- 示例
  -- <LuaEventNugget
  --   Radius="56.7"
  --   EventName="LuaNugget_Warhead">
  --   <SpecialObjectFilter Relationship="ENEMIES NEUTRAL" Rule="ALL">
  --     <ExcludeThing>AlliedAntiVehicleInfantry</ExcludeThing>
  --   </SpecialObjectFilter>
  -- </LuaEventNugget>
  -- 对应的 Lua 函数
  function LuaNugget_Warhead(data)
    -- 函数参数 data 里包含了所有相关的信息。
    -- 由于性能因素，data 只能在函数内部使用，不能被保存到全局变量或者其他地方。
    -- 在事件结束后读取失效数据有崩溃风险。
    -- 因此建议先把 data 里的信息复制到普通的 Lua 变量里（就和下面一样），
    -- 然后再使用这些普通的 Lua 变量。
    -- data 提供的信息列表
    -- 1. 攻击者的 id，假如攻击者已经不存在，会得到 nil
    local attackerId = data.AttackerId
    if attackerId ~= nil then
      local attacker = GetObjectById(attackerId)
    end
    -- 2. 目标单位的 id，假如不存在目标单位，会得到 nil
    local targetId = data.TargetId
    -- 3. 当前抛射体的 id，只适用于 Warhead 内部的 LuaEventNugget，其他情况下是 nil
    local projectileId = data.ProjectileId
    -- 4. 目标坐标
    local x, y, z = data.X, data.Y, data.Z
    -- 5. 上级武器的哈希值，数字。
    --    对于 Warhead 内部的 LuaEventNugget，这个值是发射抛射体的武器的哈希值。
    --    实现按数值返回，不能只靠非 nil 判断武器来源。
    local sourceWeaponHash = data.SourceWeaponHash
    -- 6. 当前武器的哈希值，数字。
    local currentWeaponHash = data.CurrentWeaponHash
    -- 7. 当前武器的弹药量，可以参考 [[34]]
    local currentWeaponAmmo = data.CurrentWeaponAmmo
    -- 8. 当前武器的开火点序号，也是数字，可以参考 [[35]]
    local currentWeaponLaunchBoneIndex = data.CurrentWeaponLaunchBoneIndex
    -- 9. 当前 LuaEventNugget 受到 attr 影响的实际 Radius
    local actualRadius = data.ActualRadius
    -- 10. 当前 LuaEventNugget 的 SpecialObjectFilter，应在 XML 明确提供过滤器
    local specialObjectFilter = data.SpecialObjectFilter
    -- 11. 当前 LuaEventNugget 的范围判定类型
    local distType = data.PartitionFilterTestType
    -- 这个示例需要存活的攻击者。没有攻击者时结束本次查询。
    if not attackerId or not distType or not specialObjectFilter then return end
    local attacker = GetObjectById(attackerId)
    if not attacker then return end
    local aoeTargets, count = ObjectFindObjects(
      attacker,
      {
        X = x, Y = y, Z = z,
        Radius = actualRadius, DistType = distType
      },
      specialObjectFilter
    )
    if not aoeTargets then return end
    for i = 1, count, 1 do
      local target = aoeTargets[i]
      -- ...
    end
  end
end

-- [[40]]  指定目标、自定义索敌与延迟
-- 对象、地图    ObjectSetAssignedTarget  ObjectIsTargetAssignedTarget  ObjectSetCustomTargetChooserData
--         ObjectSetTargetChooserNextAutoAcquireDelay
do
  -- 先区分当前目标是否就是指定目标。没有目标或没有相应 AI 模块也可能返回 nil。
  local assigned = ObjectIsTargetAssignedTarget(self)
  local target = ObjectGetTarget(self)
  -- 例一，设置当前目标，担任 target 的对象应仍存在。传 nil 表示取消。
  if ObjectIsAlive(other) then ObjectSetAssignedTarget(self, other) end
  -- ObjectSetAssignedTarget(self, nil)

  -- 例二，限制并排序后续自动索敌候选。再次调用会覆盖整组设置。
  -- 当前版顺序为 PreferredTargetId、PreferTargetInsideRange、CompareFilterList、
  -- PreferredTargetIdUnlessBetter、原比较器。列表项越靠前越优先。
  local enemies = CreateObjectFilter({Rule="ANY", Relationship="ENEMIES", Include="INFANTRY VEHICLE"})
  local vehicles = CreateObjectFilter({Rule="ANY", Include="VEHICLE"})
  if enemies and vehicles and ObjectIsAlive(other) then
    ObjectSetCustomTargetChooserData(self, {
      CustomFilter = enemies,
      -- PreferredTargetId = ObjectGetId(other),   -- 强偏好，优先于下面的比较条件
      CompareFilterList = {vehicles},
      PreferredTargetIdUnlessBetter = ObjectGetId(other),
      ReverseRangeCompare = 1,     -- 有距离比较时，倾向较远目标
      PreferTargetInsideRange = 1  -- 考虑最小与最大射程
    })
  end
  -- 不会立即重选已有目标。清除自定义筛选和排序用下一行。
  -- ObjectSetCustomTargetChooserData(self, nil)

  -- 例三，只对已确认拥有 WeaponSetUpdate 的对象使用。当前实现直接访问其武器槽。
  -- 没有这个模块时存在风险，暂勿调用。未验证所有单位的实际表现。
  -- 单位为秒，修改已有索敌计时器。无有效自动目标时用 idleScanDelay，否则用 reacquireDelay。
  -- 设为 0 让下一次更新尽快重查，不保证立即开火。切换目标时计时器还可能重置。
  -- ObjectSetTargetChooserNextAutoAcquireDelay(self, 0)
end

-- [[41]]  性能计时与垃圾回收
-- 通用    GarbageCollectAll  HighResolutionClock
do
  -- 性能相关 / 垃圾回收
  -- 纳秒级别计时
  HighResolutionClock()
  -- （其他代码）
  local duration = HighResolutionClock()
  -- 每一次调用 HighResolutionClock，都会返回从上一次调用到这次调用的时间间隔，单位是纳秒
  -- 计时的时候请注意，HighResolutionClock() 的调用以及 Lua 本身都会消耗时间
  -- 因此虽然 HighResolutionClock 理论上可以精确到纳秒，但是请不要拘泥于纳秒级别的测量结果
  -- 假如有某段代码快了数百纳秒或者慢了数百纳秒，实际上可能都是误差。
  -- 请注意不要使用 HighResolutionClock 去干除了性能测试之外的任何事情，尤其不要据此驱动同步逻辑。

  -- 垃圾回收。一般来说垃圾是自动回收的，而且 lua 本身就有 collectgarbage() 函数，因此完全不需要下面这个函数。
  -- 但假如有特殊的少数情况，可以调用 GarbageCollectAll 来同时回收逻辑 Lua、地图 Lua 和动画 Lua 三个 Lua 环境的垃圾。
  -- 但是，再说一遍，一般来说完全不需要调用这个函数。哪怕真需要回收垃圾，一般也应该使用 collectgarbage()。
  GarbageCollectAll()
end

-- [[42]]  预计伤害列表
-- 通用    ObjectGetVirtualDamages
-- 对象、地图    ObjectSetVirtualDamages  ObjectAddVirtualDamage
do
  -- 预计伤害用于避免过度集火，写入预计值不直接扣除生命值。
  local list, count = ObjectGetVirtualDamages(self)
  if list and count > 0 then
    local record = list[1]
    local attackerId, projectileId = record.AttackerId, record.ProjectileId
    local damage = record.Damage
    local startFrame, durationInFrames = record.StartFrame, record.DurationInFrames
    -- 示例 A，追加一条预计伤害。选择有效的来源、当前帧和持续帧数。
    ObjectAddVirtualDamage(self, {
      AttackerId = attackerId, ProjectileId = projectileId, Damage = 100,
      StartFrame = startFrame, DurationInFrames = durationInFrames
    })
    -- 示例 B，整表替换，与 A 择一。会先清旧列表，再逐项校验，已有记录可能在失败时丢失。
    -- 元素不是表时可能只写入前几项，返回错误并不表示原列表没变。
    -- 先在 Lua 中准备好从 1 起连续的完整数组。这里示意修改首条后写回原列表。
    -- list[1].Damage = 200
    -- ObjectSetVirtualDamages(self, list)
  end
end

-- [[43]]  自定义存档与恢复
do
  -- 需 enableCustomSaveGameSupport。对象环境与隔离地图环境各自保存和读取。
  -- 每个环境只有一个同名回调，已有时合并逻辑。没有回调时会保存空数组。
  -- data 是传入的数组。用 tinsert 追加，直接写数字下标时同步维护 data.n。
  -- 重新赋值 data = {} 只会改局部变量。只保存顺序项 1 到 getn(data)，忽略命名字段。
  -- 支持 nil、EA 布尔、数字、字符串与嵌套数组。浮点数可能损失精度。不要依赖表引用共享。
  -- 避免循环、自定义过滤器、函数和对象表。可保存对象 ID，读档后重新查找或重建过滤器。
  function OnSaveGame(data)
    tinsert(data, 1)                    -- 自己的数据格式版本
    tinsert(data, 12345)                -- 积分示例
    tinsert(data, "Checkpoint A")
    local coords = {}
    tinsert(coords, 300)
    tinsert(coords, 450)
    tinsert(data, coords)
    return 1                          -- 此回调用 RA3LuaBridge 转为布尔，返回 0 或 nil 会阻止保存
  end

  -- 在读档数据就绪后单独执行。新开局或旧版存档里字段可能不存在。
  local saved = SavedGameDataTable
  if saved and saved[1] == 1 and getn(saved) >= 4 then
    local score, label, coords = saved[2], saved[3], saved[4]
    -- 将数据写入本地图的状态。只有当前环境的所有读者取完后才考虑清理。
    -- SavedGameDataTable = nil
  end
end

-- [[44]]  翻译、格式化与显示
-- 通用    TextTranslate
do
  -- 只用于界面。不同语言或玩家的返回值可能不同，不能将译文用于同步判断。
  -- 未找到翻译时可能返回原键和错误说明。给 format 的字符串须先检查占位符。
  local key = "NAME:AlliedMCV"
  local text, err = TextTranslate(key)
  if err or text == key then text = "MCV" end
  if exMessageAppendToMessageArea then exMessageAppendToMessageArea(text) end

  -- 进阶示例。为自己的 SCRIPT:MISSION_1 词条在各语言里保持相同的 %s、%s、%d 顺序。
  -- 例如 "%s was attacked by %s. HP %d"。公屏接口和玩家名替换还需要 EnhancerCorona。
  local message, why = TextTranslate("SCRIPT:MISSION_1")
  local who = ObjectPlayerScriptName(self)
  local hp = ObjectGetCurrentHealth(other)
  local playerNames = {
    Player_1="$p1Name", Player_2="$p2Name", Player_3="$p3Name", Player_4="$p4Name",
    Player_5="$p5Name", Player_6="$p6Name", Player_7="$p7Name", Player_8="$p8Name"
  }
  if exAddTextToPublicBoard and hp and who and message and not why and message ~= "SCRIPT:MISSION_1" then
    local msg = format(message, text, playerNames[who] or "???", hp)
    exAddTextToPublicBoard(msg, 10)
  end
end

-- [[45]]  下一个对象编号
-- 通用    GetNextObjectId
do
  -- 观察编号分配进度，不能据此预留编号或断言最后创建的对象仍然存在。
  local nextId = GetNextObjectId()
  if nextId then
    for offset = 1, 10 do
      local id = nextId - offset
      if id > 0 then
        local obj = GetObjectById(id)
        if obj and ObjectIsAlive(obj) then
          -- 处理一个仍然存在的对象
        end
      end
    end
  end
end

-- [[46]]  地编队伍与 AI 调试
-- 通用    GetPlayersSquadDebugData
do
  -- 地编队伍调试信息（针对日冕 AI 在自定义地图的闪退问题）
  -- 【功能说明】
  -- GetPlayersSquadDebugData 函数返回当前地图中所有玩家（Player）的 Squad（队伍实例）占用情况。
  -- 数据来源于游戏引擎内部结构
  --   • 每个 Player 的可用 Squad 数量有限。
  --   • 创建 Team 时，引擎会从该数组里找一个空闲 Squad 分配给 Team
  --   • 调试大量 Team 时关注是否还有空位。
  -- 用途
  --   ✔ 查看每个玩家当前占用了多少 Squad
  --   ✔ 分析 AI 或地图脚本创建 Team 的行为，协助日冕制作组修复自定义地图闪退问题
  --   ✔ 调试 Squad 与 Team 的关系
  --   ✔ 输出调试信息到日志文件或 UI（消息区、公屏文本、自定义文本等）
  -- 【重要注意事项】
  --   - 不要依赖此函数返回的数据控制游戏逻辑
  --     例如：不要直接在代码里根据 Squad 数量决定是否创建 Team
  --   - 数据仅用于调试和观察，不能保证实时或跨版本一致
  --
  -- 【返回值数据结构】
  -- 返回值是一个数组，每个元素表示一个玩家
  --   debugData[1], debugData[2], ... 表示内部编号 0、1 对应的玩家 ...
  -- 每个玩家有可能是 table 或者 nil，假如是 table，则包含字段
  --   PlayerId              → 玩家 ID（整数）
  --   PlayerName            → 玩家脚本名（字符串）
  --   SkirmishAIInstanceId  → AI ID 哈希值（整数）
  --   SkirmishAITypeName    → AI 类型名称（字符串）
  --   SkirmishAIUIName      → AI UI 名称（字符串）
  --   Squads                → 玩家 Squad 数组，长度固定
  -- 每个 Squad 包含字段
  --   TeamId        → 该 Squad 分配的 Team ID（整数），若 Squad 空闲则为 nil
  --   TeamName      → Team 名称（字符串），若 Squad 空闲则为 nil
  --   ObjectIdList  → Squad 内单位 ID 数组
  --     ObjectIdList[1], [2], ... → 单位 ObjectId
  --     ObjectIdList.n            → 单位数量（也可使用 getn(ObjectIdList) 获取）
  --
  -- 【示例代码】
  -- 打印每个玩家的 Squad 使用情况
  -- 返回表按内部编号加 1 存放，可能跳过空位。PlayerId 从 0 起，PlayerName 是脚本名。
  local debugData = GetPlayersSquadDebugData()
  if not debugData then return end
  -- 该示例中使用 exCreateCustomText 输出调试信息到屏幕上
  -- 首行用固定长度的横线，便于对齐后面的队伍数据。
  -- 更多信息请参考 EnhancerCorona 文档
  local text = strrep('-', 96) .. "\n"
  for i = 1, getn(debugData), 1 do
    local player = debugData[i]
    if player == nil then
      -- 玩家不存在
      text = text .. format("Player %d: [不存在]\n", i)
    else
      -- 打印玩家基本信息
      local aiText = "并非 AI"
      if player.SkirmishAIInstanceId and player.SkirmishAIInstanceId ~= 0 then
        aiText = format("AI %X %s %s",
          player.SkirmishAIInstanceId,
          player.SkirmishAITypeName or "?",
          (TextTranslate(player.SkirmishAIUIName or "") or "?")
        )
      end
      text = text .. format("Player %d: %s %s\n",
        player.PlayerId,
        player.PlayerName or "?",
        aiText
      )
    end
    if player and player.Squads then
      -- 遍历玩家的每个 Squad
      for slotIndex = 1, getn(player.Squads), 1 do
        local squad = player.Squads[slotIndex]
        -- Squad 空闲
        if squad.TeamId == nil then
          -- text = text .. format("  Squad %d: [空闲]\n", slotIndex)
        else
          -- Squad 已分配给 Team
          text = text .. format(
            "  Squad %d: Team %d (%s) — Units: %d\n",
            slotIndex,
            squad.TeamId,
            squad.TeamName,
            getn(squad.ObjectIdList)
          )
        end
        -- 遍历 Squad 内所有单位
        for i = 1, getn(squad.ObjectIdList), 1 do
          local objectId = squad.ObjectIdList[i]
          -- 可根据 objectId 进一步获取对象信息
          -- local obj = GetObjectById(objectId)
        end
      end
    end
  end
  -- 输出调试信息
  if exCreateCustomText then
    exCreateCustomText({
        Index = 1,
        Content = text,
        X = 50,
        Y = 50,
        Color = HexToUInt32("FFFFFF"),
        Size = 15,
        AlignX = "left",
        AlignY = "top",
    })
  end
end

-- [[47]]  切换运动模式
-- 对象、地图    ObjectChooseLocomotorSet
do
  -- 需要 AIUpdate 和该类型的 LocomotorSet。切换移动表本身不等于执行完整变形技能。
  -- 切换单位 LocomotorSet
  -- 【功能说明】
  -- 单位可以有多种 LocomotorSet（移动方式），具体取决于单位的 XML 源码。
  -- 例如天狗就有 NORMAL（地面/水面）和 SUPERSONIC（飞行）两种 LocomotorSet。
  -- 使用 ObjectChooseLocomotorSet 可以在这些 LocomotorSet 之间切换。
  -- 假如切换成功，返回 1。
  -- 假如切换失败（例如指定的 LocomotorSet 不存在），返回 nil + 错误信息。
  -- 【注意事项】
  -- NORMAL 与 NORMAL_UPGRADED 被游戏引擎特殊处理，
  -- 游戏有时候会把这两种类型视为同一种，因此不一定总是能从 NORMAL_UPGRADED 切换到 NORMAL。
  -- 可用的 LocomotorSet 类型可参考游戏的 XSD 定义。
  -- 建议查看单位的 XML 源码以确认实际可用的 LocomotorSet。
  ObjectChooseLocomotorSet(self, "NORMAL")
  ObjectChooseLocomotorSet(self, "SUPERSONIC")
end

-- [[48]]  模板的实例哈希与十六进制表示
-- 通用    ObjectGetInstanceId  ObjectGetInstanceIdHexString
do
  -- InstanceId 是对象模板的实例哈希。ObjectGetId 返回当前对局里的对象编号。
  -- 同种坦克可有相同 InstanceId，但 ObjectGetId 应当不同。
  local hash = ObjectGetInstanceId(self)
  local hex = ObjectGetInstanceIdHexString(self)
  if hash and hash == FastHash("JapanAntiVehicleInfantry") then
    -- 这是对应模板的对象。
  end
  -- hex 为大写十六进制，无 0x 前缀，也不补前导零。
  if hex and HexToUInt32(hex) == hash then
    -- 数字与字符串表示一致。
  end
end

-- [[49]]  贝塞尔抛射体、轨迹和调试数据
-- 通用    ObjectGetBezierProjectileBeginPoint  ObjectGetBezierProjectileEndPoint
--         ObjectGetBezierProjectileTargetId  ObjectGetBezierProjectileProgress
--         ObjectGetBezierProjectileDebugData
-- 对象、地图    ObjectSetBezierProjectileBeginPoint  ObjectSetBezierProjectileEndPoint
--         ObjectSetBezierProjectileTargetId  ObjectForceBezierProjectileMakeNewPath
--         ObjectSetBezierProjectileProgress  RegisterBezierModification
do
  -- 贝塞尔抛射体修改。下列片段互相独立，不能全部依次运行。new... 变量需由你的逻辑赋值。
  -- 提供两种方式修改贝塞尔抛射体行为
  -- - 全局修改（推荐）：对指定 GameObject 类型的所有抛射体生效
  -- - 实时修改：对单个抛射体实例进行操作

  ----------------------------------------------------
  -- 1. 全局贝塞尔抛射体修改
  ----------------------------------------------------
  -- 注册贝塞尔抛射体修改规则。范围为整数，单侧为定值，最小最大值写反时交换。相同 ID 再注册会覆盖。
  -- 该函数只需要在游戏开始时调用一次，对整局游戏生效。
  -- 因此不需要重复注册相同修改。
  -- 参数说明
  -- GameObject        : string, 抛射体本身的模板名（不是发射者，也不是场上编号）
  -- 左右漂移修改
  -- SidewaysDriftMin  : number, 抛射体在贝塞尔曲线 P1 控制点的左右漂移最小值，负数表示向左
  -- SidewaysDriftMax  : number, 抛射体在贝塞尔曲线 P1 控制点的左右漂移最大值
  -- SidewaysDrift2Min : number, 抛射体在贝塞尔曲线 P2 控制点的左右漂移最小值
  -- SidewaysDrift2Max : number, 抛射体在贝塞尔曲线 P2 控制点的左右漂移最大值
  -- 注意：抛射体必须在 XML 内定义有非零 SidewaysDrift，否则左右漂移修改将不会生效。
  -- RegisterBezierModification 只调整抛射体的左右漂移。
  RegisterBezierModification({
      GameObject = "CelestialAttackerAircraftFireProjectile",
      SidewaysDriftMin = -10,
      SidewaysDriftMax = -5,
      SidewaysDrift2Min = 20,
      SidewaysDrift2Max = 100,
  })
  -- 上例两段范围分别为 [-10, -5] 与 [20, 100]。示意模板来自日冕，RA3E 请换成实际抛射体。

  ----------------------------------------------------
  -- 2. 实时修改单个抛射体
  ----------------------------------------------------
  -- 同一类弹体共用参数时优先注册模板规则。逐次改轨迹开销更大，还可能改变弹体行为。
  -- RegisterBezierModification 由 C++ 实现，性能更高，并且可以同时对所有同类型抛射体生效
  -- 注意事项
  -- 第一个参数必须是拥有 BezierProjectileBehavior 的单位，否则函数调用会失败。
  -- 如果单位有多个 BezierProjectileBehavior，则只对第一个抛射体模块进行操作。
  -- 实时修改在以下情况可能不会立即更新抛射体路径
  -- 1. 抛射体在 XML 代码里被设定为不追踪目标
  -- 2. 抛射体的追踪目标已死亡或已不存在
  -- 因此有时候可能会需要用 ObjectForceBezierProjectileMakeNewPath 重建贝塞尔路径。

  -- 获取贝塞尔路径起点
  local beginX, beginY, beginZ = ObjectGetBezierProjectileBeginPoint(projectile)
  -- 获取贝塞尔路径终点
  local endX, endY, endZ = ObjectGetBezierProjectileEndPoint(projectile)
  -- 获取目标单位 ID（可能无效，使用前请检测 ObjectIsAlive(targetId)）
  local targetId = ObjectGetBezierProjectileTargetId(projectile)
  if not beginX or not endX then return end

  -- 设置贝塞尔路径起点
  ObjectSetBezierProjectileBeginPoint(projectile, newBeginX, newBeginY, newBeginZ)
  -- 设置贝塞尔路径终点
  ObjectSetBezierProjectileEndPoint(projectile, newEndX, newEndY, newEndZ)
  -- 设置目标单位 ID
  ObjectSetBezierProjectileTargetId(projectile, newTargetId)

  -- 获取贝塞尔进度
  -- 在初始状态下，
  -- distanceTraveled 代表抛射体在曲线上已经飞行的距离。
  -- curveSpeed 代表抛射体在曲线上的移动速度，也就是 distanceTraveled 的变化率。
  -- pathPointIndex 代表当前处于的采样点。
  -- pathPointCount 代表采样点总数，允许为 0。序号从 1 起，写入时会被限制在引擎允许的范围内。
  local distanceTraveled, curveSpeed, pathPointIndex, pathPointCount = ObjectGetBezierProjectileProgress(projectile)
  -- 假如只需要前几个参数，可以只获取它们，后面的参数会被忽略（正常 lua 语法）
  -- local distanceTraveled, curveSpeed = ObjectGetBezierProjectileProgress(projectile)

  -- 设置新的贝塞尔进度，可以设置三个参数
  -- distanceTraveled 代表抛射体在曲线上已经飞行的距离。
  -- curveSpeed 代表抛射体在曲线上的移动速度，也就是 distanceTraveled 的变化率。
  -- pathPointIndex 代表当前处于的采样点。（请注意 pathPointCount 是只读的，无法直接修改）
  -- 这三个参数都是可选的，假如为 nil 则表示不修改该参数。
  ObjectSetBezierProjectileProgress(projectile, nil, nil, nil)
  -- 在初始状态下，可以仅通过设置 distanceTraveled 来调整抛射体在路径上的位置，
  -- 而不需要调整 curveSpeed 和 pathPointIndex。
  -- 在初始状态下，游戏引擎可以根据 distanceTraveled 的值，自动调整 pathPointIndex
  ObjectSetBezierProjectileProgress(projectile, newDistanceTraveled)
  -- 但在最终状态下（curveSpeed 等于 special speed），
  -- 游戏引擎会直接无视 distanceTraveled 和 curveSpeed，每帧把 pathPointIndex 增加 1 来推进抛射体飞行，
  -- 因此在这种状态下，必须直接调整 pathPointIndex 来改变抛射体在曲线上的位置。
  ObjectSetBezierProjectileProgress(projectile, nil, nil, newPathPointIndex)

  -- 强制抛射体重新计算飞行路径
  ObjectForceBezierProjectileMakeNewPath(projectile)
  -- 注意
  -- 1. 该函数性能开销较大，请避免频繁调用。
  -- 2. 引擎通常不会期望路径在 Lua 执行期间被重建，
  --    因此重建路径后不保证抛射体行为完全稳定。

  -- ObjectForceBezierProjectileMakeNewPath 高级参数
  -- 支持两个可选参数
  -- fullRebuild
  --   false
  --     仅根据新的起点/终点对曲线进行局部调整。
  --   true
  --     完全重新构建贝塞尔轨迹，包括
  --     - 所有控制点重新计算
  --     - 随机参数重新生成
  --     - 内部路径采样点数组长度可能变化
  --     有可能导致贝塞尔模块不稳定。
  -- straightLine
  --   true  ：使用直线路径
  --   false ：使用正常贝塞尔曲线
  -- （推测 straightLine 参数可能与黑洞装甲 / 护盾 / 导弹偏转的机制有关，尚未验证）
  --
  -- 贝塞尔模块正常状态下自身在更新路径时使用参数
  --   fullRebuild = false
  --   straightLine = false
  -- WeaponTemplate 中可用于偏转导弹的 ScatterProjectileNugget 使用参数
  --   fullRebuild = true
  --   straightLine = false
  -- ScatterProjectileNugget 在重建曲线之前会
  -- 1. 把抛射体设为 UNATTACKABLE 状态，
  --    以确保抛射体未来不会再重新被 ScatterProjectileNugget 重建路径
  -- 2. 把起点设为抛射体的当前位置
  -- 3. 重设一个新的终点
  -- 4. 还会把贝塞尔曲线的采样点序号进行重置为第一个点（请参见 ObjectSetBezierProjectileProgress 函数）
  --
  -- 如果使用不同参数，
  -- 行为可能与引擎默认逻辑产生差异，
  -- 从而产生冲突、导致抛射体行为异常。
  local fullRebuild = 0
  local straightLine = 0
  ObjectForceBezierProjectileMakeNewPath(
      projectile,
      fullRebuild,
      straightLine
  )

  ----------------------------------------------------
  -- 3. 调试接口（仅用于调试）
  ----------------------------------------------------
  -- 获取贝塞尔路径调试数据
  -- 注意
  -- 该函数性能较差，仅建议用于调试。
  -- 示例
  local debugData = ObjectGetBezierProjectileDebugData(projectile)
  if not debugData then return end
  local projectileId = ObjectGetId(projectile)
  local projectileTypeId = ObjectGetInstanceId(projectile)
  local p0x, p0y, p0z = ObjectGetBezierProjectileBeginPoint(projectile)
  local p3x, p3y, p3z = ObjectGetBezierProjectileEndPoint(projectile)
  local debugText = format(
    "Bezier#%d instance id %X, special speed %.2f\n"
    .. "curve speed %.2f, curve distance traveled %.2f\n"
    .. "BezierP0 (%.2f, %.2f, %.2f), BezierP1 (%.2f, %.2f, %.2f)\n"
    .. "BezierP2 (%.2f, %.2f, %.2f), BezierP3 (%.2f, %.2f, %.2f)\n"
    .. "current path point index %d / %d\n",
    projectileId,
    projectileTypeId,
    debugData.SpecialSpeed,
    debugData.CurveSpeed,
    debugData.CurveDistanceTraveled,
    p0x, p0y, p0z,
    -- 这两组字段读取偏移向量，不应当直接当作世界坐标中的控制点。
    debugData.P1X, debugData.P1Y, debugData.P1Z,
    debugData.P2X, debugData.P2Y, debugData.P2Z,
    p3x, p3y, p3z,
    debugData.PathPointIndex,
    debugData.PathPointCount
  )
  for i = 1, debugData.PathPointCount, 1 do
    local pathPoint = debugData.PathPoints[i]
    debugText = debugText .. format(
      "  PathPoint %d: (%.2f, %.2f, %.2f)\n",
      i,
      pathPoint.X,
      pathPoint.Y,
      pathPoint.Z
    )
  end
  if exCreateCustomText then
    exCreateCustomText({
      Index = 1,
      Content = debugText,
      X = 50,
      Y = 50,
      Color = HexToUInt32("FFFFFF"),
      Size = 15,
      AlignX = "left",
      AlignY = "top",
    })
  end
end
