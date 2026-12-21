# 在 RA3E 中试写 Lua

本指南带你用一张离线测试地图快速上手：先在左下角弹出第一条提示消息，再动态读取两名单位的坐标、生命值与平面距离。全部示例均采用 **Lua 4.0.1** 语法，只有在地图脚本主动调用时才会运行；[FirstMap.lua](examples/FirstMap.lua) 收录了本页的练习代码，默认不会随对局加载。

[函数目录](examples/README.md) · [LuaBridge 示例](examples/Examples.lua) · [Enhancer 手册](examples/EnhancerCorona.lua) · [常用扩展速查](lua-api.md) · [配置参考](configuration.md)

## 在地图中显示第一条消息

1. **用支持 RA3E 的客户端启动模组**：当前配置需要 RA3LuaBridge 提供桥接环境，而下文用到的左下角消息框来自 EnhancerCorona。仅用原版加载器打开 `.skudef`，或只把 JSON 打进 BIG，都不会自动启用这些接口。
2. **准备测试脚本**：在地图编辑器中复制一张小型地图，新建一条「仅触发一次」的脚本，将条件设为开局数秒后（留出时间等待游戏界面初始化完成）。
3. **粘贴测试指令**：添加动作 **Scripting / Debug / Display message and pause**，将下面整行原样粘贴进消息参数，务必保留开头的 `#!ra3luabridge` 以及紧随其后的空格：

```text
#!ra3luabridge if exMessageAppendToMessageArea then exMessageAppendToMessageArea("RA3E Lua OK") end
```

进局触发后，屏幕左下角应显示一次 `RA3E Lua OK`。桥接生效时，该动作会把前缀之后的内容交给独立的地图 Lua 环境执行（普通的调试字符串输出动作不会走这个入口）。如果画面直接弹出了代码原文或游戏被暂停，请优先检查动作类型、前缀拼写与桥接是否加载；如果既没报错也没出消息，则检查脚本条件是否触发，以及 EnhancerCorona 是否正常加载。

## 在地图里识别 RA3E

RA3E 在 [LuaBridge 配置](../Additional/Data/Scripts/RA3LuaBridge.json)的 `defines` 中声明了模组版本，地图脚本可直接读取全局变量 `RA3E_VERSION`。将上一条动作的消息参数替换为下面这行，当前版本会输出 `RA3E 1.0`：

```text
#!ra3luabridge if RA3E_VERSION and exMessageAppendToMessageArea then exMessageAppendToMessageArea("RA3E " .. RA3E_VERSION) end
```

如果地图需要同时兼容多个模组，可以用 `if RA3E_VERSION then` 检测是否运行在 RA3E 环境下；若只需精准匹配 1.0 版，则写 `if RA3E_VERSION == "1.0" then`。注意该版本号为字符串，且调用任何扩展函数前仍应单独判空检查函数是否存在。

## 按脚本名查找单位并测距

在地图上找两名开局即存在的普通地面单位，把它们的地编脚本名分别设为 `ProbeA` 和 `ProbeB`，然后将上一步的消息参数替换为下面这行：

```text
#!ra3luabridge if GetObjectByScriptName and exMessageAppendToMessageArea then local a, err = GetObjectByScriptName("ProbeA") exMessageAppendToMessageArea(a and "Found ProbeA" or err) end
```

正常运行会输出 `Found ProbeA`；若故意改成不存在的名字，则会打印对应的查找错误。确认两个单位都能顺利查到后，就可以试试平面距离查询：

```text
#!ra3luabridge local find = GetObjectByScriptName local say = exMessageAppendToMessageArea if find and say and ObjectsDistance2D then local a,b = find("ProbeA"),find("ProbeB") if a and b then say(tostring(ObjectsDistance2D(a,b))) end end
```

两个单位都解析成功时，消息区会打印它们之间的 XY 平面直线距离。**提醒**：地图编辑器的文本输入框存在长度限制，保存地图后最好重新打开该动作，确认末尾代码没有被截断。

