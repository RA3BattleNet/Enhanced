# 把 RA3E 的功能用到自己的模组里

已有模组可以只选用需要的功能，保留自己的单位、科技树和界面。下文列出的 XML 修复用原版 SDK 即可编译。使用引擎扩展和新增的 Lua 接口时，需要通过提供 RA3LuaBridge 的客户端启动游戏。部分功能还需要 EnhancerCorona 和配套的界面资源。

[XML 修复](#移植原版-xml-修复) · [引擎修复](#启用多段伤害修复) · [Lua](#让脚本找到并操作单位) · [生产与建筑](#生产与建筑) · [对局规则](#让房主选择对局规则) · [界面](#保留自己的菜单)

地图作者可以直接[在地编里使用 Lua](lua.md)，无需自行制作模组。打算用 RA3E 新建模组，可以先[原样构建](build.md#第一次构建)，保留配置和预编译界面，换上[自己的模组名称和文案](build.md#改版本要求或文字)。

下文路径采用 SDK-X 的 `Additional/Data/`，使用 [Bibber 扩展](build.md#用不同的-sdk-打包)时改用 `Misc/Data/`。两者打包后都是 `Data/`。已有同名文件时，把需要的内容合入自己的版本。

## 移植原版 XML 修复

下面几项[改动](changes.md)只涉及 XML，按需合入自己的工程即可。

- **维和轰炸机出场即装弹**　在 [Weapon_Allied.xml](../Data/GlobalData/Weapon_Allied.xml#L7) 的 `AlliedAntiGroundAircraftMissilePodWeapon` 上加 `InstantLoadClipOnActivate="true"`。若工程里还没有这件武器，可以照着[局部覆盖示例](build.md#修改原版-xml)继承[原版模板](../Data/GlobalData/EAPrototypes.xml#L9)，将这一个定义编入模组。
- **中立建筑换主时换旗**　从 [Mod.xml](../Data/Mod.xml) 引入 [Neutral.xml](../Data/Neutral/Neutral.xml) 和它引用的 [TechStructureFlagTemplates.xml](../Data/Neutral/TechStructureFlagTemplates.xml)。保留 [BaseTechStructure.xml](../Data/BaseObjects/BaseTechStructure.xml) 和 [TechStructureFlagUpgrades.xml](../Data/Includes/TechStructureFlagUpgrades.xml) 的目录结构，让这些建筑继承换旗逻辑。让盟军、苏联、盟军依次占领同一座油井，就能看到旗帜随之更换。
- **视角、开局资金与音效**　分别参考 [CameraSettings.xml](../Data/additionalmaps/CameraSettings.xml)、[MpGameRules.xml](../Data/additionalmaps/MpGameRules.xml) 和 [GameLOD.xml](../Data/additionalmaps/GameLOD.xml)，从[地图数据入口](../Data/additionalmaps/MapMetaData_Mod.xml)编入所需的设置。

## 接入日冕的引擎扩展

使用红警 3 战网 Desktop 发布普通模组时，在[发行清单](build.md#上线前的启动端联调)中声明 `Lyi.dll`，由客户端加载 RA3LuaBridge 并上报兼容版本。强烈建议在主菜单[检查兼容版本](../UI/README.md#版本检查怎样接入)，避免玩家在扩展功能未生效时进入游戏。

**RA3LuaBridge** 提供引擎修复和 Lua 接口。把 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 放在 `Additional/Data/Scripts/`。例如，只想在地编中用脚本查找和移动单位，可以从下面这份配置开始，再试试[让步兵瞬移](lua.md#只用-ra3luabridge-试跑)。

```json
{
    "defines": {
        "REQUIRED_CORONA_LAUNCHER_VERSION": "3.12.9701"
    },
    "ra3EngineFixer": {},
    "isolatedLuaStateForMapScript": true,
    "loadEnhancerCorona": false
}
```

这里沿用 RA3E 的最低兼容版本，发布时按自己的组件要求填写。保留 `ra3EngineFixer`，即使暂时留空也可以。没写的开关沿用客户端设置。

### 启用多段伤害修复

比如，一件武器的第一段伤害只打载具，第二段专打步兵。原版判定第一段对步兵无效时，有时会把第二段也一起跳过。在 `ra3EngineFixer` 里加上 `fixDamageNuggetsSkipTarget`，引擎就会逐段判断目标，武器 XML 可以原样保留。

```json
{
    "ra3EngineFixer": {
        "fixDamageNuggetsSkipTarget": true
    }
}
```

其他修复也可以这样添加。比如让升级条件正确识别额外的升级，或让同一栋在建建筑只占一个名额，分别用 `fixUpgradeRequiresAllTriggers` 和 `fixBuildLimit`。更多用法见[引擎修复开关](configuration.md#ra3enginefixer-的-27-个引擎修复开关)和[按玩法选用引擎设置](configuration.md#按玩法选用引擎设置)。

### 什么时候还需要 EnhancerCorona

要创建单位、下达指令、制作局内界面或增加房间选项，在[上面的配置](#接入日冕的引擎扩展)里把 `loadEnhancerCorona` 改为 `true`，让 RA3LuaBridge 请求加载 EnhancerCorona。在 [Additional/Data/enhancer/config.json](../Additional/Data/enhancer/config.json) 中选择要启用的功能。可以从 `{"version": 11}` 开始，按需加上[建筑名单与规则](configuration.md#enhancerconfigjson-逐项说明)。

## 让脚本找到并操作单位

[RA3LuaBridge](#接入日冕的引擎扩展) 扩展了原版 Lua 访问游戏对象的能力。脚本可以[按脚本名或编号取得单位](examples/Examples.lua#L447)，也可以[在指定区域或全图筛选对象](examples/Examples.lua#L269)。找到单位后，可以查询它的生命值、位置和[当前目标](examples/Examples.lua#L603)，还可以[指定目标或调整索敌条件](examples/Examples.lua#L902)。地图脚本、对象事件和武器事件都能使用这些接口。

开启 `isolatedLuaStateForMapScript` 后，地图作者就能在地编中调用模组提供的 Lua 接口。脚本随地图保存，修改地图时无需重新编译模组。可以把[地编教程](lua.md)和[函数手册](examples/README.md)分享给地图作者。

| 想做什么 | 在哪里写 |
| --- | --- |
| [查找油井附近的步兵](lua.md#查找附近的单位) | 在地编动作里写 `#!ra3luabridge`，空一格再写代码。示例用 EnhancerCorona 在左下角显示查询结果。 |
| 在单位创建时执行脚本 | 在 `Additional/Data/Scripts/Scripts.lua` 的创建事件里写回调。新增事件列表时一并合入 [ScriptEvents.xml 和对象绑定](lua.md#模组作者的三个脚本入口)。 |
| 让武器命中时执行脚本 | 将 `enhancedLuaNuggetEventPrefix` 设为 `"LuaNugget_"`。给武器添加 [LuaEventNugget](../Data/GlobalData/Weapon_Allied.xml#L33)，在对象脚本里定义[与事件同名的函数](../Additional/Data/Scripts/Scripts.lua#L447)。RA3E 就用它在间谍伪装成标枪兵时隐藏激光特效。 |
| 读档后继续自制任务 | 开启 `enableCustomSaveGameSupport`，用 [OnSaveGame 和 SavedGameDataTable](examples/Examples.lua#L981) 保存和读取任务阶段。地图和对象脚本各自保存进度。 |
| [在局内查看对象脚本的报错](lua.md#在游戏里看脚本错误) | [启用 EnhancerCorona](#什么时候还需要-enhancercorona) 并[加载局内控件](../UI/README.md#在自有界面中加载局内控件)。将 [_ALERT.lua](../Additional/Data/Scripts/_ALERT.lua) 放在 `Scripts.lua` 同目录，合入[开头的加载代码](../Additional/Data/Scripts/Scripts.lua#L1)，为标题提供 [`APTINGAME:LUAERRORDESC` 文本](configuration.md#为模组补充游戏文本)。客户端需提供 `InvokeAptFunction`。 |
| 创建单位、下达指令或显示消息 | 加载 [EnhancerCorona](#什么时候还需要-enhancercorona)，用 [ex 系列函数](examples/README.md#enhancercorona) 创建单位、下达指令和[显示消息](lua.md#在地图中显示第一条消息)。左下角消息区可以直接用。 |
| 给区域内的单位加速或减速 | 将所需的[属性修正器、武器或特效](configuration.md#地图脚本与备用资源)及其依赖编入模组，参考 [GlobalData.xml](../Data/GlobalData.xml)。 |

## 生产与建筑

让两座盟军兵营同时训练步兵，先[启用 EnhancerCorona](#什么时候还需要-enhancercorona)，在 `config.json` 中填入兵营名称，再接入[局内生产栏](#保留自己的菜单)。

```json
{
    "version": 11,
    "MultiSelectVirtualListObject": ["AlliedBarracks"]
}
```

选中一座兵营，按 W 多选，再点一次步兵图标，两座兵营就能同时开工。自制兵营也可以这样做，把 `AlliedBarracks` 换成自己的模板名即可。共用侧栏会列出已有的 `UNIT_BUILD` 指令。

还有几种建造方式可以在同一份配置里调整。

- **点击图标直接选址**　苏联式零建造时间、放下后再展开的建筑可用 `enableSovietStructurePlaceWhenLagFix`，减少高延迟时的重复点击。
- **限制批量生产**　`enableShiftBuildFix` 让普通生产栏中限造 2 至 10 个的单位一次只下一单。给建造厂扩充队列后，可用 `DisallowQueueStructure` 让围墙只能在空队列下单。[队列与限造的区别](configuration.md#建筑队列与限造)
- **让推土机现场施工**　开启 `enableMovableStructure`，在 `MovableStructure` 和 `TruckerAssistStructure` 中分别填入移动建筑和工地，配合施工武器和 Lua 回调，让推土机离开时停工，回来后继续。[用推土机建造机场](configuration.md#用推土机建造机场)

## 让房主选择对局规则

[启用 EnhancerCorona](#什么时候还需要-enhancercorona) 并接入[扩展页](#保留自己的菜单)后，按所选控件补上[标题和选项文字](configuration.md#为模组补充游戏文本)。[地图脚本](configuration.md#地图脚本能读到什么)可以读取玩家与 AI 的收入倍率，以及日冕 PvE 和散矿的开关状态。

- **收入倍率**　插件直接处理交矿、油井收入等资金变化，沿用原版单位即可。[哪些收入会翻倍](configuration.md#收入倍率适用于哪些资金来源)
- **禁用超级武器**　在 `DisableSuperWeapons` 填入禁止生产的建筑或核心。要让地图上已有的超武也不能发射，用 `DisableSuperWeaponsReplaceObject` 指定替代建筑，并从 [Mod.xml](../Data/Mod.xml) 编入 [DisabledSuperWeapons.xml](../Data/DisabledSuperWeapons.xml)。自制超武也可以照此派生[保留外观、移除发射能力的版本](configuration.md#禁用超级武器的实现机制)。
- **日冕 PvE 与散矿**　按[界面指南](../tools/RULE-CONTROLS.md)恢复隐藏控件，补上选项名称。可以用脚本安排自己的玩法，也可以[配置替换表](configuration.md#地图脚本能读到什么)，换上自己的单位、矿点或 AI。

## 保留自己的菜单

[界面文件表](../UI/README.md#直接复用预编译资源)列出了每组预编译文件的名称。一组包括 `.manifest`、`.bin`、`.imp`、`.relo` 和配套的 `.version`，放在 `Additional/Data/aptui/` 下。

| 想用哪部分 | 取用哪些文件 |
| --- | --- |
| 沿用 RA3E 菜单 | 取 `feg_m_main_cor`、`coronauimain`、`coronamainmenuoverlay` 和 `enhancerapt` 四组，保留 `feg_m_main.version`。沿用中文提示时带上[字体和许可](../Additional/Data/Fonts/)。按[扩展页功能](#让房主选择对局规则)配置两份 JSON、界面文本和超武模板。 |
| 在自己的主菜单检查版本 | 参考 [MainMenuOverlayLoader.as](../UI/flash/CoronaUIMain/MainMenuOverlayLoader.as)，在进入游戏前[比较兼容版本](../UI/README.md#版本检查怎样接入)。可自行设计提示。复用 RA3E 提示框时带上 `coronamainmenuoverlay` 组，沿用中文提示时保留[字体和许可](../Additional/Data/Fonts/)。 |
| 多建筑侧栏、计分板、自定义按钮和文字 | 启用 EnhancerCorona，带上 `enhancerapt` 组。在自己的 HUD 中[加载局内控件](../UI/README.md#在自有界面中加载局内控件)。 |
| 在自己的房间界面增加扩展页 | 参考 [CoronaGameSettingsNewPanel.as](../UI/flash/CoronaUIMain/CoronaGameSettingsNewPanel.as) 和 [CoronaUIMain.as](../UI/flash/CoronaUIMain/CoronaUIMain.as) 中的 `GameSetupBase`，接入所需控件、规则读写和界面文本。 |
| 显示帧率和渲染耗时 | 在 Retail 版中，带上 `performancestatistics` 组，启用 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 中的 `performanceStatisticsApt`，由客户端的 APT 插件加载。 |
