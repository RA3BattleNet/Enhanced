# 把 RA3E 的菜单用到自己的模组里

[项目首页](../README.md) · [按功能选取文件](../docs/modding.md#保留自己的菜单) · [配置参考](../docs/configuration.md) · [预览包构建](../docs/build.md) · [恢复可选规则](../tools/RULE-CONTROLS.md)

想定制遭遇战或联机房间的扩展选项，直接从 [CoronaGameSettingsNewPanel.as](flash/CoronaUIMain/CoronaGameSettingsNewPanel.as) 的 `createTab()` 入手；想保留自有菜单但接入版本检查，重点阅读[版本检查怎样接入](#版本检查怎样接入)；沿用 RA3E 现有界面时，使用仓库里的预编译资源即可。

| 你的需求 | 入口目录 | 所需工具 |
| --- | --- | --- |
| 直接复用现有界面 | [随包预编译文件](../Additional/Data/aptui/) | 无需额外工具，参见[按 SDK 打包](../docs/build.md#用不同的-sdk-打包) |
| 从当前 APT 复编，或微调脚本与弹窗文案 | [APT 源文件](aptui/) | MOD SDK（编辑脚本另需 `ra3apt-cli`） |
| 改动控件、界面布局或 ActionScript 源码 | [Flash 编辑工程](flash/) | 兼容的 Flash 编辑器、SWF 转换器、MOD SDK |

## 直接复用预编译资源

如果沿用 RA3E 菜单，使用下表前四组即可，性能面板按需选择。只想给自有菜单接入版本检查，可以直接跳到[提示层接入](#版本检查怎样接入)。

从 [Additional/Data/aptui](../Additional/Data/aptui/) 复制每组菜单的 `.manifest`、`.bin`、`.imp`、`.relo` 以及配套 `.version` 文件，放进你模组 BIG 的 `Data/aptui/` 目录下。务必原样保留文件名与 `.version` 文件内容，且不要把 FLA、SWF 或 APT 编辑 XML 打进玩家包。

| 资源流名称 | 配套选择文件 | 作用说明 |
| --- | --- | --- |
| `feg_m_main_cor` | `feg_m_main.version` | 将原版前端入口切换到 RA3E 版本，并加载 `CoronaUIMain` |
| `coronauimain` | `CoronaUIMain.version` | 承载扩展规则页、画面切换挂钩与版本检查入口 |
| `coronamainmenuoverlay` | `CoronaMainMenuOverlay.version` | 缺少兼容客户端或版本过低时弹出双语提示与退出按钮 |
| `enhancerapt` | `enhancerApt.version` | 当前 `CoronaUIMain` 仍会请求加载此界面，沿用整套菜单时需一并保留 |
| `performancestatistics` | `PerformanceStatistics.version` | [性能统计面板](flash/PerformanceStatistics/scripts/Script.as)，显示帧率、逻辑与渲染耗时等，默认不启用 |

除 `enhancerApt`（7 行计分板）外，其余四组界面均可直接从 [APT 源文件](aptui/) 复编。

复用扩展页时，按[需要的规则](../docs/modding.md#让房主选择对局规则)配置 EnhancerCorona，并为控件提供[界面文本](../docs/configuration.md#为模组补充游戏文本)。要让地图预置的进攻型超武也无法发射，还需编入[替换模板](../docs/configuration.md#禁用超级武器的实现机制)。

RA3E 把中英文提示直接写在[菜单脚本](flash/CoronaMainMenuOverlay/scripts/CoronaMainMenuOverlay.as#L58)中，退出按钮沿用原版的 `APT:DISCONNECTQUITGAME`。这样即使客户端没有加载，玩家也能看懂提示。沿用这套中文提示时，请带上 [Fonts](../Additional/Data/Fonts/) 中的字体和许可文件。只有提示正文指定了 `RA Menu SC`，其余界面仍按原版规则选字。

### 修改启动提示的中文

当前中文提示使用「原版增强模组（RA3E）」，英文提示使用「Red Alert 3 Enhanced」。配套字库 `RA-Menu-CJK.ttf` 为极简子集，仅收录了两段正文所需的 33 个非 ASCII 字符与 95 个可打印 ASCII 字符，因此只改版本号、英文或网址时通常无需重做字体。如果新增了汉字，请先同步修改[提示层脚本](flash/CoronaMainMenuOverlay/scripts/CoronaMainMenuOverlay.as)中的两条 `_summary.text` 与实际界面文案，再用 [build_menu_font.py](../tools/build_menu_font.py) 从 Noto Sans SC 重新裁剪字库（依赖 Python 与 FontTools，实测版本 4.60.1）：

```powershell
python tools/build_menu_font.py 'C:\Windows\Fonts\NotoSansSC-VF.ttf'
```

为自己的模组重新生成字体时，可以把生成脚本中字体说明（名称记录 10）里的项目名换成自己的。将产出的 TTF 放回 `Additional/Data/Fonts/`，再重编改过的界面。沿用上述提示脚本时请保留字族名 `RA Menu SC`。更改字族名会影响游戏的字体回退顺序，建议同时检查其他界面的中文显示。

## 两个版本文件各做什么

| 文件 | 来源 | 处理方式 |
| --- | --- | --- |
| [feg_m_main.version](../Additional/Data/aptui/feg_m_main.version) | RA3E 的额外文件 | 原版前端按 `feg_m_main` 查找此文件。必须保持内容为 `_cor`（精确 4 个 ASCII 字节，不带换行）。 |
| `feg_m_main_cor.version` | SDK 编译 `feg_m_main_cor.xml` 时按流名自动生成 | 可随编译产物保留，无需改名或删除；但仅有此文件无法让原版入口切到 RA3E 菜单。 |

原版 1.12 的 `feg_m_main.version` 内容是 `.5`，引擎据此加载 `feg_m_main.5.manifest`。RA3E 将内容改为 `_cor`，引擎便会加载 `feg_m_main_cor.manifest`。上述两个文件可以安全共存，这里的后缀仅用于选择界面流，与下文的 DLL 兼容版本无关。

复用预编译界面时，将整组文件放入模组的 `Additional/Data/aptui/`（或 `Misc/Data/aptui/`）。若需由 SDK 重新编译前端入口，请保留 `feg_m_main.version`，同时从额外文件中移出旧的 `feg_m_main_cor` 四件套，详见[用不同的 SDK 打包](../docs/build.md#用不同的-sdk-打包)与[只让 SDK 重编选中的菜单](../docs/build.md#只让-sdk-重编选中的菜单)。

## 版本检查怎样接入

版本检查用到客户端上报的兼容版本和模组声明的最低要求。

- **客户端负责 DLL 配套**：支持该约定的启动客户端负责提供并注入匹配的扩展组件，同时向游戏上报 `CORONA_LAUNCHER_VERSION`。该数值沿用日冕客户端的协议编号，代表 DLL 兼容版本，与战网 Desktop 版本、内容包版本及 Windows 文件属性中的 DLL 版本号彼此独立。
- **模组声明最低要求**　RA3E 的菜单从 [RA3LuaBridge.json](../Additional/Data/Scripts/RA3LuaBridge.json) 读取 `defines.REQUIRED_CORONA_LAUNCHER_VERSION`。请勿在模组中填写 `CORONA_LAUNCHER_VERSION`，否则会覆盖客户端上报的值。`RA3E_VERSION` 只供[地图脚本识别模组](../docs/lua.md#识别模组和判断函数是否可用)。需要 EnhancerCorona 时，用 [`loadEnhancerCorona` 请求加载](../docs/modding.md#什么时候还需要-enhancercorona)，无需逐个检查 DLL。
- **菜单负责拦截与提示**　如果模组依赖这些组件，强烈建议在主菜单检查兼容版本。未检测到客户端或版本过低时，阻止玩家进入游戏，并说明如何启动或更新客户端。提示的语言、布局和文本来源可以自行选择。

RA3E 的预编译菜单按以下顺序完成检查。

1. 原版前端通过[入口选择文件](#两个版本文件各做什么)加载 `feg_m_main_cor.manifest`（流内部沿用 `feg_m_main` 的对象名）。
2. [feg_m_main](aptui/feg_m_main_cor/) 在 `coronaMC` 中调用 `loadMovie("CoronaUIMain.swf")`——这里的 SWF 文件名是引擎索引 APT 资源所用的逻辑名。该入口基于 EA 原版 APT 直接修改，没有对应的 FLA/SWF 工程。
3. [CoronaUIMain.as](flash/CoronaUIMain/CoronaUIMain.as) 在主菜单初始化阶段调用 [MainMenuOverlayLoader.as](flash/CoronaUIMain/MainMenuOverlayLoader.as)，保留原版 `checkForNewPatch` 逻辑并紧接着加载 `CoronaMainMenuOverlay.swf`。RA3E 完整保留原版战役点击流程，不做拦截。
4. [CoronaMainMenuOverlay.as](flash/CoronaMainMenuOverlay/scripts/CoronaMainMenuOverlay.as) 通过 `LanyiRa3LuaGetDefines` 读取要求值与客户端上报值，按 `.` 分段转为数字逐段比较：首个不同的段决定大小，前缀完全一致时再比段数。请严格使用约定的纯数字格式，留意 `3.12.9701` 与 `3.12.9701.0` 因段数不同会被判定为不等。
5. 版本达标时提示层会自动卸载，主菜单照常运行；未检测到上报或版本过低时，显示对应的中英文说明，点击退出按钮触发 `%ExitApplication`。弹窗右下角会同时标出最低要求与客户端上报值；若两者都读不到，则显示 `Corona DLL compat: min N/A (not supplied) | not reported`（占位文本不参与数值比较）。日后[提高或调整最低要求](../docs/build.md#改版本要求或文字)时，只需修改 JSON 并重新打包。

**已有自己的主菜单**　可以自行比较上报版本与最低要求，也可以参考 [MainMenuOverlayLoader.as](flash/CoronaUIMain/MainMenuOverlayLoader.as) 的 `enableLauncherVersionCheck`。复用 RA3E 的提示层时，带上 `coronamainmenuoverlay` 组及[中文字体和许可](../Additional/Data/Fonts/)，加载前将 `_root.lanyiTemporaryMainMenuOverlayData` 设为 `"CORONA_LAUNCHER_VERSION"`。记得把[提示中的项目名、客户端名和网址](#修改启动提示的中文)改成自己的。保留自有菜单入口时，跳过 `feg_m_main.version`，直接复制它会切换整个入口。

若启动方式会跳过主菜单，请在启动端完成同样的版本校验。

## 在自有界面中加载局内控件

多建筑共用侧栏、扩展计分板和自定义按钮都要调用 `enhancerApt` 里的控件。先在模组中[启用 EnhancerCorona](../docs/modding.md#什么时候还需要-enhancercorona)，带上 `enhancerapt` 四件套与 `enhancerApt.version`，再参考 [CoronaUIMain.Main](flash/CoronaUIMain/CoronaUIMain.as#L28)，在 `_level0.hud` 已经存在时加载一次。

```actionscript
_level0.hud.createEmptyMovieClip("enhancerAptImpl", 50);
_level0.hud.enhancerAptImpl.loadMovie("enhancerapt.swf");
```

插件按上面的路径查找控件。自有 HUD 已占用深度 50 时请选一个空闲深度，保留实例名。已由 `CoronaUIMain` 加载的项目不用重复创建。若另有自制计分板，先确认两套界面没有占用相同的位置，再用自己的显示逻辑决定何时打开。只想用 `exMessageAppendToMessageArea` 在左下角显示消息，则可以直接用游戏原有的消息区。

## 修改扩展设置页

[CoronaUIMain.fla](flash/CoronaUIMain/CoronaUIMain.fla) 会调用同目录下的 `CoronaUIMain.Main(this)`，请保持以下脚本文件位于同一目录：

| 文件 | 负责内容 |
| --- | --- |
| [CoronaUIMain.as](flash/CoronaUIMain/CoronaUIMain.as) | 决定为哪些界面注入扩展逻辑、何时挂接初始化函数以及何时加载 `enhancerApt` |
| [CoronaGameSettingsNewPanel.as](flash/CoronaUIMain/CoronaGameSettingsNewPanel.as) | 扩展选项卡、收入倍率下拉框、规则复选框、房主权限控制与参与者状态刷新 |
| [MainMenuOverlayLoader.as](flash/CoronaUIMain/MainMenuOverlayLoader.as) | 在主菜单阶段拉起兼容版本提示层 |
| [CoronaNewCampaign.as](flash/CoronaUIMain/CoronaNewCampaign.as) | 从日冕保留的战役章节适配逻辑（复用到自定义战役时，请核对章节与阵营约定） |

例如，想在扩展页中恢复「散矿」开关：在 `createTab()` 里找到注释掉的散矿代码块，去掉首尾两行注释标记，保留「禁用超级武器」在第 2 行，将散矿复选框与文字一并移至第 3 行，再补齐 `RULE:ScatterOreNode` 词条及玩法配置即可。如果恢复「日冕 PvE」，则需将「禁用超级武器」的复选框与文字同步下移至第 3 行。完整的行号对照、查询名、本地化词条与地图接口见[恢复日冕 PvE 和散矿入口](../tools/RULE-CONTROLS.md)。

## 从 APT 复编

以下 PowerShell 命令均在仓库根目录运行，环境需满足 Windows、Python 3.10+ 与已配置好的 RA3 MOD SDK-X。仓库位于 SDK 的 `Mods/RA` 时可省略 `--sdk`；位于其他路径时，请在命令末尾加上 `--sdk 'D:\Modding\RA3-MODSDK-X'`。

```powershell
python tools/build_ui.py --check
```

[build_ui.py](../tools/build_ui.py) 会将 [aptui](aptui/) 下每组菜单的内层 XML、APT、CONST、DAT、几何与贴图复制到隔离目录，依次调用 `BinaryAssetBuilder` 与 `HashFix`（各组的外层 XML 留给 SDK 自身的 AptUI 入口使用）。脚本默认不改写 `Additional/`；传入 `--check` 会将产物与随附预编译文件逐字节比对，确认修改后允许产生差异时去掉 `--check` 即可。注意：通过 SDK 外层 XML 编译时，`.manifest` 中记录的源路径与长度可能与脚本略有不同，需要逐字节校验时请使用本命令。

### 只编辑 APT 脚本或文案

如果只需修改弹窗文案或 ActionScript 字节码、无需改动图形贴图，可以搭配 `ra3apt-cli` 1.0.1 及匹配的 `cc3tools` 直接编辑 APT（下方命令假定 `ra3apt-cli.exe` 已加入 `PATH`，工具需另行准备）：

```powershell
$edit = Join-Path (Get-Location) ('.work/ui-edit-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $edit -Force | Out-Null
ra3apt-cli.exe expand UI/aptui/CoronaUIMain/CoronaUIMain.apt -o "$edit/main.xml"
if ($LASTEXITCODE) { throw 'expand' }

# 手工编辑 main.xml，或者用下面这行恢复两个可选规则控件
node tools/rule-controls.cjs both "$edit/main.xml" "$edit/next.xml"
if ($LASTEXITCODE) { throw 'layout' }
python tools/build_ui.py --only CoronaUIMain --edit "$edit/next.xml"
```

若是手工修改 `main.xml`，跳过 `node` 命令，直接把 `--edit` 指向编辑后的 XML 即可。修改版本提示文案时，将流名与文件名替换为 `CoronaMainMenuOverlay`，在展开的 XML 中搜索 `RA3BattleNet required`、`Update RA3BattleNet` 与 `N/A (not supplied)`，并同步更新两段中英文正文。修改工程名或 `RA3E_VERSION` 不会自动替换弹窗中的模组名称。上例中的布局脚本需要 Node.js 18+；如果 `ra3apt-cli.exe` 不在 `PATH` 中，展开时写完整路径，回编时通过 `--cli` 指定。

`--edit` 支持 `CoronaUIMain`、`CoronaMainMenuOverlay` 和 `PerformanceStatistics`。它只替换 APT 与 CONST，沿用原有 DAT、几何与贴图。若要增删图片、修改几何或变动资源 ID，请准备完整的 APT 目录并通过 `--source` 传入（注意提示层的 12 个 `.ru` 文件、纹理 27 与 DAT 映射必须严格配套）。入口 `feg_m_main` 的 APT 经编辑器往返展开后字节会变化，通常直接编译原文件即可。

## 从 Flash 开始

1. **编辑并发布 SWF**：使用兼容旧版 FLA 与 ActionScript 2.0 的编辑器（原工程基于 Flash MX 2004）打开 [主菜单](flash/CoronaUIMain/CoronaUIMain.fla)、[版本提示](flash/CoronaMainMenuOverlay/CoronaMainMenuOverlay.fla) 或 [性能面板](flash/PerformanceStatistics/PerformanceStatistics.fla) 工程。请保留各工程的脚本目录结构。建议在工程副本中修改 AS 并重新发布 SWF，以免覆盖仓库参考文件。
2. **将 SWF 转为 APT 并编译**：转换阶段可使用 [Jonwil 的 swf2apt](https://github.com/jonwil/swf2apt)。本机 SDK-X 附带的转换器位于 `ARModExtraTools/swf2apt/compiled/eaf2apt.exe`，实测参数为 `<输入.swf> --ra3 --optimize`（不同发行版本请自行核对参数）。运行以下命令可一键串联转换、编译与版本文件生成：
3. **跨 SDK 兼容**：取得完整 APT 文件后，也可以直接交给 EA MOD SDK 或其他兼容 SDK 编译资源流；此时请按目标 SDK 的目录约定组织声明 XML，并核对生成的资源路径与 `.version` 文件名。

```powershell
python tools/build_ui.py --only CoronaUIMain --swf UI/flash/CoronaUIMain/CoronaUIMain.swf
python tools/build_ui.py --only CoronaMainMenuOverlay --swf UI/flash/CoronaMainMenuOverlay/CoronaMainMenuOverlay.swf
python tools/build_ui.py --only PerformanceStatistics --swf UI/flash/PerformanceStatistics/PerformanceStatistics.swf
```

可通过 `--converter` 指定自定义的 `eaf2apt.exe`。转换全程在临时工作目录进行，转换器产出的本机绝对路径与临时文件无需提交，也不要把旧 SWF 直接覆盖写回 [UI/aptui/](aptui/)。

> **关于各层源文件的说明**：如需逐字节复现随包预编译界面，请直接从 [APT 源文件](aptui/) 复编。Flash 工程沿用自 CoronaUI；其中主菜单与版本提示的参考 SWF 是在原有文件上直接调整动作指令而来（提示层时间轴里仍保留日冕战役帧，但不会触发），性能面板则沿用原工程的 SWF。直接从 FLA 重新发布 SWF 可能会改变指令寄存器与资源排列顺序。

## 预览测试与正式发布

`build_ui.py` 每次构建都会打印一个 `Output` 目录。将它传给预览脚本的 `--ui` 参数，即可在不改动仓库预编译文件的前提下打包测试（分别重建多组界面时可多次传入 `--ui`，每组限传一次）：

```powershell
# 将下方路径替换为本次构建打印的实际 Output 目录
python tools/build_preview.py --ui '.work/ui-xxxxxxxx/Additional/Data/aptui'
```

不传 `--ui` 时，日常构建仍直接使用 [Additional/Data/aptui](../Additional/Data/aptui/) 中的预编译版本。确认效果无误准备发布后，再将改动流的四件套与配套 `.version` 成组更新到 `Additional/Data/aptui/`（使用 `Misc/` 的项目同步更新 `Misc/Data/aptui/`），并一并提交更新后的 APT 源文件。

发布前建议逐项核对以下三个验收场景：

| 验收场景 | 预期结果 |
| --- | --- |
| 无客户端上报 | 弹出双语提示，右下角显示 `not reported`（若同时读不到最低要求，显示 `min N/A (not supplied)`）；点击按钮直接退出游戏 |
| 上报版本低于要求 | 弹出更新提示，右下角清晰列出模组最低要求与客户端实报版本 |
| 上报版本满足要求 | 顺利进入主菜单，点击「战役」无日冕警告，遭遇战「扩展」页显示预期控件 |

测试第二种场景时，只需在隔离预览包中临时把最低要求调高到当前客户端版本之上，切记正式包要恢复为功能实际所需的最低值。如果新增或恢复了扩展规则，还需进入实战核对地图脚本、单位替换或经济收益是否符合预期。
