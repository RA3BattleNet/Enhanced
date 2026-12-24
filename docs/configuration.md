# RA3E 模组配置与扩展规则参考

如果你以 RA3E 为基础制作模组，可以先保留两份 JSON、预编译菜单与配套资源。已有模组想单独采用一项功能，请先看[要复制哪些文件](modding.md)。想修改具体行为时，对照 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 和 [enhancer/config.json](../Additional/Data/enhancer/config.json) 里的注释，按字段名查表即可。

| 想改什么 | 从哪里开始 |
| --- | --- |
| 武器、升级、移动与生产中的引擎问题 | [引擎修复开关](#ra3enginefixer-的-27-个引擎修复开关) · [哪些修复需要特定模板](#依赖特定模板的功能) |
| 地图脚本、武器回调、存档与兼容版本 | [RA3LuaBridge 配置](#ra3luabridgejson-逐项说明) · [脚本与备用资源](#地图脚本与备用资源) |
| 界面文字与多语言支持 | [为模组补充游戏文本](#为模组补充游戏文本) |
| 建筑多选、建造队列或移动施工 | [Enhancer 配置](#enhancerconfigjson-逐项说明) · [用推土机建造机场](#用推土机建造机场) |
| 收入倍率、禁用超武或供地图读取的规则 | [扩展页与地图规则](#扩展页与地图规则) · [恢复隐藏选项](../tools/RULE-CONTROLS.md) |
| 技能准备、AI、框选与新增战役 | [按玩法选用引擎设置](#按玩法选用引擎设置) |

[项目首页](../README.md) · [构建与接入](build.md) · [Lua 入门](lua.md) · [Lua 函数目录](examples/README.md) · [按玩法选用引擎设置](#按玩法选用引擎设置) · [推土机施工示例](#用推土机建造机场)

## 两份配置放在哪里

下表按 RA3E 仓库目录列出源文件。如果使用 Bibber 扩展或 RustModStudio，将第一列的 `Additional/` 换为 `Misc/` 即可，打包后的包内路径完全一致，详见[不同 SDK 的打包方式](build.md#用不同的-sdk-打包)。

| 模组源文件 | 包内路径 | 负责读取的组件 |
| --- | --- | --- |
| `Additional/Data/Scripts/RA3LuaBridge.json` | `Data/Scripts/RA3LuaBridge.json` | 客户端加载的 RA3LuaBridge |
| `Additional/Data/enhancer/config.json` | `Data/enhancer/config.json` | 由 RA3LuaBridge 请求加载的 EnhancerCorona |
| `Additional/Data/mod.str` | `Data/mod.str` | 原版游戏，战网扩展了 [UTF-8 与多语言支持](#为模组补充游戏文本) |

两份 JSON 均支持双斜线注释（`//`），键名严格区分大小写。`RA3LuaBridge.json` 的 `defines` 中，模组版本 `RA3E_VERSION` 和最低兼容版本 `REQUIRED_CORONA_LAUNCHER_VERSION` 都是字符串，请保留双引号。`enhancer/config.json` 的 `version` 用整数[选择功能版本](#配置版本号与配套资源的对应关系)，RA3E 使用 `11`。写在注释中的示例项不会生效。

[接入客户端](build.md#上线前的启动端联调)后，模组用 `ra3EngineFixer` 选择引擎修复，用 `loadEnhancerCorona` 请求加载 EnhancerCorona 和它的配置。前者可以留空为 `{}`。省略的开关沿用客户端设置，想关闭某项就写 `false`。客户端的 `luaPluginData` 由启动端提供。

## 为模组补充游戏文本

通过红警 3 战网启动时，游戏可以读取 UTF-8 编写的 [mod.str](../Additional/Data/mod.str)，并按游戏语言选择译文。这样可以保留玩家已有的语言包，只为模组补充新增文本。

例如，[扩展页标题](../Additional/Data/mod.str#L1)用 `RULE:Enhance` 提供默认文字，`RULE:Enhance?chinese_s` 和 `RULE:Enhance?chinese_t` 分别提供简体和繁体中文。默认文字用哪种语言、要提供哪些译文，由模组作者决定。

复用 RA3E 的界面时，按需提供以下文本即可。

| 复用的功能 | 用到的文本 |
| --- | --- |
| [扩展页](modding.md#让房主选择对局规则) | `RULE:` 开头的标题、局域网提示、选项名称和收入倍率下拉菜单中的文字 |
| [对象脚本报错栏](lua.md#在游戏里看脚本错误) | [`APTINGAME:LUAERRORDESC`](../Additional/Data/mod.str#L117) 标题 |

可以直接复制 RA3E 的 `mod.str`。已有 `mod.str` 时，合入需要的条目并检查有无重名。使用 CSF 的模组也可以在原有本地化文件里提供相同标识的文本。

只用引擎修复、Lua 接口、主菜单版本检查或多建筑生产时，无需复制 RA3E 的 `mod.str`。

## 哪些设置会影响原版对局

水上机场降落、矿车对接、导弹集火等修复，用原版 1.12 的单位就能体验。另一些设置在自制单位上更有用。比如，原版帝国建造厂的围墙队列只能放一项。等你把队列扩到能容纳多项时，「禁止围墙排队」才会起作用。

### 建筑队列与限造

`MaxQueueEntries` 决定队列能排多少项，`MaxSimultaneousOfType` 决定同类单位或建筑能同时拥有多少个。

| 想实现的效果 | 配置 |
| --- | --- |
| 其他建筑可以排队，围墙只能在空队列下单 | 将墙体模板加入 `DisallowQueueStructure`。RA3E 填的是 `JapanWallPiece`。 |
| 限造 3 辆的坦克每次只订购 1 辆 | 开启 `enableShiftBuildFix`。普通生产栏中，限造 2 至 10 个的单位按住 Shift 也只下一单。 |
| 多选兵营后一起训练限造单位 | 在 `MultiSelectVirtualListObject` 中填入兵营。共用侧栏对所有设有限造数量的单位，每座兵营一次只下一单，独立于普通生产栏的设置。 |
| 限造两座的建筑，第一座施工时还能订第二座 | 开启 `fixBuildLimit`，让建造时间为零、仍在展开的建筑只按队列订单计数，场上的地基不再多占一个名额。 |

### 依赖特定模板的功能

- **悬崖通行**　`debugFixCliff` 适用于移动器带有 `CLIFF` 的单位。
- **多项升级共同触发**　模块设有 `RequiresAllTriggers="true"` 时，开启 `fixUpgradeRequiresAllTriggers`。比如技能需要 A 和 B，单位额外获得 C 也能使用。
- **升级后保留新按钮**　`fixSameTypeUnitMultiSelectionCommandSet` 适用于用 `CommandSetUpgrade` 切换命令栏的单位。比如同时选中两座已获得「高级许可」的盟军指挥中心，仍能看到「最高许可」。只有一座升级时，显示默认命令栏。
- **同一单位有多种附着方式**　用 `supportMultipleAttachUpdates` 挂载多个 `AttachUpdate`，再用 `fixAttachNuggetGetAttachUpdate` 让武器按 `AttachModuleId` 选择相应模块。
- **移动建筑与辅助施工**　给移动生产单位和工地各填一份名单，配合施工武器就能[让推土机建造机场](#用推土机建造机场)。

## 扩展页与地图规则

房主可以在「扩展」页选择玩家和 AI 的收入倍率，或禁用超级武器。地图脚本还可以查询默认隐藏的日冕 PvE 和散矿开关。模组作者可以[恢复其中一项或两项](../tools/RULE-CONTROLS.md)，让房主直接选择。

| 选项 | 默认值与可选范围 | 在 RA3E 中的效果 |
| --- | --- | --- |
| 玩家收入倍率 | 默认 1 倍；遭遇战提供 0.5、0.75、1、1.5、2、3、4 倍 | 符合条件的资金交易会在原倍率基础上再乘以所选值。非遭遇战房间的下拉框不提供 3 倍与 4 倍。 |
| AI 收入倍率 | 默认「不指定」；另有 2、3、4、5 倍 | 「不指定」时完全沿用原版经济规则（含 AI 难度固有倍率）；指定正值后，符合条件的交易按所选倍率结算。 |
| 禁用超级武器 | 默认关闭 | 禁止生产 6 种超武建筑或核心，并将地图预置及脚本动态创建的 3 种进攻型超武替换为禁用版本。 |
| 日冕 PvE（默认隐藏） | 默认关闭 | 底层可正常记录与查询规则值，但 RA3E 未配置日冕的阵营替换表，也没有自带增兵脚本。自定义地图仍可自行读取该开关。 |
| 散矿（默认隐藏） | 默认关闭 | 底层可正常记录与查询规则值，但 RA3E 未配置散矿对象与 AI 替换表。缺少配套脚本与资源时，单独打开规则不会呈现散矿玩法。 |

### 收入倍率适用于哪些资金来源

比如，玩家收入设为 2 倍，原本每次提供 15 资金的油井就会提供 30。开局资金和卖建筑的退款仍和原来一样。自制单位可以通过 `TransactionCategory` 选择收入类别。

| 结算路径 | 对应的交易类别枚举与常见场景 |
| --- | --- |
| 套用扩展倍率 | `HARVESTER`（矿车交矿）、`CAPTURE_BONUS`（占领奖励）、`AUTO_DEPOSIT`（油井等定期入账）、`BOUNTY`（赏金）、`SPECIAL_POWER`（特殊技能收益）、`STEAL_MONEY`（窃取资金） |
| 沿用原引擎结算 | 其余所有类别，包括 `STARTING_CASH`（开局资金）、`SELL_OBJECT`（出售）、`CANCEL_BUILD`（取消建造）、`MONEY_CRATE`（资金箱）、`SCRIPTED_MONEY_ACTION`（地图脚本发钱）、`SHARED_DEPOSIT`（共享入账）、`PLAYER_GIVE_MONEY`（玩家转账）、`INFILTRATOR`（渗透）与 `CASH_HACK` |

[油井](../Data/Neutral/Neutral.xml)的 `AutoDepositUpdate` 默认使用 `AUTO_DEPOSIT`。想试试玩家和电脑分别拿到多少，可以让双方各占一座油井，玩家设为 2 倍，简单 AI 设为 3 倍。每次入账应分别增加 30 和 45，以余额变化为准。

### 禁用超级武器的实现机制

如果只禁止建造，地图上原有的超级武器仍能发射。RA3E 分两步处理。

1. **禁止生产**　在 `DisableSuperWeapons` 填写建筑模板。帝国通过核心建造，填核心的名称。
2. **替换进攻型超武**　在 `DisableSuperWeaponsReplaceObject` 填写建筑本体和对应的禁用版本。从 [Mod.xml](../Data/Mod.xml) 引入 [DisabledSuperWeapons.xml](../Data/DisabledSuperWeapons.xml)，让地图预置和脚本创建的超武也沿用这套规则。

禁用版本继承原建筑，保留出售、维修和占领等互动，移除发射技能、倒计时和就绪提示。超时空传送仪、铁幕装置与纳米虫群巢穴只禁止建造。[查看三阵营的模板名称](#enhancerconfigjson-逐项说明)

### 地图脚本能读到什么

在已加载 EnhancerCorona 的 Lua 环境中，可通过以下函数查询局内规则与玩家余额。如需恢复隐藏的复选框，建议先阅读 [createTab()](../UI/flash/CoronaUIMain/CoronaGameSettingsNewPanel.as) 和 [Enhancer 配置](../Additional/Data/enhancer/config.json)中的注释，再对照[行号与词条表](../tools/RULE-CONTROLS.md)。

| Lua 函数 | 返回值与使用要点 |
| --- | --- |
| `exModeGetCheatMultiplier()` | 返回玩家收入倍率设定值；读不到时默认返回 `1`。 |
| `exModeGetAICheatMultiplier()` | 返回 AI 收入倍率设定值；读不到或选「不指定」时返回 `-1`，此时沿用原版收入规则。 |
| `exPlayerGetCurrentMoney("Player_1")` | 按玩家脚本名读取当前余额；找不到对应玩家时同样返回 `0`。 |
| `exIsCoronaPVEEnabled()` | 返回局内日冕 PvE 开关状态，数值为 `0` 或 `1`。 |
| `exIsLooseOreEnable()` | 返回局内散矿开关状态，数值为 `0` 或 `1`（注意函数名结尾为 `Enable` 而非 `Enabled`）。 |

Lua 4 中数字 `0` 也为真，因此判断开关时写 `exIsCoronaPVEEnabled() == 1`。

要由地图指定规则，可在地编的任务目标 ID 中填写 `ForceCoronaPVE=1` 开启日冕 PvE，或填写 `ForceLooseOre 1` 开启散矿。后者用空格连接。

要让规则改变出场单位，用 `CoronaPVEReplaceObject` 替换基地和科技建筑，用 `ScatterOreNodeReplaceObject` 替换矿点、矿车和矿场，用 `ScatterOreAIReplace` 切换 AI 个性。各表填写自己模组中已编入的模板。

### 对局规则如何保存

扩展页通过 `Enhancer#Query#…` 读写房间设置。玩家倍率、AI 倍率、禁超武、日冕 PvE、散矿依次保存在以 `EXT ` 开头的规则串里，存档中对应 `ExtRule0` 至 `ExtRule4`。只想隐藏某个选项时，[调整控件](../tools/RULE-CONTROLS.md)即可，保留原来的顺序。

## RA3LuaBridge.json 逐项说明

`defines` 中的字符串和数字会成为同名 Lua 全局变量。下表中的「开」和「关」分别对应 JSON 中的 `true` 和 `false`。

| 字段 | RA3E 设定 | 生效条件与用途 |
| --- | --- | --- |
| `enhancedLuaNuggetEventPrefix` | `"LuaNugget_"` | 让指定前缀的武器事件调用同名 Lua 函数。例子见[间谍伪装](lua.md#模组作者的三个脚本入口)。 |
| `defines` → `REQUIRED_CORONA_LAUNCHER_VERSION` | `"3.12.9701"` | 声明模组所需的最低日冕 DLL 兼容版本；[调整后直接重新打包即可](build.md#改版本要求或文字)，无需重编菜单。`CORONA_LAUNCHER_VERSION` 由客户端动态上报，切勿在模组中覆写。 |
| `defines` → `RA3E_VERSION` | `"1.0"` | 供[地图脚本识别模组和版本](lua.md#识别模组和判断函数是否可用)。其他模组可以移除这个标识，或[改用自己的变量名](build.md#改版本要求或文字)。 |
| `isolatedLuaStateForMapScript` | 开 | 允许地图作者[在地编动作中使用 Lua](lua.md)。地图脚本与对象脚本各有自己的全局变量。 |
| `isolatedLuaStateWithDetailedContext` | 开 | 启用独立地图环境后，为地图 Lua 报错附带更详细的地编上下文定位。 |
| `enableCustomSaveGameSupport` | 开 | 启用 `OnSaveGame` 与 `SavedGameDataTable`，对象脚本与隔离地图脚本[分别保存与读取](examples/Examples.lua#L981)。 |
| `fixObjectPlayerScriptNameReturnNil` | 开 | 玩家存在但脚本名为空时返回空字符串；若对象或玩家本身无效，仍可能返回 `nil` 及错误信息。 |
| `fixObjectHasUpgrade` | 开 | 新版查询会按升级类型同时检查所属玩家集合与对象自身集合；传入有效升级模板时，命中返回 `1`，未命中返回 `nil`。 |
| `ra3EngineFixer` | 对象 | 显式声明下列 27 项底层引擎修复开关。 |
| `loadEnhancerCorona` | 开 | 让 RA3LuaBridge 请求加载 EnhancerCorona。按所用功能准备[配置和界面资源](modding.md#什么时候还需要-enhancercorona)。 |

### ra3EngineFixer 的 27 个引擎修复开关

将所需字段放在 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 的 `ra3EngineFixer` 内。[查看配置示例](modding.md#启用多段伤害修复)

| 字段 | RA3E 设定 | 用途 |
| --- | --- | --- |
| `fixContainDesync` | 开 | 降低容器、驻军与子对象逻辑对客户端绘制坐标的依赖，与 `fixDesync2` 共用入口。 |
| `debugFixCliff` | 开 | 修正移动器包含 `CLIFF` 表面却无法在悬崖移动的问题。原版常规单位不会因此获得爬崖能力，详见[模板条件](#依赖特定模板的功能)。 |
| `fixAttachedUnitAttackCheck` | 开 | 修正查找附着列表失败时的判断，避免曾被附着的单位无法直接攻击附着在其他单位上的目标（例如附着在其他单位身上的爆裂机器人）。 |
| `fixAttachListOnObjectDie` | 开 | 载体被毁时，避免一个附着者移除后跳过下一个。例如车辆同时挂着磁雷和赏金标记时，摧毁后仍应结算赏金。 |
| `useNewGetTableLogic` | 开 | 改进 Lua 取得对象表的方式，适用于在受伤回调中用对象表作键的脚本。 |
| `fixAircraftsBuiltByWaterAirFieldCannotPark` | 开 | 让新造且尚未开火的飞机也能点选水上机场降落。 |
| `fixUpgradeRequiresAllTriggers` | 开 | 设置 `RequiresAllTriggers=true` 时，具备全部指定升级即可，允许同时持有额外升级，详见[模板条件](#依赖特定模板的功能)。 |
| `fixAttachNuggetGetAttachUpdate` | 开 | 优先按 `AttachModuleId` 查找对应的 `AttachUpdate`，无匹配项时仍回退到首个可用模块。 |
| `supportMultipleAttachUpdates` | 开 | 允许同一对象挂载多个 `AttachUpdate` 模块，与上一项独立控制；常规单位不涉及此组合，详见[依赖特定模板的功能](#依赖特定模板的功能)。 |
| `fixLuaWorldBuilderScriptApiArguments` | 开 | 修正 Lua 调用地编动作与条件时的参数转换，包括对象、坐标和枚举。 |
| `fixDamageNuggetsSkipTarget` | 开 | 同一武器有多个 `DamageNugget` 时，每段结束后恢复原目标，避免后续伤害段漏算。可对照鬼王冲锋的不同伤害段。 |
| `fixForceFireScatterCoordinates` | 开 | 强制攻击地面时更新散布中心，避免沿用上一目标的坐标。散布半径不变。 |
| `preventThreatLevelCheats` | 开 | 零价值对象、建造时间为零且仍在展开的脚手架，以及按 `SLAUGHTERED` 方式销毁的单位，均不增加协议威胁度。 |
| `fixLuaVirtualMachineNotInstruction` | 开 | 修正游戏内置 Lua 虚拟机对 `not` 指令的求值。 |
| `optimizeFxParticleSystemManager` | 开 | 优化粒子系统管理器的链表插入逻辑。 |
| `fixShieldSphereDamageScalarDetails` | 开 | 弹体被护盾拦下时，用护盾所属单位匹配武器的 `DamageScalarDetails`，并将该单位的位置传给伤害计算。原版缺少目标时可能误用第一条无需升级的倍率。 |
| `fixCollisionManagerReinitialization` | 开 | 避免同一对象重复登记碰撞，例如在超时空裂缝生效期间读档。 |
| `fixGatherEjectUpdateXferVector` | 开 | 读档时重建吸入与抛出列表，避免真空内爆弹等技能重复记录单位。 |
| `fixSameTypeUnitMultiSelectionCommandSet` | 开 | 多选同型单位时，当前命令栏相同就保留该栏，不同则使用默认栏。含 `CLONED` 对象时跳过更新。可用[盟军指挥中心](#依赖特定模板的功能)对照单选与多选。 |
| `fixHarvesterState` | 开 | 矿车对接矿点失败后转入移动重试。跳过正在展开的交矿目标另由 EnhancerCorona 处理。 |
| `disableShrunkUnitSuicideWhenCollideStructure` | **关** | 保留原版的缩小单位撞建筑自毁判定。 |
| `fixVirtualDamage` | 开 | 判断是否停火前，清理已过期或对应弹体已失效的预计伤害。治疗时不再清空全部记录。目标处于 `UNDERGOING_REPAIR` 状态时，停火阈值为当前生命值加初始生命值的 25%，实际生命值不变。见[导弹集火](#导弹集火与预计伤害)。 |
| `fixVirtualDamageWithDamageAbsorbers` | 开 | 目标有伤害吸收者时也登记预计伤害。可对照有无点防御纳米机器人保护时的转火时机。 |
| `hidePlayerRealNameInObjectDescription` | 开 | `ObjectDescription` 改用玩家脚本名，对局界面仍可显示昵称。若脚本依赖从描述文本中解析昵称，需同步调整。 |
| `fixBuildLimit` | 开 | 统计同类对象时跳过 `UNPACKING` 且 `BuildTime=0` 的对象。限造 1 个时也会检查，详见[建筑队列与限造](#建筑队列与限造)。 |
| `fixDesync2` | 开 | 补充容器同步修复，建议与 `fixContainDesync` 一起启用。两项共用入口，只关闭其中一项时仍会进入该分支。 |
| `fixShieldSphereProjectileDesync` | 开 | 贝塞尔抛射体或导弹缺少路径点时，改用上次与当前位置（若无上次位置则两端均取当前位置）；护盾查询还会排除带 `NO_DETONATE` 的贝塞尔模块。 |

另外两个选项在配置中以注释保留。`fixReplaySetLocalPlayerDesync` 默认关闭。想在 Retail 版显示帧率和渲染耗时，请启用顶层的 `performanceStatisticsApt` 并带上[性能面板资源](modding.md#保留自己的菜单)。

### 导弹集火与预计伤害

标枪兵的普通导弹与打击者‑VX 的防空导弹均采用 `VirtualDamage="SHARE"`：当飞行中的导弹预计足以击毁目标时，其他友军单位便会提前转火（`SOLO` 仅计自身伤害，`NONE` 不参与该判断）。

- **发射者先被摧毁**：原版 1.12 在导弹命中时按发射者编号查找记录；若发射者已阵亡，命中后可能残留一笔未清理的预计伤害。由于自动索敌与手动集火都会检查这笔伤害，重新下令攻击也未必能立刻开火。开启 `fixVirtualDamage` 后，下次判定前会自动清除弹体编号非零且已失效的记录，仍在飞行的导弹则继续计入。
- **目标有点防御纳米机器人保护**：原版 1.12 遇到能代目标吸收伤害的附着物时会跳过预计伤害登记，而 `fixVirtualDamageWithDamageAbsorbers` 恢复了这项登记。这样一队标枪兵面对多辆受保护的残血载具时，就能把导弹分配给不同目标。

### 按玩法选用引擎设置

如果只想沿用 RA3E 的玩法，保留现有配置即可。制作自己的模组时，可以根据单位、AI 和战役的设计，选用适合的引擎修复与扩展功能。

下文以日冕的做法为例，介绍如何限制随机选择的 AI 对手、调整变形单位的框选规则，以及为新战役保存进度。将需要的字段合入 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 的 `ra3EngineFixer` 对象，并把示例中的单位和 AI 换成自己模组的模板。

#### 防止跳过技能准备阶段

部分技能施放前需要展开或蓄力，玩家通过特定操作可能跳过准备阶段直接出招（社区常称「速 F」）。`fixSpecialAbilityUpdateSkippingAIUnpackState` 用于修复这一问题，DLL 默认关闭，RA3E 沿用默认设置。

如果你的自制技能也能被跳过准备阶段，可将这一项设为 `true`。

#### 限制随机选择的 AI 对手

如果你为挑战关设计了高强度特殊电脑，希望尽量避免它在普通遭遇战的随机对手中被抽中，可以按如下方式配置：

```json
{
    "banAIPersonalitiesFromRandomSelection": true,
    "bannedAIPersonalitiesList": ["UltimateBossAlliedAI_01"],
    "debugBanAIPersonalities": false
}
```

启用时需提供 `bannedAIPersonalitiesList`，填入希望排除的 `AIPersonality` 模板 ID。DLL 会压低名单内 AI 的入选权重，抽中时最多重抽 40 次（若仍落入名单则会采用最后一次结果），因此请确保每个阵营与难度下至少保留一名可选对手。该机制仅影响随机抽取，手动点选对手仍由界面或玩法逻辑控制。

调试时可将 `debugBanAIPersonalities` 设为 `true` 查看抽取记录，由于调试弹窗会打断游戏，正式发布前务必关闭。另一个选项 `optimizeAITargetManagerAIStrategicStateChooser` 用于降低 AI 从大量策略中做选择时的开销。开启后可能改变 AI 的决策，建议保持关闭。

#### 让变形单位退出普通框选

例如，日冕的毕方（`CelestialSupportAircraft`）切换形态后，可将其排除在普通作战单位框选之外，同时纳入矿车框选判定：

```json
{
    "enableCustomSelectionRules": true,
    "customSelectionRules": [
        {
            "idList": ["CelestialSupportAircraft"],
            "objectStatus": "TRANSFORMATION_TOGGLE_STATE",
            "selectAsNormalUnit": false,
            "selectAsHarvester": true,
            "existingResult": "logicalAnd"
        }
    ]
}
```

- `idList` 填写单位模板 ID；省略 `objectStatus` 时对所有状态生效，填写多个状态时命中任意一项即触发。
- `selectAsNormalUnit` 与 `selectAsHarvester` 分别控制普通框选与矿车框选。`existingResult` 设为 `logicalAnd` 表示要求引擎原判定与自定义规则同时允许（还支持 `keepExisting`、`replace`、`logicalOr`、`logicalXor`、`implies`，建议优先用 `logicalAnd` 收窄范围）。
- 普通框选只取第一条命中规则，矿车分类则只要任一命中规则放行即按矿车处理，建议避免同一形态同时命中多条规则。改完后分别验证单击、框选与混编表现（该设置不影响单位实际的采矿能力）。

#### 为新战役和教程保存进度

要为新增战役或教程保存进度，请填写玩家档案需要容纳的**总槽位数**。只有超过原版容量时才需要扩容，关卡与菜单入口仍需另行制作。

| 字段 | 原版 1.12 容量 | 填写示例 |
| --- | --- | --- |
| `extendProfileStatsCampaignFactions` | 3 个阵营 | 为第四个阵营增加战役时填 `4` |
| `extendProfileStatsTutorialFlags` | 6 个教程标记 | 在原有基础上新增一个教程标记时填 `7` |

建议用新玩家档案完成新增关卡，重启游戏后确认进度已保存，再检查原有档案能否正常读取。

#### 调整原版规则与复用脚本

- **缩小单位撞建筑**　RA3E 将 `disableShrunkUnitSuicideWhenCollideStructure` 设为 `false`，保留原版 1.12 的自毁判定。如果希望缩小的单位撞上建筑后仍能存活，将该项改为 `true` 即可。
- **脚本常量**：日冕在顶层 `defines` 中定义了 `CORONA_VERSION` 与 `CORONA_ENABLE_UI`，并在 `Scripts.lua` 中借 `CORONA_ENABLE_UI == 1` 调用 `toggleUI("_cor")` 切换界面。复用 RA3E 的[菜单入口](../UI/README.md#两个版本文件各做什么)时，无需照搬这两个常量或日冕顶层的 `version`；请使用[自有模组标识](build.md#改版本要求或文字)，并按实际依赖设置最低兼容版本。

## enhancer/config.json 逐项说明

用 `version` 选择 EnhancerCorona 的配置版本。发布模组更新或提高客户端最低要求时，可以继续用原来的值。

| 字段 | RA3E 设定 | 用途 |
| --- | --- | --- |
| `version` | `11` | 默认为 `1`。设为 `11` 时脚本参与者容量扩展至 8 人、增强计分板按 9 行处理、暂停菜单支持阵营标识查询，详见[配套资源](#配置版本号与配套资源的对应关系)。 |
| `enableShiftBuildFix` | 开 | 仅对 `MaxSimultaneousOfType` 为 2 至 10 的模板清除普通生产指令的 Shift 标记。原版无相应常规模板，见[建筑队列与限造](#建筑队列与限造)。 |
| `enablePlayerScriptFix` | 关 | 玩家脚本修复，考虑到联机同步，RA3E 保持关闭。 |
| `enableMovableStructure` | 开 | 挂载建筑移动判定逻辑；由于未填写 `MovableStructure` 名单，普通建筑不会因此变为可移动。 |
| `enableSovietStructurePlaceWhenLagFix` | 开 | 需配置版本 ≥ 7。主建筑或副建筑队列容量为 1、建造时间为 0 且每帧进度为 100 时，补齐尚未完成的队列进度。以苏联电厂为例，点击图标即可选址，放置后仍需 10 秒展开。判定不限阵营。 |
| `DisableSuperWeapons` | 6 个模板 | 开启禁超武时的首帧禁建名单，详见下表。 |
| `DisallowQueueStructure` | `JapanWallPiece` | 仅在对应建筑队列为空时受理名单中的订单。原版帝国建造厂的单槽队列已有相同限制，见[建筑队列与限造](#建筑队列与限造)。 |
| `DisableSuperWeaponsReplaceObject` | 3 组映射 | 开启禁超武时，创建高级超武即替换为禁用版本，详见下表。 |
| `MultiSelectVirtualListObject` | 12 个模板 | 需先[加载局内界面](../UI/README.md#在自有界面中加载局内控件)。共用侧栏取其中一座建筑的当前命令栏，只列出 `UNIT_BUILD`，生产、暂停与取消指令分别发给各座建筑。名单非空时还会启用 W 键多选、建筑编组与集结点处理。普通拖框另查移动建筑名单。 |

**禁超武名单与替换映射**

| 阵营 | 首帧禁建名单 | 创建时替换映射 |
| --- | --- | --- |
| 盟军 | `AlliedSuperWeapon`、`AlliedSuperWeaponAdvanced` | `AlliedSuperWeaponAdvanced` → `AlliedSuperWeaponAdvanced_disable` |
| 苏联 | `SovietSuperWeapon`、`SovietSuperWeaponAdvanced` | `SovietSuperWeaponAdvanced` → `SovietSuperWeaponAdvanced_disable` |
| 帝国 | `JapanSuperWeaponEgg`、`JapanSuperWeaponAdvancedEgg` | `JapanSuperWeaponAdvanced` → `JapanSuperWeaponAdvanced_disable` |

**增强多选侧栏名单**

| 阵营 | 包含的生产建筑模板 |
| --- | --- |
| 盟军 | `AlliedAirfield`、`AlliedBarracks`、`AlliedNavalYard`、`AlliedWarFactory` |
| 苏联 | `SovietAirfield`、`SovietBarracks`、`SovietNavalYard`、`SovietWarFactory` |
| 帝国 | `JapanBarracks`、`JapanNavalYard`、`JapanWarFactory`、`JapanConstructionYard` |

### 配置版本号与配套资源的对应关系

RA3E 使用版本 11，支持第 7、8 名玩家的脚本事件和禁建名单。随包计分板可显示 7 行，表头占一行时能同时列出 6 名玩家。

移植旧项目时，版本 6 更新了收入倍率接口，版本 7 调整了建筑排队与放置，版本 8 改进了多目标技能的近距离判定，版本 9 起玩家收入倍率与原倍率相乘，版本 10 改进了 Lua 中的无符号整数转换。

### 还可以添加哪些设置

| 字段 | 用途 |
| --- | --- |
| `MovableStructure`、`TruckerAssistStructure` | 指定可移动建筑和需要施工单位协助的工地，见[推土机示例](#用推土机建造机场)。 |
| `InstantiationReplaceObject` | 在创建时直接替换模板，优先于按对局规则触发的替换。 |
| `ScatterOreNodeReplaceObject`、`ScatterOreAIReplace`、`CoronaPVEReplaceObject` | [按房主的选择替换单位、矿点或 AI](#地图脚本能读到什么)。 |
| `FixTurretObjects` | 指定需要调整炮塔回转行为的模板。 |
| `MultipleTargetSpecialPowerVirtualSignalObjects`、`MultipleTargetSpecialPowerInvertPositionsLength` | 为多目标技能配置指示物与坐标反转长度。 |
| `AptFactionsNameMap`、`enableAptEnhancerGetFaction` | 配置阵营名称映射，启用额外的界面阵营查询。 |
| `customRuleId` | 自定义[对局规则](#对局规则如何保存)的前缀，默认是 `EXT `。 |

旧配置中的 `enableAssembleStructureExt`、`enableMoneyCheatExt`、`enablePlayerTechExt` 和 `enableUnitBuildLimitFix` 已不控制相应功能。

### 用推土机建造机场

想做出《命令与征服：将军》里的施工方式，可以拿苏联机场试一试。推土机抵达工地后开始建造，离开时停工，返回后继续。

**1. 准备单位与工地**：在 [enhancer/config.json](../Additional/Data/enhancer/config.json) 中保留 `enableMovableStructure`，再补上以下两份名单（`MyDozer` 为自制移动生产单位模板示例）：

```json
{
    "enableMovableStructure": true,
    "MovableStructure": ["MyDozer"],
    "TruckerAssistStructure": ["SovietAirfield"]
}
```

`enableMovableStructure` 使名单内的建筑能够响应右键移动；推土机本身还需具备移动能力、苏联式建筑生产队列，以及可对己方工地持续发射的无伤害施工武器。当生产者与工地分别位于两份名单中时，放置建筑后 DLL 会驱使推土机用施工武器指向工地，施工中断则进度暂停。

**2. 用施工武器维持进度**：让施工武器每隔 3 个逻辑帧触发一次 [Lua 回调](lua.md#模组作者的三个脚本入口)。回调中先确认推土机与工地均有效、同属己方、处于施工距离内且工地仍归有效生产队列管理，再传入两者的对象或编号：

```lua
local accepted, err = exTruckerContinueBuild(builder, site)
if accepted ~= 1 then
    return
end
-- 本次续建已受理，可以在这里播放施工特效。
```

对处于 `UNPACKING` 状态且资金充足的工地，[exTruckerContinueBuild](examples/EnhancerCorona.lua#L604) 每次可续建 5 帧。请在填好两份名单后，始终传入有效的推土机和工地。返回 `1` 表示续建成功。

## 地图脚本与备用资源

除了[查找附近的单位](lua.md#查找附近的单位)，脚本还可以响应[武器命中事件](lua.md#模组作者的三个脚本入口)，或通过 [OnSaveGame](examples/Examples.lua#L981) 保存任务进度。地图和对象脚本分别保存自己的数据，房主选择的[对局规则](#对局规则如何保存)由 EnhancerCorona 保存。

以下资源已随 RA3E 编译入包，可供自定义地图或模组按名称直接引用（常规对局中不会自动触发）：

| 资源 | 用途与调用条件 |
| --- | --- |
| [117 个属性修正器](../Data/GlobalData/AttributeModifier_MapLua.xml) | 覆盖区域增减益、移速调整、时空裂缝与箱子效果等，由地图按需绑定目标与时机。 |
| [通用武器与事件](../Data/GlobalData/BaseWeapon.xml) | 包含五种 `DummyWeaponWarhead` 辅助弹头、自毁武器 `GeneralSuicideWeapon` 及触发 `OnGenericEvent` 的 `LUAEventTrigger`。 |
| [`DebugForzenShortCircuit`](../Data/GlobalData/Weapon_PlayerPower.xml) | 对半径 5 内己方建筑或基地车施加数值为 `-1` 的次级伤害。 |
| [`Vet` 质子命中特效](../Data/GlobalData/FXList.xml) | 可在武器或死亡效果中指定，常规死亡效果沿用普通版。 |
