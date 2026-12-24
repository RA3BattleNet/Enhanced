# 在地图编辑器中使用 Lua

打开一张已有的红警 3 地图，就可以在原来的地编脚本中加入 Lua 动作。本文以 RA3E 为例，使用日冕、装甲冲击或其他支持地图 Lua 的模组时，也可以照着练习。

先让脚本在屏幕上显示一条消息，再试着找出离油井最近的步兵。即使他后来走远了，脚本也能凭编号找到他。

[查找附近的单位](#查找附近的单位) · [只用 RA3LuaBridge 试跑](#只用-ra3luabridge-试跑) · [练习代码](examples/FirstMap.lua) · [常用函数速查](lua-api.md) · [完整目录](examples/README.md) · [查看脚本错误](#在游戏里看脚本错误)

## 在地图中显示第一条消息

1. 在地图编辑器里打开测试地图，新建一条只触发一次的脚本，设为开局几秒后执行。
2. 添加动作 **Scripting / Debug / Display message and pause**，把下面整行粘贴到消息框里。开头的 `#!ra3luabridge` 和后面的空格也要保留。
3. 保存地图，按平时的方式启动支持这些接口的模组，载入这张地图。

```text
#!ra3luabridge if exMessageAppendToMessageArea then exMessageAppendToMessageArea("Lua OK") end
```

屏幕左下角会出现 `Lua OK`。RA3LuaBridge 负责执行脚本，EnhancerCorona 负责显示消息。如果游戏暂停并弹出整行代码，检查动作名称、开头的前缀和模组是否已启用地图 Lua。只使用 RA3LuaBridge 时，可以[直接试试移动单位](#只用-ra3luabridge-试跑)。

## 查找附近的单位

原版可以在单位创建、开火或切换状态时执行脚本，也可以向附近单位广播事件。如果想从一群单位里选出距离最近的那一个，RA3LuaBridge 可以先把候选单位交给脚本，再由你决定选谁。

在离线测试地图上，将一座油井命名为 `ProbeA`，在它附近放两名步兵，步兵无需命名。按[第一条消息](#在地图中显示第一条消息)的方式依次添加四个动作，每段各占一个动作。第一条取得油井位置，第二条找到周围 300 范围内的步兵，第三条比较距离，第四条在左下角显示最近一名步兵的编号。

```text
#!ra3luabridge Oil_Probe=GetObjectByScriptName("ProbeA") Oil_Area=nil if Oil_Probe then local x,y,z=ObjectGetPosition(Oil_Probe) if x then Oil_Area={X=x,Y=y,Z=z,Radius=300,DistType="CENTER_2D"} end end
```

```text
#!ra3luabridge Oil_List=nil local f=CreateObjectFilter({Rule="ANY",Include="INFANTRY"}) if Oil_Area and f then Oil_List,Oil_Count=ObjectFindObjects(Oil_Probe,Oil_Area,f) end
```

```text
#!ra3luabridge Oil_Id=nil local d for i=1,(Oil_List and Oil_Count or 0) do local u=Oil_List[i] local r=ObjectsDistance2D(Oil_Probe,u) if r and ObjectIsAlive(u) and (d==nil or r<d) then d=r Oil_Id=ObjectGetId(u) end end
```

```text
#!ra3luabridge if exMessageAppendToMessageArea then exMessageAppendToMessageArea(Oil_Id and "Nearest ID "..Oil_Id or "No infantry found") end
```

搜索结果按对象编号排列，第一项未必离油井最近。这里逐个比较平面距离，并把选中单位的编号留在地图全局变量 `Oil_Id` 中。让这名步兵走远，几秒后**只执行下面这条新动作**，观察原来那名步兵与油井的距离。它即使已经离开搜索范围，仍可以用编号找到。

```text
#!ra3luabridge local u=Oil_Id and GetObjectById(Oil_Id) local say=exMessageAppendToMessageArea if say then say(u and ObjectIsAlive(u) and Oil_Probe and tostring(ObjectsDistance2D(Oil_Probe,u)) or "Unit gone") end
```

需要逐行阅读或改写时，可查看 [FirstMap.lua](examples/FirstMap.lua) 末尾的完整函数。把 `Include="INFANTRY"` 改为 `Include="VEHICLE"` 就能改查载具。若要找敌军，请用己方对象作参照并加上 `Relationship="ENEMIES"`，中立油井的敌我关系与玩家不同。

### 从附近单位到全图

- **知道要找谁**　用 [GetObjectByScriptName](examples/Examples.lua#L455) 查地图预先命名的单位。临时生产的单位可以先记下 `ObjectGetId`，需要时再用 `GetObjectById` 查找。
- **想找一类目标**　调用 [ObjectFindObjects](examples/Examples.lua#L269) 时将第二个参数改为 `nil`，例如 `ObjectFindObjects(a, nil, filter)`，即可对全图对象使用同一套条件。频繁搜索请尽量限定范围。
- **要统计一方兵力**　用 `CopyPlayerRegisteredObjectSet(a, "UNITS")` 取出对象 `a` 所属玩家的单位列表和数量。查全场矿车可用 `CopyGlobalRegisteredObjectSet("GLOBAL_HARVESTERS")`。更多集合见[示例](examples/Examples.lua#L667)。

## 按脚本名查找单位并测距

给油井旁的一名步兵起名 `ProbeB`，油井仍叫 `ProbeA`。这次只测这两个对象的距离。先用一条动作找到油井。

```text
#!ra3luabridge if GetObjectByScriptName and exMessageAppendToMessageArea then local a, err = GetObjectByScriptName("ProbeA") exMessageAppendToMessageArea(a and "Found ProbeA" or err) end
```

看到 `Found ProbeA` 后，再添加一条动作。

```text
#!ra3luabridge local find = GetObjectByScriptName local say = exMessageAppendToMessageArea if find and say and ObjectsDistance2D then local a,b = find("ProbeA"),find("ProbeB") if a and b then say(tostring(ObjectsDistance2D(a,b))) end end
```

屏幕左下角会显示步兵到油井的平面距离。[FirstMap.lua](examples/FirstMap.lua) 把这些操作写成了可复用的函数。地编会分开执行每条动作，局部函数和调用它的代码要放在同一条里。

想查对象编号、所属玩家和当前位置，可以随时翻看[常用函数速查](lua-api.md)。

## 查看单位的生命值

用下面这条动作查看油井的当前生命值和初始生命值。

```text
#!ra3luabridge local a = GetObjectByScriptName("ProbeA") if a and exMessageAppendToMessageArea then local id = ObjectGetId(a) exMessageAppendToMessageArea("A HP " .. ObjectGetCurrentHealth(id) .. " / initial " .. ObjectGetInitialHealth(id)) end
```

油井满血时会看到 `A HP 1500 / initial 1500`。让油井受到一些伤害，再运行同一条动作，看看前后两个数字哪个会变化。

## 只用 RA3LuaBridge 试跑

已有模组可以单独[开启地图 Lua](modding.md#让脚本找到并操作单位)。在另一张测试地图中央放一名静止步兵，命名为 `ProbeA`，四周留出平坦空地。按[第一条消息](#在地图中显示第一条消息)的方式添加一次性动作，开局数秒后执行。

```text
#!ra3luabridge local u=GetObjectByScriptName("ProbeA") if u then local x,y=ObjectGetPosition(u) if x then ObjectSetPosition(u,x+100,y) end end
```

步兵应沿地图 X 轴瞬移 100 个单位。这条练习直接设置坐标，无需 EnhancerCorona 或额外的界面文件。前面练习中的查找对象、比较距离和追踪编号也只需 RA3LuaBridge，左下角的输出则用到了 EnhancerCorona。

## 识别模组和判断函数是否可用

RA3E 在 [RA3LuaBridge 配置](../Additional/Data/Scripts/RA3LuaBridge.json)的 `defines` 中声明了模组版本，地图脚本可直接读取全局变量 `RA3E_VERSION`。下面这条动作会在左下角显示模组版本，例如 `RA3E 1.0`。

```text
#!ra3luabridge if RA3E_VERSION and exMessageAppendToMessageArea then exMessageAppendToMessageArea("RA3E " .. RA3E_VERSION) end
```

`RA3E_VERSION` 用来识别 RA3E 及其版本。其他模组可以提供相同的 Lua 函数，却没有这个变量。如果只想知道能否显示消息，像[第一条动作](#在地图中显示第一条消息)那样写 `if exMessageAppendToMessageArea then` 即可。

## 接下来可以试什么

- **范围筛选与武器回调**：在 [Examples.lua](examples/Examples.lua) 中搜索 `[[8]]` 与 `[[39]]`。
- **局内规则、自定义按钮与事件响应**：在 [EnhancerCorona.lua](examples/EnhancerCorona.lua) 中搜索 `§01`、`§15`、`§20`。
- **补齐 Lua 4 基础**：初次接触 RA3 地图脚本时，可以搭配地编百科的[基础语法](https://www.yuque.com/muzeqaq/ra3mapwiki/sddcnchpvag2slf1)与[地图示例](https://www.yuque.com/muzeqaq/ra3mapwiki/lx066ch0tq9h13ve)一起看，更多主题见[地编百科延伸阅读](examples/README.md#地编百科延伸阅读)。

## 模组作者的三个脚本入口

**对象事件**　例如帝国兵营继承了原版的 `GenericJapanBuildingFunctions`。建成时，原版 `ScriptEvents.xml` 会通过 `OnCreated` 调用 [Scripts.lua](../Additional/Data/Scripts/Scripts.lua) 中的 `OnGenericJapanBuildingCreated(self)`。你可以从 `self` 得到这座兵营的位置，查找周围的单位。若要新建一组事件，在对象上指定 `LUAEventList`，并把新增内容合入完整的 `Additional/Data/Scripts/ScriptEvents.xml`。

**独立脚本文件**　地图和对象脚本各有自己的全局变量。想把对象脚本中的自制逻辑单独存放，可以在 `Additional/Data/Scripts/` 新建 `MyModProbe.lua`，从 `Scripts.lua` 加载其中的全局函数。

```lua
if RunRA3Lua then
    RunRA3Lua("Data\\Scripts\\MyModProbe.lua")
end
```

**武器事件**　[间谍的伪装武器](../Data/GlobalData/Weapon_Allied.xml#L33) 使用了 `LuaNugget_AlliedInfiltrationInfantryDisguiser`。RA3LuaBridge 会根据 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 中的 `LuaNugget_` 前缀，调用[与事件同名的函数](../Additional/Data/Scripts/Scripts.lua#L447)。在回调里可以通过 `data.AttackerId` 和 `data.TargetId` 取得使用者和目标的编号。

## 在游戏里看脚本错误

**模组脚本**　在 RA3E 中，单位或武器脚本出错时，左上角的专用报错栏会显示帧号、错误信息和调用栈。顺着函数名、文件名和行号，可以找到出错的代码和调用它的地方。点击标题可隐藏本局提示。

**地图脚本**　地图有自己的 Lua 环境。调试时可以[给测试地图加一个报错栏](examples/map-errors.md)，用地图自己的定时脚本显示和清除调用栈。这样既能看到是哪条地编脚本触发了错误，又能给聊天和任务消息留出位置。

## 把脚本用在联机地图里

联机时，各台电脑都要选出同一个目标。筛选单位时可以用它们到油井的距离。每位玩家的镜头位置、界面语言和本机时间可能不同，这些信息只用来调整显示。

游戏使用 Lua 4.0.1。可以用同版的 `luac -p docs/examples/FirstMap.lua` 检查语法。
