# RA3E 模组配置与扩展规则参考

直接沿用 RA3E 设定时，保留两份 JSON 配置、预编译菜单与配套资源即可。如需自定义开关或接入自有玩法，建议先通读 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 和 [enhancer/config.json](../Additional/Data/enhancer/config.json) 中的注释，对照[适用范围](#哪些设置会影响原版对局)，再按字段名查阅 [RA3LuaBridge](#ra3luabridgejson-逐项说明) 与 [EnhancerCorona](#enhancerconfigjson-逐项说明) 的配置。想了解实际玩法，可以先看[与原版 1.12 的主要区别](changes.md)。

[项目首页](../README.md) · [构建与接入](build.md) · [Lua 入门](lua.md) · [Lua 函数目录](examples/README.md) · [按玩法选用引擎设置](#按玩法选用引擎设置) · [推土机施工示例](#用推土机建造机场)

## 先理清启动链路

下表按 RA3E 仓库目录列出源文件。如果使用 Bibber 扩展或 RustModStudio，将第一列的 `Additional/` 换为 `Misc/` 即可，打包后的包内路径完全一致，详见[不同 SDK 的打包方式](build.md#用不同的-sdk-打包)。

| 模组源文件 | 包内路径 | 负责读取的组件 |
| --- | --- | --- |
| `Additional/Data/Scripts/RA3LuaBridge.json` | `Data/Scripts/RA3LuaBridge.json` | 客户端加载的 RA3LuaBridge |
| `Additional/Data/enhancer/config.json` | `Data/enhancer/config.json` | 由 RA3LuaBridge 请求加载的 EnhancerCorona |
| `Additional/Data/mod.str` | `Data/mod.str` | 游戏词表加载器（战网 NativeDll 可按游戏语言进一步选词） |

两份 JSON 均支持双斜线注释（`//`），键名严格区分大小写。`RA3LuaBridge.json` 的 `defines` 中，模组版本 `RA3E_VERSION` 和最低兼容版本 `REQUIRED_CORONA_LAUNCHER_VERSION` 都是字符串，请保留双引号。`enhancer/config.json` 的 `version` 用于选择增强功能，填整数 `11`。写在注释中的示例项不会生效。

整个加载流程按以下四个环节依次衔接：

1. **客户端下发组件与版本**：启动端负责提供并注入配套 DLL，按日冕约定上报兼容版本。红警 3 战网 Desktop 的普通模组还需在[发行清单中声明启动组件](build.md#上线前的启动端联调)。模组只需在 LuaBridge 配置中声明最低要求，并保留[主菜单版本检查](../UI/README.md#版本检查怎样接入)。若要启用 EnhancerCorona，在 LuaBridge 配置中请求加载，再由增强配置决定开启哪些具体功能。
2. **LuaBridge 合并引擎修复配置**：LuaBridge 读取模组 JSON 后，会查找宿主提供的 `RA3EngineFixer` 插件，先将 `ra3EngineFixer` 合并到该插件的 `customData`，再合并顶层配置。`luaPluginData` 仅由宿主提供，模组 JSON 中声明该数组会被直接拒绝。只要提供了模组 JSON，就应保留 `ra3EngineFixer` 对象（读取器通过 `at` 取值）；删除某个字段可能会让宿主默认值重新生效，只有显式设为 `false` 才能覆盖宿主原先的开启状态。
3. **加载 EnhancerCorona**：LuaBridge 依据 `loadEnhancerCorona` 从自身同目录加载 EnhancerCorona。如果 EnhancerCorona 读不到配置文件，会提前返回并跳过下述规则初始化。由于解析器没有统一的容错回退机制，遇到缺文件、键名拼写错误、类型不匹配或 JSON 语法错误时需逐项排查。
4. **界面与规则各司其职**：扩展设置页由 APT 渲染，而状态写入、规则传递、对象替换与本地化译文分属不同环节。界面上能看到勾选框，只说明 UI 渲染正常，不代表后端规则或模板替换已经接通。

## 哪些设置会影响原版对局

日冕与 RA3E 都启用了「禁止帝国围墙排队」，为什么在 RA3E 里却看不出区别？这是因为原版 1.12 中，帝国建造厂的建筑队列本身就只能容纳一项。为自己的模组选用引擎修复时，除了核对开关本身，还需结合模板是否满足触发条件，以及原版对同一条指令的处理方式综合判断。

| 适用范围 | 典型场景 | 验证要点 |
| --- | --- | --- |
| 沿用原版单位即可直接见效 | 水上机场降落、矿车对接、导弹集火、同时选中多座兵营 | 在同一张地图上重复相同操作，对照降落光标、交矿路径、转火时机与各座兵营收到的生产指令。 |
| 原版已有相同限制，或缺少触发模板 | 帝国围墙排队、普通生产栏的 Shift 批量生产、要求全部升级的判定 | 对照[建筑队列与限造](#建筑队列与限造)与[依赖特定模板的功能](#依赖特定模板的功能)，确认自有模板是否满足触发条件。 |
| 会执行检查，实际效果取决于场景 | 限造建筑计数、含悬崖标记的移动器、升级后切换命令栏 | 实测能否继续放置下一座建筑、单位能否上下悬崖，以及多选同型建筑时的按钮显示。 |
| 需配合地图脚本或额外资源 | 自定义存档、移动建筑、辅助施工、日冕 PvE 与散矿 | 对照[地图脚本与备用资源](#地图脚本与备用资源)，分别核验界面控件、规则值与局内表现。 |

### 建筑队列与限造

`MaxQueueEntries` 控制单条生产队列的排队上限，`MaxSimultaneousOfType` 控制同类对象的最大同时存在数量，而按住 `Shift` 点击则会一次性发起批量下单。引擎分别判定这三项限制：

| 配置项 | 在 RA3E 中的表现 | 移植到自有模组时 |
| --- | --- | --- |
| `DisallowQueueStructure` | 帝国建造厂的主、副建筑队列容量均为 1，围墙 `JapanWallPiece` 走副队列；副队列为空时正常下单，非空时原版就会拒绝新订单。 | 日冕引入此限制时两条队列容量均为 99；启用后，只要对应队列已有项目，即便仍有空位也无法继续排入名单内的围墙。 |
| `enableShiftBuildFix` | 普通生产栏仅对限造 2 至 10 个的模板取消 Shift 批量生产。原版明确限造的常规模板只有三名英雄、六座超武及两种帝国超武核心（上限均为 1），RA3E 未新增 2 至 10 限造的常规单位。 | 若将自制单位的上限设为 3，开启此项后按住 Shift 点击普通生产栏也只会下单 1 个；可分别用上限 1、3、11 做对照测试。 |
| `MultiSelectVirtualListObject` 的增强多选侧栏 | 按住 Shift 下单时，只要上限 ≥ 1，每座选中的建筑同样只收到单次生产指令，最终能否开工仍由引擎判定。 | 此逻辑独立于 `enableShiftBuildFix`。共用侧栏仅列出 `UNIT_BUILD` 指令，因此帝国建造厂会显示建筑核心，而围墙走另一类建造指令。 |
| `fixBuildLimit` | 限造 1 个时同样执行检查：统计已有对象时跳过建造时间为 0 且仍在展开的脚手架，但生产队列中的同类订单仍计入总数；常规对局中基本感知不到可建数量变化。 | 当一座施工中的建筑同时出现在场上与生产队列中时，重复计数会提前占满名额；建议在刚放基座、施工中、取消建造与完工四个节点分别核验。 |

以限造 1 座的苏联超武为例：只要队列中已有该项目，无论场上的脚手架是否计入，都无法再下第二座订单；但若将上限改为 2，第一座在施工阶段被重复计数，就会直接影响第二座能否下单。

由地图脚本直接创建、转交或克隆的对象需另行核对：原版计数会排除克隆对象，而当前修复代码未单独排除 `CLONED`，这类对象是否进入统计取决于具体玩法。

> **源码依据**：EA 的 `Japan/Structures/JapanConstructionYard.xml`、`JapanWallPiece.xml`、`GlobalData/LogicCommand.xml`，日冕提交 `905192335` 的建造厂与围墙名单，EnhancerCorona 的 `ext/BuildStructureExt.cpp`、`ext/ShiftBuildExt.cpp`、`ext/SelectionExt.cpp`，以及 EngineFixer 的 `BuildLimitFix.cpp`（连续拖墙与跨版本联机表现建议按需另行验证）。

### 依赖特定模板的功能

- **悬崖通行**：`debugFixCliff` 仅处理移动器本身包含 `CLIFF` 标志的模板。原版的 `TimeBombDummyLocomotor` 仅用于时空炸弹拖动时的地形判定，炸弹本身不可移动且速度为 0；为自制单位配置对应移动器后再实测上下悬崖寻路。
- **多项升级共同触发**：`RequiresAllTriggers` 默认关闭，原版与 RA3E 的常规单位均未显式启用。若某条逻辑要求同时具备 A、B 两项升级，开启 `fixUpgradeRequiresAllTriggers` 后，同时持有 A、B、C 的单位也能正常触发，而仅有 A 的单位依然不会触发。
- **升级后多选同型单位**：对于通过 `CommandSetUpgrade` 切换命令栏的模板，开启 `fixSameTypeUnitMultiSelectionCommandSet` 可在多选时保留升级后的按钮（原版 1.12 中盟军指挥中心、建造基地以及帝国道场、船坞、机甲工厂均采用了这一机制）。
  - 例如，同时选中两座已获得「高级许可」的盟军指挥中心（`AlliedOutpost`），界面会正常显示「最高许可」；若其中只有一座完成升级，则回退为默认命令栏。多座建筑同步生产则由 `MultiSelectVirtualListObject` 单独接管。
- **多套附着规则**：同一辆载具可以同时承载多个附着者，各附着者各自运行自己的模块（例如原版的磁雷与恐怖机器人）。若想让**单个**单位自身挂载多套 `AttachUpdate`，还需逐一核对 `AttachModuleId` 与各模块的 `id`；RA3E 常规单位不涉及这种单单位多附着组合。
- **移动建筑与辅助施工**：RA3E 虽开启了 `enableMovableStructure`，但未填入任何移动建筑或施工目标名单。若想实现工程车到场施工、离开暂停的效果，可参考[用推土机建造机场](#用推土机建造机场)。

## 扩展页与地图规则

RA3E 的「扩展」页默认展示两项收入倍率下拉框与一项禁超武复选框。由于未引入日冕的 PvE 与散矿资源，这两项入口在界面上默认隐藏，但插件底层仍按原有顺序完整读写全部五项规则，自定义地图也可随时查询。隐藏界面控件并不会清除旧预设、存档或地图任务目标传入的规则状态。

如果你的地图需要房主在房间里手动开关日冕 PvE 或散矿，可以参照[恢复入口的步骤与词条](../tools/RULE-CONTROLS.md)，使用[布局工具](../tools/rule-controls.cjs)单独恢复其中一项，或同时恢复两项。

| 选项 | 默认值与可选范围 | 在 RA3E 中的实际效果与边界 |
| --- | --- | --- |
| 玩家收入倍率 | 默认 1 倍；遭遇战提供 0.5、0.75、1、1.5、2、3、4 倍 | 符合条件的资金交易会在原倍率基础上再乘以所选值。非遭遇战房间的下拉框不提供 3 倍与 4 倍。 |
| AI 收入倍率 | 默认「不指定」；另有 2、3、4、5 倍 | 「不指定」时完全沿用原版经济规则（含 AI 难度固有倍率）；指定正值后，符合条件的交易按所选倍率结算。 |
| 禁用超级武器 | 默认关闭 | 禁止生产 6 种超武建筑或核心，并将地图预置及脚本动态创建的 3 种进攻型超武替换为禁用版本。 |
| 日冕 PvE（默认隐藏） | 默认关闭 | 底层可正常记录与查询规则值，但 RA3E 未配置日冕的阵营替换表，也没有自带增兵脚本。自定义地图仍可自行读取该开关。 |
| 散矿（默认隐藏） | 默认关闭 | 底层可正常记录与查询规则值，但 RA3E 未配置散矿对象与 AI 替换表。缺少配套脚本与资源时，单独打开规则不会呈现散矿玩法。 |

### 收入倍率适用于哪些资金来源

EnhancerCorona 会按每笔资金交易的类别判断是否套用倍率。当前配置版本 `11` 走版本 9 及以上逻辑：引擎玩家对象不含 `skirmishAI` 时走玩家路径，包含该对象时走 AI 路径。

| 结算路径 | 对应的交易类别枚举与常见场景 |
| --- | --- |
| 套用扩展倍率 | `HARVESTER`（矿车交矿）、`CAPTURE_BONUS`（占领奖励）、`AUTO_DEPOSIT`（油井等定期入账）、`BOUNTY`（赏金）、`SPECIAL_POWER`（特殊技能收益）、`STEAL_MONEY`（窃取资金） |
| 沿用原引擎结算 | 其余所有类别，包括 `STARTING_CASH`（开局资金）、`SELL_OBJECT`（出售）、`CANCEL_BUILD`（取消建造）、`MONEY_CRATE`（资金箱）、`SCRIPTED_MONEY_ACTION`（地图脚本发钱）、`SHARED_DEPOSIT`（共享入账）、`PLAYER_GIVE_MONEY`（玩家转账）、`INFILTRATOR`（渗透）与 `CASH_HACK` |

同一项玩家操作在底层可能触发多种交易类别，判断时应以实际类别为准，不能仅凭技能名称臆断。此外，飘字显示走的是独立路径：版本 9 以上的自动收入与附着式收益浮字会按交矿类别查询倍率并取整显示。浮字与实际入账可能受不同条件及取整规则影响，验证经济数值时请直接比对玩家余额。

验证时可以用两座[中立油井](../Data/Neutral/Neutral.xml)做最小对照：其定期收入继承自 SDK `SageXml/Neutral/Structures/OilDerrick.xml` 中的 `AutoDepositUpdate`，而 `Modules/AutoDepositUpdate.xsd` 将缺省的 `TransactionCategory` 设为 `AUTO_DEPOSIT`。给玩家与 AI 各预置一座油井、初始资金设为 10,000 且开局不操作（避免 AI 消费干扰），在 Retail 1.12 离线实测开局前 5 次定期入账的结果如下：

| 选项组合 | 玩家单次入账 | 简单 AI 单次入账 | 5 次入账后余额（玩家 / AI） |
| --- | ---: | ---: | ---: |
| 玩家 1 倍、AI 不指定 | 15 | 15 | 10,075 / 10,075 |
| 玩家 2 倍、AI 3 倍 | 30 | 45 | 10,150 / 10,225 |

可见两局的开局资金均未翻倍。其余交易类别、油井初次占领奖励、小数取整边界及其他 AI 难度如有需要，可按同法补充实测。

> **源码依据**：EnhancerCorona 的 `ext/GainMoneyCheatExt.cpp`、`ext/CheatMultiplierDropdown.cpp`、`ra3defines/ra3_types.h`，以及 SDK 的 `Includes/MoneyTransactionCategory.xsd`。

### 禁用超级武器的实现机制

如果只限制玩家新建超武，地图上原本预置的超武依然能够发射。RA3E 沿用日冕的方案，将「禁止生产」与「创建时替换」组合使用：

1. **禁止生产**：`DisableSuperWeapons` 列出 6 个模板。在配置版本 11 下，EnhancerCorona 会在第 1 帧读取原始规则，对 `Player_1` 至 `Player_8`、`PlyrCreeps` 与 `PlyrCivilian` 逐一执行 `ALLOW_DISALLOW_ONE_BUILDING`（旭日帝国填入的是生产核心模板名）。
2. **替换进攻型超武**：`DisableSuperWeaponsReplaceObject` 配置了 3 组映射。无论是加载地图预置建筑，还是地图脚本在局内动态创建，插件都会按原模板名查找对应的禁用版模板（旭日帝国此处填建筑本体模板名）。如果查不到替换模板，游戏会照常创建原建筑，因此必须把对应 XML 编译进模组。
3. **保留外观与常规互动**：[DisabledSuperWeapons.xml](../Data/DisabledSuperWeapons.xml) 通过 `inheritFrom` 继承原版建筑，并以 `EquivalentTo` 声明等价关系。禁用版本将命令栏切换为 `EmptyCommandSet`，移除技能、发射更新、就绪倒计时与语音提示，同时完整保留出售、修理与工程师进驻等常规模块。超时空传送仪、铁幕装置与纳米虫群巢穴仅做禁建处理，不启用上述替换。

日冕的原始参考位于 `Data/AnnihilationMode/{Allied,Soviet,Japan}/Structures/`；RA3E 将三座禁用建筑收敛到同一文件，并由 [Mod.xml](../Data/Mod.xml) 统一引入。开发时需留意一个小细节：盟军质子撞击炮的开火与信标节点共用 `ModuleTag_ParticleCannon`，当前 SDK 按同一模块名处理继承，移除一次即可，重复移除会导致编译报错。

**复测方法**：在双人地图上为双方各预置三座高级超武，并在开局后用脚本再动态生成一套；保证供电充足，利用 `UNIT_SPECIAL_POWER_READY` 监测就绪状态，保持地图不变仅切换禁超武开关。离线对照实测中，关闭开关时 12 座建筑全部就绪，玩家从操作栏依次发射了三种超武。开启开关后 12 座全部被替换为禁用版本，无一就绪。（如需覆盖帝国已有核心现场展开、读档恢复或地图额外授予的独立技能，请另行设计用例。）

> **源码依据**：`ext/DisableSuperWeaponCheckBox.cpp` 第 31–85 行、`ext/GameObjectInstantiateExt.cpp` 第 13–38 行、`ext/EnhancerConfigManager.cpp`。

### 地图脚本能读到什么

在已加载 EnhancerCorona 的 Lua 环境中，可通过以下函数查询局内规则与玩家余额。如需恢复隐藏的复选框，建议先阅读 [createTab()](../UI/flash/CoronaUIMain/CoronaGameSettingsNewPanel.as) 和 [Enhancer 配置](../Additional/Data/enhancer/config.json)中的注释，再对照[行号与词条表](../tools/RULE-CONTROLS.md)。

| Lua 函数 | 返回值与使用要点 |
| --- | --- |
| `exModeGetCheatMultiplier()` | 返回玩家收入倍率设定值；读不到时默认返回 `1`。 |
| `exModeGetAICheatMultiplier()` | 返回 AI 收入倍率设定值；读不到或选「不指定」时返回 `-1`，**切勿直接把 `-1` 当成乘数参与运算**。 |
| `exPlayerGetCurrentMoney("Player_1")` | 按玩家脚本名读取当前余额；找不到对应玩家时同样返回 `0`。 |
| `exIsCoronaPVEEnabled()` | 返回局内日冕 PvE 开关状态，数值为 `0` 或 `1`。 |
| `exIsLooseOreEnable()` | 返回局内散矿开关状态，数值为 `0` 或 `1`（注意函数名结尾为 `Enable` 而非 `Enabled`）。 |

在 Lua 4 中数字 `0` 同样被视为真值，判断开关时务必显式写成 `== 1`。如果地图需要同时兼容未加载插件的环境，调用前应先检查函数是否存在；另外，前两个倍率函数只反映房间原始选项，不能直接代替对实际余额的核对。

**关于地图任务目标 ID 的强制开关**：本版 EnhancerCorona 会扫描地图任务目标（Mission Objectives）的标识符：
- 标识符严格等于 `ForceCoronaPVE=1` 时，强制开启日冕 PvE。
- 标识符以 `ForceLooseOre` 开头时，会截取其后文本并去除首尾空白：剩余内容为 `1` 则开启散矿，为其他非空值则关闭，为空则保持不变。按源码逻辑，`ForceLooseOre 1` 会开启散矿，而 `ForceLooseOre=1` 反而会将其关闭。

源码中另有一套读取 `map.str` 同名键的逻辑，但当前注册入口并未启用它。实际使用时，建议在目标地编与游戏环境下核实写法保存、触发时机以及存读档后的状态保持。

在日冕的配置中，`CoronaPVEReplaceObject` 用于替换基地与科技建筑，`ScatterOreNodeReplaceObject` 用于替换矿点、矿车与矿场，`ScatterOreAIReplace` 用于替换 AI 个性。RA3E 未内置这些替换表及配套资产。向自有模组移植时，务必连同目标资产一并准备——普通对象模板缺失时还能回退到原模板，但 AI 个性查找分支没有同等的空值回退保护，切忌只复制名称而不补资产。

> **源码依据**：EnhancerCorona 的 `Lua/LuaExtRegistry.cpp`、`Lua/LuaFuncExt.h`、`ext/CoronaPVECheckBox.cpp`、`ext/ScatterOreNodeCheckBox.cpp`、`ext/GameMapExtraRuleExt.cpp`、`ext/AIPersonalityReplaceExt.cpp`；日冕对照见 `Additional/Data/enhancer/config.json`、`Data/LooseOre/`、`Data/AnnihilationMode/`。

### 联机与存档边界

扩展设置页通过 `Enhancer#Query#…` 读写三项可见规则。游戏规则串按注册顺序依次保存：玩家倍率、AI 倍率、禁超武、日冕 PvE、散矿；默认前缀为 `EXT `，每项末尾带一个空格。存档则依次写入 `ExtRule0` 至 `ExtRule4`。在兼容版本迭代中，切勿随意打乱注册顺序。当规则串缺少扩展前缀或字段数不足时，解析器会提前返回，此时各项是否已恢复默认值取决于游戏信息对象是否完成重置。

常规局内规则在缺少当前游戏信息或处于自动匹配模式时会回退到默认值；不过禁超武的首帧禁建逻辑直接读取原始规则，地图任务目标也可能单独改写局内开关，因此不能假定所有入口受完全一致的约束。局域网房间界面也已给出额外提示——联机、局域网、录像回放与存读档都应分别实测，单机遭遇战通过不代表其余模式自动无误。

> **源码依据**：`dllmain.cpp` 初始化顺序、`ext/GameRuleStrExt.cpp`、`ext/GameRuleStrExt.h`、`ra3defines/ra3_types.h` 中的 `legalModeForExtentionRule`。

## RA3LuaBridge.json 逐项说明

RA3E 写入 9 个顶层字段，其中 `defines` 下的两项分行列出。LuaBridge 将 `defines` 中的字符串和数字按原类型注册为 Lua 全局变量。源码行号以 RA3LuaInterop 提交 `1a2bd35` 为基准，其中 **B** 指 `RA3LuaBridge/RA3LuaBridge.cpp`，**F** 指 `RA3EngineFixer/RA3EngineFixer.cpp`；「开 / 关」对应 JSON 布尔值 `true` / `false`。

| 字段 | RA3E 设定 | 生效条件与用途 |
| --- | --- | --- |
| `enhancedLuaNuggetEventPrefix` | `"LuaNugget_"` | 名称以此前缀开头的武器事件走增强回调（当前间谍伪装事件即与 `Scripts.lua` 同名）。Lua 回调函数必须使用完整事件名。`B 240`、`LuaEventNugget.cpp 138`。 |
| `defines` → `REQUIRED_CORONA_LAUNCHER_VERSION` | `"3.12.9701"` | 声明模组所需的最低日冕 DLL 兼容版本；[调整后直接重新打包即可](build.md#改版本要求或文字)，无需重编菜单。`CORONA_LAUNCHER_VERSION` 由客户端动态上报，切勿在模组中覆写。`B 275–303`、`Defines.cpp`。 |
| `defines` → `RA3E_VERSION` | `"1.0"` | 供[地图脚本识别模组和版本](lua.md#在地图里识别-ra3e)。制作其他模组时请改用自己的变量名。`Defines.cpp`、`B 742–754`。 |
| `isolatedLuaStateForMapScript` | 开 | 为地图脚本创建独立的 Lua 状态机，与对象脚本隔离全局变量。`B 234`。 |
| `isolatedLuaStateWithDetailedContext` | 开 | 启用独立地图环境后，为地图 Lua 报错附带更详细的地编上下文定位（HUD 报错条显示仍需满足自身的初始化条件）。`B 237`。 |
| `enableCustomSaveGameSupport` | 开 | 启用 `OnSaveGame` 与 `SavedGameDataTable`，供地图自行保存自定义数据（读档恢复与旧档兼容需另行测试）。`B 246`、`GameState.cpp 92`。 |
| `fixObjectPlayerScriptNameReturnNil` | 开 | 玩家存在但脚本名为空时返回空字符串；若对象或玩家本身无效，仍可能返回 `nil` 及错误信息。`B 252`、`GameObject.cpp 137、531`。 |
| `fixObjectHasUpgrade` | 开 | 新版查询会按升级类型同时检查所属玩家集合与对象自身集合；传入有效升级模板时，命中返回 `1`，未命中返回 `nil`。`B 257`、`GameObject.cpp 2662`。 |
| `ra3EngineFixer` | 对象 | 显式声明下列 27 项底层引擎修复开关。`B 113–152`。 |
| `loadEnhancerCorona` | 开 | 请求 LuaBridge 从同目录加载 EnhancerCorona；对应的配置与资源需另行备齐。`B 346` 起。 |

### ra3EngineFixer 的 27 个引擎修复开关

在对应版本的插件源码中，这批开关默认均为关闭，但客户端可能预先注入自己的默认值。RA3E 显式开启了其中 26 项、关闭了 1 项。下表列出各项修复逻辑与验证重点，具体场景见[适用范围](#哪些设置会影响原版对局)。

| 字段 | RA3E 设定 | 修复作用与验证重点 | F 行号 |
| --- | --- | --- | --- |
| `fixContainDesync` | 开 | 降低容器、驻军与子对象逻辑对客户端绘制坐标的依赖，与 `fixDesync2` 共用入口。 | 185–204 |
| `debugFixCliff` | 开 | 修正移动器包含 `CLIFF` 表面却无法在悬崖移动的问题。原版常规单位不会因此获得爬崖能力，详见[模板条件](#依赖特定模板的功能)。 | 169 |
| `fixAttachedUnitAttackCheck` | 开 | 修正查找附着列表失败时的判断，避免曾被附着的单位无法直接攻击附着在其他单位上的目标（例如附着在其他单位身上的爆裂机器人）。 | 228 |
| `fixAttachListOnObjectDie` | 开 | 载体被毁时，避免一个附着者移除后跳过下一个。苏联赏金标记（`SovietProductionKickbackHelper`）收到目标被毁的通知才会发钱。可先给车辆挂上磁雷或信标，再施加赏金协议，在标记到期前摧毁车辆，检查赏金是否到账。 | 234 |
| `useNewGetTableLogic` | 开 | 启用新版 Lua 对象表获取逻辑（即使关闭也保留旧版修复）；重点回归受伤回调及以对象表作表键的脚本。 | 259 |
| `fixAircraftsBuiltByWaterAirFieldCannotPark` | 开 | 放宽飞机进入机场时的高度检查。选中新造且尚未开火的飞机，将鼠标移到有空位的水上机场，检查降落光标和点击后的降落指令。 | 276 |
| `fixUpgradeRequiresAllTriggers` | 开 | 设置 `RequiresAllTriggers=true` 时，具备全部指定升级即可，允许同时持有额外升级，详见[模板条件](#依赖特定模板的功能)。 | 282 |
| `fixAttachNuggetGetAttachUpdate` | 开 | 优先按 `AttachModuleId` 查找对应的 `AttachUpdate`，无匹配项时仍回退到首个可用模块。 | 240 |
| `supportMultipleAttachUpdates` | 开 | 允许同一对象挂载多个 `AttachUpdate` 模块，与上一项独立控制；常规单位不涉及此组合，详见[依赖特定模板的功能](#依赖特定模板的功能)。 | 250 |
| `fixLuaWorldBuilderScriptApiArguments` | 开 | 修正 Lua 调用地编动作与条件时的参数转换，回归时重点检查对象、坐标与枚举参数。 | 266 |
| `fixDamageNuggetsSkipTarget` | 开 | 同一武器有多个 `DamageNugget` 时，每段结束后恢复原目标，避免后续伤害段漏算。可对照鬼王冲锋的不同伤害段。 | 298 |
| `fixForceFireScatterCoordinates` | 开 | 强制攻击地面时更新散布中心，避免沿用上一目标的坐标。散布半径不变。 | 313 |
| `preventThreatLevelCheats` | 开 | 零价值对象、建造时间为零且仍在展开的脚手架，以及按 `SLAUGHTERED` 方式销毁的单位，均不增加协议威胁度。 | 304 |
| `fixLuaVirtualMachineNotInstruction` | 开 | 修正游戏内置 Lua 虚拟机对 `not` 指令的求值，重点回归组合逻辑条件与空值。 | 322 |
| `optimizeFxParticleSystemManager` | 开 | 优化粒子系统管理器的链表插入逻辑，可结合帧耗时与画面表现验证。 | 338 |
| `fixShieldSphereDamageScalarDetails` | 开 | 弹体被护盾拦下时，用护盾所属单位匹配武器的 `DamageScalarDetails`，并将该单位的位置传给伤害计算。原版缺少目标时可能误用第一条无需升级的倍率。 | 346 |
| `fixCollisionManagerReinitialization` | 开 | 碰撞对象重复登记前先注销旧记录。可在单位受到超时空裂缝系列协议影响时存档并读档，修复逻辑也适用于读档以外的重复登记。 | 354 |
| `fixGatherEjectUpdateXferVector` | 开 | 读入 `GatherEjectUpdate` 前清空已初始化的内部列表，再交由原版读取。建议用真空内爆弹生效期间的存档验证。 | 360 |
| `fixSameTypeUnitMultiSelectionCommandSet` | 开 | 多选同型单位时，当前命令栏相同就保留该栏，不同则使用默认栏。含 `CLONED` 对象时跳过更新。可用[盟军指挥中心](#依赖特定模板的功能)对照单选与多选。 | 366 |
| `fixHarvesterState` | 开 | 矿车对接矿点失败后转入移动重试。跳过正在展开的交矿目标另由 EnhancerCorona 的 `ext/ResourceGatheringManagerFix.cpp` 处理。 | 373 |
| `disableShrunkUnitSuicideWhenCollideStructure` | **关** | 保留原版的缩小单位撞建筑自毁判定。 | 391 |
| `fixVirtualDamage` | 开 | 判断是否停火前，清理已过期或对应弹体已失效的预计伤害。治疗时不再清空全部记录。目标处于 `UNDERGOING_REPAIR` 状态时，停火阈值为当前生命值加初始生命值的 25%，实际生命值不变。见[导弹集火](#导弹集火与预计伤害)。 | 379 |
| `fixVirtualDamageWithDamageAbsorbers` | 开 | 目标有伤害吸收者时也登记预计伤害。可对照有无点防御纳米机器人保护时的转火时机。 | 385 |
| `hidePlayerRealNameInObjectDescription` | 开 | `ObjectDescription` 改用玩家脚本名，对局界面仍可显示昵称。若脚本依赖从描述文本中解析昵称，需同步调整。 | 403 |
| `fixBuildLimit` | 开 | 统计同类对象时跳过 `UNPACKING` 且 `BuildTime=0` 的对象。限造 1 个时也会检查，详见[建筑队列与限造](#建筑队列与限造)。 | 455 |
| `fixDesync2` | 开 | 补充容器同步修复，建议与 `fixContainDesync` 一起启用。两项共用入口，只关闭其中一项时仍会进入该分支。 | 185–204 |
| `fixShieldSphereProjectileDesync` | 开 | 贝塞尔抛射体或导弹缺少路径点时，改用上次与当前位置（若无上次位置则两端均取当前位置）；护盾查询还会排除带 `NO_DETONATE` 的贝塞尔模块，涉及跳跃穿盾的场景建议另行实测。 | 472 |

另有两项示例默认留在注释中，未计入上表：

- `performanceStatisticsApt`：可在非 Origin 版显示帧率、逻辑与渲染耗时等指标；取消顶层示例注释即可加载 `PerformanceStatistics.swf`（深度 `567`），具体显示逻辑见[面板脚本](../UI/flash/PerformanceStatistics/scripts/Script.as)，加载条件见 `B 304`。
- `fixReplaySetLocalPlayerDesync`：DLL 默认关闭，见 `F 463`。

**本地化与客户端协同**：EngineFixer 初始化成功后会启用 UTF-8 的 STR 文本转换（`F 491`），但这不代表原版在插件尚未启动前就能解析 UTF-8；按游戏语言挑选 `?chinese_s` / `?chinese_t` 后缀则由战网的 NativeDll 负责。正因如此，RA3E 将双语启动提示直接内置在菜单 APT 中，并复用原版退出按钮译文。排查版本问题时，请分别核对兼容协议号、DLL 文件版本与实际生效的模组配置。

### 导弹集火与预计伤害

标枪兵的普通导弹与打击者‑VX 的防空导弹均采用 `VirtualDamage="SHARE"`：当飞行中的导弹预计足以击毁目标时，其他友军单位便会提前转火（`SOLO` 仅计自身伤害，`NONE` 不参与该判断）。

- **发射者先被摧毁**：原版 1.12 在导弹命中时按发射者编号查找记录；若发射者已阵亡，命中后可能残留一笔未清理的预计伤害。由于自动索敌与手动集火都会检查这笔伤害，重新下令攻击也未必能立刻开火。开启 `fixVirtualDamage` 后，下次判定前会自动清除弹体编号非零且已失效的记录，仍在飞行的导弹则继续计入。
- **目标有点防御纳米机器人保护**：原版 1.12 遇到能代目标吸收伤害的附着物时会跳过预计伤害登记，而 `fixVirtualDamageWithDamageAbsorbers` 恢复了这项登记。验证时可让一队标枪兵用普通导弹自动攻击多辆受纳米机器人保护的残血载具，观察首轮导弹是否自动分散到不同目标。

### 按玩法选用引擎设置

如果只想沿用 RA3E 的玩法，保留现有配置即可。制作自己的模组时，可以根据单位、AI 和战役的设计，选用适合的引擎修复与扩展功能。

下文以日冕的做法为例，介绍如何限制随机选择的 AI 对手、调整变形单位的框选规则，以及为新战役保存进度。将需要的字段合入 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 的 `ra3EngineFixer` 对象，并把示例中的单位和 AI 换成自己模组的模板。

#### 防止跳过技能准备阶段

部分技能施放前需要展开或蓄力，玩家通过特定操作可能跳过准备阶段直接出招（社区常称「速 F」）。`fixSpecialAbilityUpdateSkippingAIUnpackState` 用于修复这一问题，DLL 默认关闭，RA3E 沿用默认设置。

如果你的自定义单位也存在类似漏洞，可将该项设为 `true`——DLL 在处理技能指令前会暂存对应 `SpecialAbilityUpdate` 的状态编号并在处理后恢复。测试时对比正常施放与原先可触发「速 F」的操作，确认技能按时生效，并补测中途取消与重新施放。（步兵驻军后切换武器由[苏联单位 XML](../Data/Soviet/Changes.xml)单独处理。）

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

> 以上用法均对照日冕配置与 DLL 源码核验，具体实现见 `RA3EngineFixer` 中的 `SpecialAbilityUpdateFix.cpp`、`AIPersonalityRandomSelector.cpp`、`CustomSelectionRules.cpp` 与 `CampaignFix.cpp`。

## enhancer/config.json 逐项说明

RA3E 当前写入了 9 个配置字段。EnhancerCorona 的默认值与反序列化结构定义在 `ext/EnhancerConfigManager.h`，读取游戏路径与解析模板名则位于 `ext/EnhancerConfigManager.cpp`。空名单不会自动继承日冕的默认配置。这里的 `version` 是 EnhancerCorona 的配置版本，更新模组或提高客户端最低要求时无需跟着改。

| 字段 | RA3E 设定 | 生效条件与源码依据 |
| --- | --- | --- |
| `version` | `11` | 默认为 `1`。设为 `11` 时脚本参与者容量扩展至 8 人、增强计分板按 9 行处理、暂停菜单支持阵营标识查询，详见下方版本演进表。 |
| `enableShiftBuildFix` | 开 | `ext/ShiftBuildExt.cpp` 仅对 `MaxSimultaneousOfType` 为 2 至 10 的模板清除普通生产指令的 Shift 标记。原版无相应常规模板，见[建筑队列与限造](#建筑队列与限造)。 |
| `enablePlayerScriptFix` | 关 | 未启用 `dllmain.cpp` 第 185 行的玩家脚本修复（注释注明出于联机同步风险考量）。 |
| `enableMovableStructure` | 开 | 挂载建筑移动判定逻辑；由于未填写 `MovableStructure` 名单，普通建筑不会因此变为可移动。见 `ext/UnitOfStructureMovable.cpp`。 |
| `enableSovietStructurePlaceWhenLagFix` | 开 | 需配置版本 ≥ 7。主建筑或副建筑队列容量为 1、建造时间为 0 且每帧进度为 100 时，补齐尚未完成的队列进度。以苏联电厂为例，点击图标即可选址，放置后仍需 10 秒展开。判定不限阵营。见 `ext/BuildStructureExt.cpp` 第 74–130 行。 |
| `DisableSuperWeapons` | 6 个模板 | 开启禁超武时的首帧禁建名单，详见下表。 |
| `DisallowQueueStructure` | `JapanWallPiece` | 仅在对应建筑队列为空时受理名单中的订单。原版帝国建造厂的单槽队列已有相同限制，见[建筑队列与限造](#建筑队列与限造)及 `ext/BuildStructureExt.cpp` 第 59–72 行。 |
| `DisableSuperWeaponsReplaceObject` | 3 组映射 | 开启禁超武时，创建高级超武即替换为禁用版本，详见下表。 |
| `MultiSelectVirtualListObject` | 12 个模板 | 增强多选侧栏取其中一座建筑的当前命令栏，只列出 `UNIT_BUILD`，生产、暂停与取消指令分别发给各座建筑。名单非空时还会启用 W 键多选、建筑编组与集结点处理。普通拖框另查移动建筑名单。见 `ext/SelectionExt.cpp` 第 365、485 行起。 |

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

| 起始版本 | 带来的行为变化与配套检查项 |
| --- | --- |
| 6 | 启用新版倍率查询与设置接口（自动收入与附着收益浮字仍有独立的版本判定）。 |
| 7 | 建筑排队限制与高延迟放置修复切入新版分支，见 `ext/BuildStructureExt.cpp`。 |
| 8 | 多目标技能计算最小长度时增加短距离保护，仅在配置了对应映射时触发，见 `ext/MultipleTargetOCLSpecialPowerExt.cpp`。 |
| 9 | 玩家倍率改为与原倍率相乘，交矿浮字另行处理。水上箱子由独立条件控制，不能仅靠版本号认定已开启。 |
| 10 | 改进 Lua 32 位无符号整数参数转换，见 `Lua/LuaFuncExt.h` 第 75 行起。 |
| 11 | 昵称、参与者事件与禁建名单扩展支持至第 7、8 名玩家；增强计分板按「表头 + 8 名玩家」预留容量；暂停菜单按映射或阵营字段查询帧标识。实际房间人数上限、网络与录像支持仍取决于引擎与客户端。 |

需要特别留意的是，RA3E 当前随附的 `enhancerapt.bin` 内部 APT 仍为 **7 行计分板**。若第 1 行用作表头，第 7、8 名玩家就会面临缺行显示。验证计分板时，建议写入表头和 8 个不同昵称，逐项检查三列更新、清空与开启新一局后的重置情况，同时确认最终生效的界面流未被客户端或其他包覆盖（参见 `ui/ScoreBoardExt.cpp` 第 14–46 行、`info/AptFaction.cpp`、`common/util.cpp`、`ext/TheMessageSteamExt.h`）。

### 未写入字段与失效旧开关

对照 EnhancerCorona 提交 `c9d6395` 的反序列化清单，以下字段在 RA3E 中保持缺省：

| 字段 | 缺省表现与注意事项 |
| --- | --- |
| `MovableStructure` | 为空，没有建筑获得额外的可移动资格。 |
| `TruckerAssistStructure` | 为空，辅助施工功能不启动。苏联机场仍在建筑多选名单中，建造方式保持原样。详见[推土机示例](#用推土机建造机场)。 |
| `InstantiationReplaceObject` | 为空；一旦填写，其无条件替换优先级高于按规则开关触发的替换。 |
| `ScatterOreNodeReplaceObject`、`ScatterOreAIReplace`、`CoronaPVEReplaceObject` | 均为空；仅打开对应规则不会凭空引入日冕的内容。 |
| `FixTurretObjects` | 为空，未对任何模板调整炮塔回转行为，见 `ext/TurretBackHomeExt.cpp`。 |
| `MultipleTargetSpecialPowerVirtualSignalObjects`、`MultipleTargetSpecialPowerInvertPositionsLength` | 均为空，未配置多目标技能指示物与坐标反转长度。 |
| `AptFactionsNameMap`、`enableAptEnhancerGetFaction` | 分别为空与关闭；后者控制额外的阵营查询接口，版本 11 的暂停菜单查询另走独立入口。 |
| `customRuleId` | 为空，沿用默认前缀 `EXT `；修改该前缀会影响跨版本联机与录像解析，须谨慎评估。 |
| `enableAssembleStructureExt`、`enableMoneyCheatExt`、`enablePlayerTechExt`、`enableUnitBuildLimitFix` | 默认关闭。JSON 解析器虽仍识别这些旧键名，但当前入口并未由它们控制功能开关——**切勿试图将 `enableMoneyCheatExt` 设为 `false` 来关闭收入倍率**，倍率逻辑是在初始化流程中直接注册的。 |

另外，`enableSpawnCrateOnWater` 虽然出现在 C++ 结构体与初始化条件中，但并未加入该版本的 JSON 反序列化宏，发布版 DLL 中也无此键名，因此不能通过写 JSON 来启用它。

### 用推土机建造机场

想做出《命令与征服：将军》里推土机现场施工的效果（放下工地后推土机在场持续建造，离开即暂停，返回后继续），可以拿苏联机场做最小演示。这是早期演示用的经典案例，RA3E 与日冕常规对局均未启用该机制。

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

工地必须位于名单内、处于 `UNPACKING` 状态、带有展开模块并通过资金检查。每次成功调用都会把续建期限刷新到当前逻辑帧 + 5（若已暂停则尝试恢复），重复调用不会叠加建造速度。验证时依次测试离开暂停、返回续建、资金不足与取消建造四个场景。

> **注意默认空名单风险**：RA3E 默认未配置施工名单。即便能调用 [`exTruckerContinueBuild`](examples/EnhancerCorona.lua#L604)，也请先配齐上述名单再使用——若省略工地或传入已销毁对象，DLL 会尝试读取建造者的当前目标，在空名单下该路径可能未初始化并引发崩溃。务必显式传入两个有效对象，并显式写成 `accepted == 1`（Lua 4 中 `0` 同样为真）。
>
> 以上示例对照 `ext/TruckerExt.cpp`、`ext/UnitOfStructureMovable.cpp` 与 `Lua/LuaExtRegistry.cpp` 整理；仓库不附带 `MyDozer` 模板。

## 地图脚本与备用资源

- **脚本环境与事件回调**：地图 Lua 与对象脚本拥有各自独立的全局作用域。名称以 `LuaNugget_` 开头的武器事件会自动调用同名函数，范例见[间谍伪装事件](../Data/GlobalData/Weapon_Allied.xml)及 [Scripts.lua](../Additional/Data/Scripts/Scripts.lua)。
- **自定义存档**：地图可通过 `OnSaveGame` 与 `SavedGameDataTable` 存取自定义进度；五项扩展规则另按[局内规则的存档顺序](#联机与存档边界)独立保存。
- **脚本报错提示**：地图 Lua 报错时会自动附带地编上下文；[`_ALERT`](../Additional/Data/Scripts/_ALERT.lua) 保留原回调，提示界面就绪后最多同时展示 5 条报错，约 10 秒后自动清除。
- **玩家与升级查询**：玩家存在但脚本名为空时返回空串；`ObjectDescription` 改用玩家脚本名（界面仍显示昵称）；升级查询同时覆盖对象自身与适用的玩家升级，详见[函数目录](examples/README.md)。

以下资源已随 RA3E 编译入包，可供自定义地图或模组按名称直接引用（常规对局中不会自动触发）：

| 资源 | 用途与调用条件 |
| --- | --- |
| [117 个属性修正器](../Data/GlobalData/AttributeModifier_MapLua.xml) | 覆盖区域增减益、移速调整、时空裂缝与箱子效果等，由地图按需绑定目标与时机（普通对局的箱子不会自动套用）。 |
| [通用武器与事件](../Data/GlobalData/BaseWeapon.xml) | 包含五种 `DummyWeaponWarhead` 辅助弹头、自毁武器 `GeneralSuicideWeapon` 及触发 `OnGenericEvent` 的 `LUAEventTrigger`（中立建筑换旗不依赖定时开火或 Lua 轮询）。 |
| [`DebugForzenShortCircuit`](../Data/GlobalData/Weapon_PlayerPower.xml) | 对半径 5 内己方建筑或基地车施加数值为 `-1` 的次级伤害，具体状态变化需按实际地图场景实测。 |
| [`Vet` 质子命中特效](../Data/GlobalData/FXList.xml) | 常规死亡效果仍指向普通版，单位晋升至星级不会自动切换至该特效，需显式引用。 |

## 分发前的验收清单

1. **核对资源优先级**：检查最终打包产物中的两份 JSON、版本提示及客户端上报版本。当多个 BIG 提供同一游戏路径时，先确认哪份文件覆盖胜出——引擎不会在资源层自动逐项合并两份同名 JSON 或两份 `Data/mod.str`。
2. **实测规则与界面**：进入遭遇战核对「扩展」页标签、禁超武复选框、两项倍率下拉框及各档文字，再进局验证余额变化与建造限制。若 Lua 脚本能读到开关、场内矿点或建筑却没有替换，优先排查映射表与目标模板是否编入。
3. **分模式回归测试**：分别验证自定义地图、存读档、联机主客机与录像回放。排查不同步时，固定相同的版本、地图、初始资金与随机种子，并记录首个产生分歧的游戏帧。

### 源码与二进制对照基准

| 对照资料 | 用途说明 |
| --- | --- |
| RA3E 两份配置、`Data/GlobalData/Weapon_Allied.xml`、`Data/Neutral/Neutral.xml`、`Additional/Data/Scripts/Scripts.lua` | 当前模组的配置值、武器事件与油井继承链。 |
| RA3LuaInterop `1a2bd35`、`6559876` | 前者对应上文 B / F 的行号定位，后者用于交叉核对；源码与发布版 DLL 按可见配置键与实际行为对齐。 |
| EnhancerCorona `c9d6395` | 字段定义、版本演进、脚本接口与五项规则（头文件以该提交的 `ext/EnhancerConfigManager.h` 为准）。 |
| Corona `cde9011f8`、`2994d41d1` | 两份 JSON 的配置示例、日冕脚本与禁用超级武器的替换模板。 |
| 战网 Desktop `549a708`、Client `d8fa87e` | 启动与注入入口见 `Services/Mods/ModLaunch.cs`、`Services/Mods/Injection/ModPluginConfiguration.cs`、`LuaCustomDataBuilder.cs`；词条选词逻辑见 `NativeDll/source/game_text.ixx`、`new_text.ixx`。 |

上述核对所用的战网 Desktop 2.0.1.0 随附组件与 `LuaBridge20261024` 公测目录中的同名 DLL 哈希一致，可供复核测试环境时比对（其他发行版请按对应组件自行校验）：

| 文件 | SHA-256 |
| --- | --- |
| `RA3LuaBridge.dll` | `254f8a29062bc32b51046e68a1a6e9caa864f567d2e33db72f254f05781b8371` |
| `EnhancerCorona.dll` | `1a4f7c776d6bd85968635a35886886e07475b2e9286d8cd17b8c78c7a14f1587` |