[FirstMap.lua](examples/FirstMap.lua) 将上述逻辑拆成了三个局部函数，并在文件末尾附带了一段注释掉的调用示例。实际复用时，请把需要的函数与调用代码放进**同一个 Lua 代码块**——每条地编动作都独立执行，局部变量无法跨动作共享。

| 常用接口 | 成功返回值 | 常见注意点 |
| --- | --- | --- |
| `GetObjectByScriptName(name)` | 对象表 | 单位尚未创建、名称拼错或已销毁时，返回 `nil, err`。 |
| `ObjectGetId(object)`、`GetObjectById(id)` | 局内数字编号 / 对应对象表 | 编号仅在当前对局有效；跨帧重新取用时应确认单位依然存活。 |
| `ObjectGetPosition(object)` | `x, y, z` 三个坐标分量 | 失败时返回 `nil, nil, nil, err`，错误信息在第 4 个返回值。 |
| `ObjectGetCurrentHealth(object)`、`ObjectGetInitialHealth(object)` | 当前生命值 / 初始生命值 | 无生命模块的物体会返回 `nil, err`；注意初始值未必等于升级后的生命上限。 |
| `ObjectsDistance2D(a, b)` | XY 平面直线距离 | 不计高度差、单位碰撞半径、地形阻挡与寻路成本。 |
| `ObjectPlayerScriptName(object)` | 所属玩家的脚本名 | 玩家存在但未命名时可能返回空串；对象或玩家无效时仍可能返回 `nil, err`。 |

上表中的对象查询接口均由 RA3LuaBridge 提供，消息输出 `exMessageAppendToMessageArea(text)` 则由 EnhancerCorona 提供。部分调试插件还提供 `PrintLine`，使用前请确认目标环境已加载对应组件。

## 读取生命值并对照实测结果

继续沿用同一张地图和 `ProbeA`（确保它拥有生命模块），用下面这行即可查询当前生命值与初始生命值：

```text
#!ra3luabridge local a = GetObjectByScriptName("ProbeA") if a and exMessageAppendToMessageArea then local id = ObjectGetId(a) exMessageAppendToMessageArea("A HP " .. ObjectGetCurrentHealth(id) .. " / initial " .. ObjectGetInitialHealth(id)) end
```

**参考实测**：以「无限岛」测试副本在 Retail 1.12 离线运行为例——将两座中立油井分别命名为 `ProbeA` 与 `ProbeB`，第 65 帧执行首条消息动作，第 110 帧执行测距与血量查询。画面先显示测试消息，随后输出约 `1855.4` 的平面距离以及 `A HP 1500 / initial 1500`（换用其他地图或单位时数值会随之变化）。

建议将较长的逻辑拆分成多条动作，每次保存后顺手复查末尾是否完整。`FirstMap.lua` 已通过 Lua 4.0.1 语法校验，可放心拆段复用。

## 进阶查阅路线

