# 恢复日冕 PvE 和散矿入口

[项目首页](../README.md) · [配置参考](../docs/configuration.md) · [本地构建](../docs/build.md)

「日冕扩展模式（CoronaPVE）」用于为特定玩法切换单位或规则，「散矿（LooseOre）」则允许模组启用另一套矿脉、采集单位与 AI。RA3E 未包含这两套玩法的资源，因此在扩展页中默认隐藏了它们的勾选框；沿用默认玩法时无需进行任何操作。

如果你希望在自有模组或自定义地图中启用它们，建议先阅读 [createTab()](../UI/flash/CoronaUIMain/CoronaGameSettingsNewPanel.as) 中的两段注释代码以及 [config.json](../Additional/Data/enhancer/config.json) 里的可选映射说明。检索散矿相关代码时请留意命名差异：界面控件与配置文件中使用 `ScatterOreNode`，而 Lua 查询函数中使用 `LooseOre`。

- **只需在地图脚本中读取开关？** 无需重新编译菜单。插件底层仍完整保留了对应的规则槽位与 Lua 接口，地图脚本直接用 `exIsCoronaPVEEnabled() == 1`、`exIsLooseOreEnable() == 1` 判断即可（注意 Lua 4 中数字 `0` 仍为真值，可用 `== 1` 判断是否开启）。
- **需要让房主在「扩展」页手动勾选？** RA3E 随包的预编译 APT 仅创建了两项收入倍率下拉框与禁超武复选框。你可以借助下方工具在现有版面上恢复其中一项或全部两项；但想让选项真正改变对局表现，还需自行补齐对应的模板替换映射或地图脚本。

[rule-controls.cjs](rule-controls.cjs) 会直接从 `Additional/Data/aptui/coronauimain` 提取脚本输入，以 `CoronaGameSettingsNewPanel.createTab` 中现有的禁超武复选框为蓝本，在局域网警告层与 AI 倍率标签之间重新排布控件，同步调整复选框与文字的行坐标，并完整沿用原有的变量名、查询名、回调与寄存器约定。传入不同的模式参数，即可控制最终显示的选项组合：

| 模式 | `CONTENT_LINE_2_Y` | `CONTENT_LINE_3_Y` | `CONTENT_LINE_4_Y` |
| --- | --- | --- | --- |
| `none` | 禁超武 | | |
| `pve` | 日冕 PvE | 禁超武 | |
| `scatter` | 禁超武 | 散矿 | |
| `both` | 日冕 PvE | 禁超武 | 散矿 |

## 从编辑源恢复

如果你维护了 Flash 工程，可以直接在 [CoronaGameSettingsNewPanel.as](../UI/flash/CoronaUIMain/CoronaGameSettingsNewPanel.as) 的 `createTab()` 中取消对应代码块两侧的注释，按上表调整复选框与标签所在的行常量，再重新发布 SWF。

也可以直接基于仓库里的[当前 APT](../UI/aptui/CoronaUIMain/) 运行下文布局脚本。需要注意一个小差异：当前随附 APT 的 `createTab` 分配了 9 个寄存器，而由参考 SWF 重新转换的 APT 为 8 个；布局工具会自动为散矿所需的 `r8` 预留槽位。若你此前手工改过界面结构导致锚点变化，工具会直接报错并提示人工核对。

## 先核对规则配置与词条

恢复界面控件前，请先确认后端的规则配置、查询名与本地化键均已就位：

| 入口 | EnhancerCorona 配置映射或地图查询接口 | 需补充的词条键 |
| --- | --- | --- |
| 日冕 PvE | 对象映射 `CoronaPVEReplaceObject`，或地图脚本查询 `exIsCoronaPVEEnabled()` | `RULE:CoronaPVE` |
| 散矿 | 按玩法补充 `ScatterOreNodeReplaceObject`、`ScatterOreAIReplace`，或地图脚本查询 `exIsLooseOreEnable()` | `RULE:ScatterOreNode` |

