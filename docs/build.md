# 构建并接入 RA3E

[项目首页](../README.md) · [不同 SDK 的打包方式](#用不同的-sdk-打包) · [配置参考](configuration.md) · [地图 Lua](lua.md)

## 用 EALAModStudio 构建

仓库已内置预编译菜单。日常修改 XML、Lua、配置或本地化词条时，直接使用 SDK 图形界面构建即可，无需安装 Python、Flash 或 APT 编辑器。

### 第一次构建

以下操作以工程目录 `Mods/RA` 为例：将仓库克隆或复制到 SDK 的该目录，并先确认能直接找到 `Mods/RA/Data/Mod.xml`，避免多套一层目录。

- **SDK-X**：保留仓库原有的 `Additional/` 目录，无需调整文件位置。
- **EA SDK v3 + [Bibber 扩展](https://bibber.eu/downloads/ra3-mod-sdk-expansion/)**：在工程副本中将 `Additional/` 改名为 `Misc/`；也可以新建 `Mods/RA/`，复制 `Data/`、`ART/`，再将 `Additional/Data/` 复制为 `Misc/Data/`，确保存在 `Mods/RA/Misc/Data/mod.str`。

打开 `EALAModStudio.exe`，选中 `RA` 并填写模组版本号（例如 `1.0`）。按下表勾选构建步骤后点击 **Build Mod**。沿用预编译菜单时，请保持「建立 AptUI」处于关闭状态。

| 阶段 | SDK-X | Bibber 扩展 |
| --- | --- | --- |
| 编译 | 勾选 **04 建立全局数据**、**09 修复中立资产**；下拉框选择 **05 建立基础数据** | **Build Global Data**、**Build Static Data**、**Fix Assets** |
| 打包 | 勾选 **10 复制额外文件**、**12 建立 Big 文件**、**14 建立 Skudef 文件**（Skudef 名称留空即可） | **Create BIG Files**、**Create Skudef File** |
| 产物 | `RA_1.0.big` 与 `RA_1.0.skudef` | `RA_1.0_Streams.big`、`RA_1.0_Misc.big` 与 `RA_1.0.skudef` |

其余选项保持关闭即可，尤其不要勾选 SDK-X 的「13 建立分包文件」。Mod Studio 通常会记住上次的勾选状态，切换过工程后建议再核对一遍。如果此前构建过同名工程，首次全量构建前可以先执行「01 清理 MOD 暂存文件」（或 `Clear Built Mod`）。

构建完成后，到系统「文档」目录下的 `Red Alert 3/Mods/RA/` 提取产物。将 `.skudef` 与其中列出的所有 BIG 文件放在同一目录，再通过支持 RA3E 的客户端启动。如果直接用原版入口启动，游戏会弹出[客户端版本提示](testing.md#无法启动或进不了主菜单)。

SDK 默认按工程目录名与版本号组合命名产物。如果想生成 `RA3E_1.0.skudef`，只需把源码放在 `Mods/RA3E/`，在列表中选中 `RA3E` 并填写版本号 `1.0`，输出便会落在 `Red Alert 3/Mods/RA3E/`。

### 改版本要求或文字

按所用工具链打开对应目录：SDK-X 工程为 `Additional/Data/`，Bibber 扩展工程为 `Misc/Data/`。

| 想修改什么 | 操作方式 |
| --- | --- |
| 地图脚本读取的模组版本 | 在 [Scripts/RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 的 `defines` 中更新 `RA3E_VERSION`（当前为 `"1.0"`）。发布时请与构建版本号保持同步（两处需分别维护）。开发其他模组时，请换成自有标识名（例如 `MYMOD_VERSION`），避免地图误判为 RA3E。 |
| 最低日冕 DLL 兼容版本 | 在同一文件的 `defines` 中修改 `REQUIRED_CORONA_LAUNCHER_VERSION`，保留双引号与点分数字格式。`CORONA_LAUNCHER_VERSION` 由客户端动态上报，切勿自行填写。 |
| 扩展页标题、选项与其他模组词条 | 用支持 UTF-8 的编辑器打开 [mod.str](../Additional/Data/mod.str)。例如将 `RULE:Enhance?chinese_s` 下引号里的「扩展」改成你的文案。默认英文、`?chinese_s` 简体与 `?chinese_t` 繁体需分别维护，保存为 UTF-8 无 BOM 并保留文件末尾换行。 |
| 版本提示弹窗的正文、网址或按钮布局 | 为保证缺少客户端时依然能正常显示，这些内容直接内置在菜单资源中，需要修改时再参考[菜单编辑指南](../UI/README.md)。 |

改完后沿用上表选项重新点击 **Build Mod** 即可。如果只改动了额外文件，且上次完整构建的暂存目录仍在，也可以仅执行「打包」一行（不要清理暂存目录，SDK-X 下拉框选「不建立数据」）。若删除或重命名过文件，建议先清理暂存再完整构建，以免把旧文件一并打进新包。

调整最低兼容版本只需改 JSON 并重新打包，**无需重编菜单**。提示窗口右下角会分别展示 `min`（模组要求的最低版本）与 `reported`（客户端实际报出的版本）；读不到最低要求时显示 `N/A (not supplied)`，未收到客户端上报时显示 `not reported`。

## 用脚本生成独立预览包

本流程适用于 Windows + Python 3.10 及以上环境，需要配合兼容的 RA3 MOD SDK-X，并预先备好游戏与 SDK 所需的原版基础资源。脚本仅依赖 Python 标准库，会自动按当前仓库路径定位源码。

如果仓库已放在 SDK 的 `Mods/RA` 下，在仓库根目录直接执行：

```powershell
python tools/build_preview.py
```

若仓库位于其他目录，通过 `--sdk` 指定本机 SDK 路径即可：

```powershell
python tools/build_preview.py --sdk 'D:\Modding\RA3-MODSDK-X'
```

脚本会打印本次生成的独立工作目录，成功构建后其中会包含 `RA_preview.big` 与 `RA_preview.skudef`（请保持两者在同一目录）。整个过程完全隔离：不会启动游戏、不会写入正式安装目录，也不会生成战网发布清单；每次运行都会创建新目录，便于回溯中间文件与构建日志。

运行前请确认 SDK 的 `tools/` 目录下具备 `BinaryAssetBuilder`、`HashFix`、`ModAssetResolver`、`LoDStreamBuilder` 与 `MakeBig`，且 `Schemas`、`SageXml`、`Art` 及配套依赖完整。预览脚本会读取 SDK 根目录的 `static.xml`、`global.xml`、`audio.xml` 以及 `builtmods-quantum/sagexml/` 下的同名 manifest；如提示缺少文件，请先检查 SDK 版本与基础数据编译状态。Mod Studio 生成的 `mod.babproj` 仅绑定本机路径，预览脚本不会读取它。

| 源码位置 | 编译产物与排查日志 |
| --- | --- |
| [Data/Mod.xml](../Data/Mod.xml)、`Data/` 下引用与 `ART/` | 生成 `Data/mod`、`mod_l`、`mod_m` 三档细节流；编译日志见 `01-main.log`，依赖解析见 `main-resolve.log`。 |
| [Data/additionalmaps/MapMetaData_Mod.xml](../Data/additionalmaps/MapMetaData_Mod.xml) | 生成 `Data/additionalmaps/MapMetaData_Mod` 流，涵盖镜头、对战规则与画质设置；排查看 `02-maps.log` 与 `maps-resolve.log`。 |
| [Additional/Data](../Additional/Data) | 直接打包进 BIG 的 `Data/`，包含 Lua 脚本、两份 JSON 配置、增量词表、预编译 APT、启动提示字体及其许可文件；改动 APT 编辑源后需另行重建对应界面流。 |
| [UI](../UI/README.md) | 界面编辑源；默认构建直接沿用 `Additional/` 下的预编译资源，编辑源本身不进入 BIG。 |
| `docs/` 与 `tools/` | 文档与辅助工具，不进入 BIG。 |

预览脚本会自动校验外部工具的退出码以及两份解析日志。编译阶段 BAB 可能会先打印原版外部引用的常规警告，重点需确认两份解析日志末尾均为 `Dangling assets remaining: 0`，新增警告则要逐条核查。若使用自维护的 SDK 分支，可按实际目录结构、日志格式与打包规则微调脚本。

## 用不同的 SDK 打包

RA3E 将源码分为三层：`Data/` 与 `ART/` 存放待编译的 XML 与美术资源，[Additional/](../Additional/) 存放直接装入 BIG 的运行文件，[UI/](../UI/README.md) 单独保存菜单编辑源。沿用预编译菜单时，不需要 Flash、SWF 转换器或 AptUI 编译步骤。

切换到其他 SDK 时，核心原则只有一个：把 `Additional/` 中的文件放入该 SDK 对应的额外文件目录，确保打包后在 BIG 内的路径仍从 `Data/` 开始（例如 `Additional/Data/mod.str` 与 `Misc/Data/mod.str` 打包后都对应 `Data/mod.str`）。如需合入已有模组，请先手动合并同名的配置、词条、脚本与菜单入口。

| 工具链 | 额外文件目录 | 打包机制与注意点 |
| --- | --- | --- |
| [RA3 MOD SDK-X](https://bbs.ra2diy.com/forum.php?mod=viewthread&tid=12824)（本项目采用） | 模组的 `Additional/` | 勾选「10.复制额外文件」。该步骤在「03.建立AptUI」之后执行，会用额外文件覆盖构建目录中的同名文件并一并打包。 |
| [Bibber 的 RA3 Mod SDK Expansion](https://bibber.eu/downloads/ra3-mod-sdk-expansion/) | 模组的 `Misc/` | 第 9 步 `Create BIG Files` 会把编译流与额外文件分别打成 `_Streams.big` 和 `_Misc.big`；第 10 步生成的 `.skudef` 应包含两条 `add-big`，分发时两个 BIG 缺一不可。 |
| [RustModStudio](https://github.com/rxzz0/RustModStudio/blob/f1c2601c4924ccc356f6ae6c2af53d18242a8523/src/build.rs#L589-L665) | 模组的 `Misc/` | [打包程序](https://github.com/rxzz0/BinaryAssetBuilder-Red-Alert-3/blob/8f1b224c18b1a4dab0729ff263b8701790aa754f/src/big.rs#L47-L97)从 `Misc/` 根收集文件，同样需要生成、分发并挂载两个 BIG。 |
| [EA SDK v3](https://www.cnclabs.com/downloads/details/1513/) 原始脚本 | 编译后的模组暂存目录 | 默认脚本只额外复制 STR 与着色器。需在编译完成后、运行 `Make Big File` 前，将额外文件合入暂存目录根目录，或在自定义构建脚本中补上这一步。 |

按安装说明，Bibber 扩展依赖 EA SDK v3 与 SDK WorldBuilder 1.12，并会替换 EA 原生的 `DefaultScript.cs`。如果使用其他发行版工具链，可在构建脚本中搜索 `ModAdditionalFilesPath` 与 `MakeBig`，确认传给 `-f` 的实际打包目录。上述表格仅说明额外文件的安放规则，主数据流、地图元数据、SDK 基础资源及编译器选项仍须按对应工具链正常配置。

### 只让 SDK 重编选中的菜单

如果只修改了扩展页等局部菜单，可以在保留 `Additional/` 的仓库根目录运行 [export_mod.py](../tools/export_mod.py)。它会在 `.work/` 下导出独立工程，让目标 SDK 只重编指定菜单（下例按 `Misc/` 导出，SDK-X 请将参数换为 `--extras Additional`）：

```powershell
python tools/export_mod.py --extras Misc --compile-ui CoronaUIMain
```

`--compile-ui` 后可按空格指定 `CoronaUIMain`、`CoronaMainMenuOverlay`、`PerformanceStatistics`、`feg_m_main_cor` 中的一个或多个。导出脚本会把对应组的[入口 XML 与同名目录](../UI/aptui/)放入 `Data/aptui/`，同时从导出副本的额外文件中剔除编译器将重新生成的同名产物；随后在目标 SDK 中开启「建立 AptUI」（`Build AptUI`）即可。注意导出工具读取的是现有 APT，如果改过 FLA 或 AS，请先[发布 SWF 并转换为 APT](../UI/README.md#从-flash-开始)。

手工整理目录时也请遵守同一条铁律：每组菜单的 `.manifest`、`.bin`、`.imp`、`.relo` 及编译器自动生成的同名 `.version`，只应从一处进入打包；同时**务必在额外文件中保留 [feg_m_main.version](../Additional/Data/aptui/feg_m_main.version)**——它是原版前端切换到 `_cor` 入口的关键，与编译器生成的 `feg_m_main_cor.version` 互不冲突，原理详见[两个版本文件各做什么](../UI/README.md#两个版本文件各做什么)。

在预编译菜单与自编译菜单之间切换时，记得先检查上次残留的构建目录和同版本旧包。用工具打开本次 `.skudef` 挂载的所有 BIG，确认路径均从 `Data/` 开始且不存在重复的菜单文件：改完界面却仍显示旧版，优先排查重复文件与旧包；缺少客户端时没弹出版本提示，则重点检查入口选择文件与提示层是否成功加载。

## 单独预览菜单

按[菜单接入指南](../UI/README.md)执行 `python tools/build_ui.py --check`，即可复编所有提供 APT 源文件的界面，并与随包文件逐字节比对。编辑完成后去掉 `--check`，再将脚本打印的 `Output` 目录传给 `python tools/build_preview.py --ui <目录>`，就能在不改动仓库预编译文件的前提下生成局部替换的预览包（多组分别重建时可多次传入 `--ui`）。不带 `--ui` 时，默认构建仍沿用预编译资源。

## 修改原版 XML

RA3E 以原版 1.12 为基线，动手前请先在 SDK 的 `SageXml` 中查阅原版定义。构建脚本按「RA3E 的 `Data/` → SDK 的 `SageXml/`」的顺序解析 `DATA:` 路径。请确保使用与原版资源匹配的 SDK，并将所有改动收敛在模组目录内——直接改写 SDK 原件会影响同一环境下其他模组的编译结果。

| 想修改的内容 | 入口文件 |
| --- | --- |
| 单位、建筑或抛射物 | [盟军](../Data/Allied/Changes.xml)、[苏联](../Data/Soviet/Changes.xml)、[帝国](../Data/Japan/Changes.xml)、[中立建筑](../Data/Neutral/Neutral.xml) |
| 武器、技能与属性修正 | [全局入口](../Data/GlobalData.xml) 及[按 ID 引入的原版模板](../Data/GlobalData/EAPrototypes.xml) |
| 一类对象的通用行为 | [基类](../Data/BaseObjects/)与[共享片段](../Data/Includes/)（修改后需同步核对各阵营入口仍须编入的派生对象） |

例如，想让维和轰炸机刚造好就能攻击，[盟军武器](../Data/GlobalData/Weapon_Allied.xml)只需写下几行增量覆写：

```xml
<WeaponTemplate
    id="AlliedAntiGroundAircraftMissilePodWeapon"
    inheritFrom="AlliedAntiGroundAircraftMissilePodWeapon"
    InstantLoadClipOnActivate="true" />
```

其中的父模板通过 `type="instance"` 从独立文件引入；编译时编译器先展开继承链，再将完整的武器定义写入模组。运行时游戏按资产类型与实例 ID 检索对象——如果只写同名 ID 却省去 `inheritFrom`，其余字段不会自动从游戏本体补齐。此外，父模板引用与修改文件应当分开放置，防止本地文件遮蔽 `DATA:` 下的原件。

- **哪些原版引用不能删**：例如[苏联入口](../Data/Soviet/Soviet.xml)仍从 SDK 编入了一批原版建筑，以便它们继承本地基类的修复。SDK 原件中若使用相对路径，有时会绕过本地基类（参见 [BaseSovietStructure.xml](../Data/BaseObjects/BaseSovietStructure.xml)）。回滚某项改动前，务必先核对派生对象、共享片段与武器引用，再决定能否连同编译入口一起移除。
- **如何保住模块顺序**：带 `id` 的模块通常可以按 ID 局部修改字段，但武器槽、动画状态、模型状态这类有序列表必须格外留意顺序。使用 `xai:joinAction="Replace"` 替换模块时，节点可能被挪到列表末尾；需要严格保序时，可采用 `xai:insertPosition="Top"`，或像本项目一样通过 `xi:include` 将未改动的节点按原顺序接回。更换 SDK 后，建议重点复查选取条件与模块顺序，特别是武器选择、死亡动画以及水陆派生版本。
- **如何精准核对改动**：对比改动前后的主流与两档细节流时，应按资产类型与 ID 逐项检查二进制数据、导入表、重定位与有序引用；单看文件大小或 `InstanceHash` 很容易漏掉继承链引入的隐性变化。同时结合地图元数据、解析日志以及游戏内对应场景做实机确认。

## 上线前的启动端联调

1. **配置启动入口**：在支持 RA3E 的客户端中登记本地测试包，确保能正确加载对应的游戏版本、BIG 与插件。以红警 3 战网 Desktop 的普通模组为例，发行方需在模组清单中显式声明 `Lyi.dll`，客户端才会以 RA3LuaBridge 方式启动（SDK 构建不会自动写入这项依赖）。直接用原版加载器打开预览包只能验证「缺少客户端」提示，无法测试扩展功能。
2. **核对模组配置**：客户端会按自身上报的日冕 DLL 兼容版本下发配套组件。模组端在 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 中声明所需的最低兼容版本；需要 EnhancerCorona 时，将顶层 `loadEnhancerCorona` 设为 `true`，再在 [enhancer/config.json](../Additional/Data/enhancer/config.json) 中开启对应玩法规则。
3. **保留版本检查**：主菜单会自动比对 `REQUIRED_CORONA_LAUNCHER_VERSION` 与客户端上报的 `CORONA_LAUNCHER_VERSION`。复用菜单时请一并保留[入口、版本选择文件与提示层](../UI/README.md#版本检查怎样接入)，无需作者手动逐个检测 DLL；向玩家排障时，请务必索要弹窗右下角整行信息。
4. **实机验证玩法**：进入遭遇战确认两项收入倍率与禁超武选项正常生效，再运行[入门地图动作](lua.md)核实脚本执行环境。

## 将能力接入你自己的模组

动手前先备份原工程，再按需合并配置与同名脚本。推荐先跑通单条地图脚本，再逐步接入扩展界面与对局规则。

- **地图 Lua**：检查宿主插件配置并开启地图隔离环境。地图脚本与对象脚本拥有各自独立的全局作用域，初始化顺序与示例见 [Lua 入门](lua.md)。
- **扩展规则**：改动时需同步核对四处——DLL 配置版本、APT 控件及查询名、本地化词条，以及实际替换用到的对象模板。如需重新放出日冕 PvE 或散矿选项，详见[扩展页维护指南](../tools/RULE-CONTROLS.md)。
- **本地化增补**：RA3E 通过 [mod.str](../Additional/Data/mod.str) 增量补充新词条，不携带覆盖原版的 `gamestrings.csf`。当前共 18 个键（11 个通用数值键 + 7 个文字键），文字键以英文为默认值并附带简繁后缀。需要注意，UTF-8 解码与按语言选词分属两个环节，缺少选词支持时会自动回退到英文；为了让玩家在缺少客户端时也能看懂启动指引，双语提示文本直接保存在菜单 APT 中，原版战役入口则保持游戏默认流程。
- **核对发布清单**：打包发布前，检查 `.skudef` 挂载的所有 BIG，确认最新的 JSON 配置、增量词表、APT 四件套与入口选择文件齐全，并避免把调试地图、示例脚本、自有 SDK 副本或临时缓存打入玩家包。如果面向其他启动客户端分发，还需单独验证组件下发、版本上报与错误提示链路。