- **范围筛选与武器回调**：在 [Examples.lua](examples/Examples.lua) 中搜索 `[[8]]` 与 `[[39]]`。
- **局内规则、自定义按钮与事件响应**：在 [EnhancerCorona.lua](examples/EnhancerCorona.lua) 中搜索 `§01`、`§15`、`§20`。
- **补齐 Lua 4 基础**：初次接触 RA3 地图脚本时，可以搭配地编百科的[基础语法](https://www.yuque.com/muzeqaq/ra3mapwiki/sddcnchpvag2slf1)与[地图示例](https://www.yuque.com/muzeqaq/ra3mapwiki/lx066ch0tq9h13ve)一起看，更多主题见[地编百科延伸阅读](examples/README.md#地编百科延伸阅读)。

## 模组作者的三个脚本入口

地图脚本与对象脚本各自运行在独立的全局环境中：在隔离地图环境下，`LANYI_LUA_PLUGIN_ISOLATED` 的值为 `1`；下文提到的 `RunRA3Lua` 仅在对象脚本环境中注册，隔离地图环境不可调用。

- **沿用现有对象事件**：例如[帝国兵营的改动](../Data/Japan/Changes.xml)直接继承了 SDK `SageXml/Japan/Structures/JapanBarracks.xml` 的 `LUAEventList`（指向 `GenericJapanBuildingFunctions`），原版 1.12 的 `LUA/ScriptEvents.xml` 会把 `OnCreated` 分派到 [Scripts.lua](../Additional/Data/Scripts/Scripts.lua) 的 `OnGenericJapanBuildingCreated(self)`。RA3E 直接复用原版事件表；若要新增自定义事件列表，需将完整事件表放入 `Additional/Data/Scripts/ScriptEvents.xml`，并保留所有仍在使用的原版事件。
- **挂载自有逻辑脚本**：将脚本文件打进模组的 `Additional/Data/Scripts/`，再在 `Scripts.lua` 的扩展区按包内路径加载。注意 `RunRA3Lua` 既不返回模块表也不返回成功标志，调用方也无法直接访问被加载文件中的局部变量：

```lua
if RunRA3Lua then
    RunRA3Lua("Data\\Scripts\\MyModProbe.lua")
end
```

- **接入武器事件回调**：[盟军武器](../Data/GlobalData/Weapon_Allied.xml)中的间谍伪装武器使用了 `LuaNugget_AlliedInfiltrationInfantryDisguiser`。桥接会按 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 中配置的 `LuaNugget_` 前缀识别事件，并以完整的 `EventName` 调用对象脚本中的同名函数。回调参数 `data` 仅在当前调用期间有效，且 `data.AttackerId` 与 `data.TargetId` 均可能为 `nil`。

目前 RA3E 在原版 `Scripts.lua` 主体前按条件加载了 [_ALERT.lua](../Additional/Data/Scripts/_ALERT.lua)，并在文件末尾保留了间谍回调。新增自有全局函数时请使用独特前缀，避免与 EA 原版或其他模组撞名；同时切忌把测试用的遍历查找或屏幕消息直接塞进每帧事件。

## 版本兼容、语法与联机同步要点

RA3E 在 [LuaBridge 配置](../Additional/Data/Scripts/RA3LuaBridge.json)中默认开启了 `isolatedLuaStateForMapScript` 与 `loadEnhancerCorona`，并通过 `REQUIRED_CORONA_LAUNCHER_VERSION` 要求客户端上报的日冕 DLL 兼容版本至少达到 `3.12.9701`（配套 DLL 由客户端提供，详见[主菜单版本检查](../UI/README.md#版本检查怎样接入)）。

- **严格遵循 Lua 4.0.1**：可用 Lua 4.0.1 的 `luac -p docs/examples/FirstMap.lua` 做离线语法检查。切记 Lua 4 中只有 `nil` 为假，数字 `0` 同样为真；此外，旧脚本常见 `%变量名` 捕获外层局部变量的语法，直接拿 Lua 5.x 工具检查会报不兼容。
- **源码对照位置**：上文涉及的 LuaBridge 接口注册见 RA3LuaInterop 的 `RA3LuaBridge/RA3LuaBridge.cpp`，具体实现分散在 `GameObject.cpp`、`IsolatedLuaState.cpp`、`LuaScriptEngine.cpp` 与 `LuaEventNugget.cpp`；EnhancerCorona 的消息函数注册在 `Lua/LuaExtRegistry.cpp`，由 `Lua/LuaFuncExt.h` 统一加上 `ex` 前缀。不同发布版的 DLL 可能与源码快照略有出入，请以目标客户端实测为准。
- **守住联机同步底线**：只读查询与界面消息仅用于展示或离线调试，切勿依据本机时间、当前镜头视角、本地调试插件是否存在或消息显示结果去改变单位状态、资源或胜负逻辑。面向联机发布前，务必确保各端使用完全一致的地图、脚本与配置，并单独验证联机同步与录像回放。

> 本文档对照的参考修订为 RA3LuaInterop `6559876`、EnhancerCorona `c9d6395`、Desktop `549a708`。