两个复选框对应的底层查询名分别为 `Enhancer#Query#CoronaPVECheckBox` 和 `Enhancer#Query#ScatterOreNodeCheckBox`。请确认目标插件版本支持这两项查询，并在 `Additional/Data/enhancer/config.json` 中补齐所需映射。同时留意地图任务目标 ID 对开关的影响：在本版插件中，`ForceCoronaPVE=1` 与 `ForceLooseOre 1` 可分别强制开启对应规则（注意后者以空格分隔而非等号），详见[地图脚本能读到什么](../docs/configuration.md#地图脚本能读到什么)。

### 补充界面词条

给恢复的选项补上相应的界面文本，可以沿用模组[已有的本地化方案](../docs/configuration.md#为模组补充游戏文本)。下面以 RA3E 的 [mod.str](../Additional/Data/mod.str) 为例，默认文字用英文，另附简繁中文译文。按需选取要显示的选项和语言，追加到文件中时保留原来的 UTF-8 无 BOM 编码和末尾换行。

```text
RULE:CoronaPVE
    "Corona PvE"
END
RULE:CoronaPVE?chinese_s
    "日冕 PvE"
END
RULE:CoronaPVE?chinese_t
    "日冕 PvE"
END

RULE:ScatterOreNode
    "Scattered ore"
END
RULE:ScatterOreNode?chinese_s
    "散矿"
END
RULE:ScatterOreNode?chinese_t
    "散礦"
END
```

## 方式一：基于当前 APT 快速重建（推荐）

参照[只编辑 APT 脚本或文案](../UI/README.md#只编辑-apt-脚本或文案)展开主界面 XML，并将示例命令中的 `both` 替换为上表所需的模式。接着运行 `python tools/build_ui.py --only CoronaUIMain --edit <改后的 XML>`，脚本会自动保留原 DAT 并编译整组资源流。预览验证时，将打印出的输出目录传给 `python tools/build_preview.py --ui`，无需覆盖仓库里的预编译文件。

## 方式二：从预编译流提取并手工重建

本流程需要 Node.js 18+、`ra3apt-cli` 1.0.1，以及 RA3 MOD SDK 的 `BinaryAssetBuilder` 与 `HashFix`（使用默认展开语法）。以下 PowerShell 命令均在 RA3E 仓库根目录执行：先将 `ra3apt-cli.exe` 所在目录加入当前终端的 `PATH`，再把 `$sdk` 调整为本机 SDK 路径。脚本每次都会新建独立工作目录，完整保留原包与中间文件，方便随时对比或回退：

```powershell
$tool = '.\tools\rule-controls.cjs'
$sdk = (Resolve-Path '..\..').Path  # 仓库位于 SDK 的 Mods\RA 时
$mode = 'both'
$work = Join-Path (Get-Location) ('.work\rules-' + [guid]::NewGuid().ToString('N'))
$base = Join-Path $work 'base'
$next = Join-Path $work 'next'
$out = Join-Path $work 'output'

node $tool unpack .\Additional\Data\aptui $base
if ($LASTEXITCODE) { throw 'unpack' }
ra3apt-cli.exe expand "$base\CoronaUIMain.apt" -o "$base\edit.xml"
if ($LASTEXITCODE) { throw 'expand' }
node $tool $mode "$base\edit.xml" "$next\edit.xml"
if ($LASTEXITCODE) { throw 'layout' }
ra3apt-cli.exe build "$next\edit.xml" -o "$next\CoronaUIMain.apt"
if ($LASTEXITCODE) { throw 'build' }
Copy-Item -LiteralPath "$base\CoronaUIMain.dat" -Destination "$next\CoronaUIMain.dat"
ra3apt-cli.exe expand "$next\CoronaUIMain.apt" -o "$next\recheck.xml"
if ($LASTEXITCODE) { throw 'recheck' }
if ((Get-Content "$next\edit.xml" -Raw) -cne (Get-Content "$next\recheck.xml" -Raw)) {
    throw 'Check the APT round trip'
}
```

该资源流仅包含 `.apt`、`.const` 与 `.dat` 三项，构建时会保留提取出的原 DAT，且工具默认拒绝覆盖已有输出文件。若报区域结构不匹配，请优先检查 `createTab` 的寄存器分配与定位锚点是否已被手动改动过，切勿直接套用其他版本的完整菜单覆盖。

随后可将前端资源编译到独立输出目录（执行前请确认本机 SDK 工具路径与依赖完整，也可在独立配置的 SDK 副本中运行）：

```powershell
New-Item -ItemType Directory -Path $out | Out-Null
Push-Location $next
try {
    & "$sdk\tools\BinaryAssetBuilder.exe" "$next\CoronaUIMain.xml" `
        "/od:$out" "/iod:$out" '/csc:false' '/ls:true' '/osh:false' '/pc:true' `
        '/res:true' '/slowclean:true' '/ss:true' "/sp:$sdk\Schemas\xsd\CnC3Types.xsd" `
        "/data:$next;$sdk\SageXml" "/art:$next;$sdk\Art" "/audio:$next"
    if ($LASTEXITCODE) { throw 'BinaryAssetBuilder' }
    & "$sdk\tools\HashFix.exe" "$out\coronauimain.manifest"
    if ($LASTEXITCODE) { throw 'HashFix' }
} finally {
    Pop-Location
}
node $tool unpack $out "$work\verify"
if ($LASTEXITCODE) { throw 'verify' }
foreach ($ext in 'apt', 'const', 'dat') {
    $from = Get-FileHash "$next\CoronaUIMain.$ext"
    $to = Get-FileHash "$work\verify\CoronaUIMain.$ext"
    if ($from.Hash -ne $to.Hash) { throw "Payload mismatch in $ext" }
}
```

## 验证与集成

在[测试地图](../docs/lua.md#在地图中显示第一条消息)中添加一条延时、仅执行一次的消息动作，即可检查房主勾选选项后在局内实际读到的状态值：

```text
#!ra3luabridge if exMessageAppendToMessageArea and exIsCoronaPVEEnabled and exIsLooseOreEnable then exMessageAppendToMessageArea("PvE=" .. exIsCoronaPVEEnabled() .. " Ore=" .. exIsLooseOreEnable()) end
```

两项均关闭时，预期输出 `PvE=0 Ore=0`。测试时建议每次只切换一项，选用不含强制规则任务目标的地图，并同步检查对应的单位替换或地图脚本效果：

1. **比对展开差异**：对照 `base/edit.xml` 与 `next/edit.xml`，确认改动严格限定在上述复选框与标签范围内——禁超武、两项收入倍率、版本提示、战役入口及其他菜单脚本均应保持不变。对展开文件执行 `none` 模式即可随时恢复 RA3E 默认布局。
2. **打包预览**：补齐选项文字后，若走手工重建流程，将 `Additional/Data/aptui/CoronaUIMain.version` 复制到本次 `$out` 目录，与 `coronauimain.bin`、`.manifest`、`.imp`、`.relo` 放在一起，再执行 `python tools/build_preview.py --ui "$out"` 即可隔离测试（仓库内的预编译版不受影响）。使用其他工具链时，请参照[用不同的 SDK 打包](../docs/build.md#用不同的-sdk-打包)更新该组文件。
3. **全场景实测**：在遭遇战与联机房间中核对标签文字、行距排版、房主权限及客机刷新；使用带对应配置或脚本的地图验证开关前后的实际变化，并回归测试读档、录像回放、禁超武与收入倍率。联机对局时，务必保证各端使用版本一致的插件、界面资源与规则配置。
