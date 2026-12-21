# Red Alert 3 Enhanced

原版增强模组（RA3E）以《命令与征服：红色警戒 3》原版 1.12 为基础，完整保留三大阵营的单位设定与科技路线，同时引入日冕团队打造的引擎修复与地图 Lua 扩展——既让玩家在遭遇战中自由定制对局规则，也让地图与模组作者能围绕熟悉的单位设计全新玩法。

## 开始游戏

请通过支持 RA3E 的客户端启动游戏。使用红警 3 战网（RA3BattleNet）时，先确认当前版本已提供对应入口；自行构建的测试包可参照[启动端联调指南](docs/build.md#上线前的启动端联调)在客户端中登记。

- **重温原版剧情**：从主菜单直接进入「战役」，即可照常游玩原版三大阵营战役。
- **自定义遭遇战**：在「遭遇战」的「扩展」页中，可以分别调整玩家与 AI 的收入倍率，或勾选禁用超级武器。

如果想在常规经济下挑战资源更充裕的电脑，可以保持玩家收入 1 倍，单独把简单 AI 的收入调至 2 倍；想沿用原版 1.12 的收入规则，选择玩家 1 倍、AI「不指定」即可。游戏会自动记住你上一次的规则设置。

[与原版 1.12 的主要区别](docs/changes.md) · [无法启动或进不了主菜单](docs/testing.md#无法启动或进不了主菜单) · [反馈问题](docs/testing.md#反馈问题)

## 把日冕的技术接入你的模组

日冕团队将部分核心扩展封装为独立 DLL，供其他模组按需复用，RA3E 正是一份完整的接入范例。只要启动客户端提供配套组件，你也可以在自己的项目中按需启用这些能力，同时完整保留自己的单位、界面与玩法规则。

- **RA3LuaBridge**：支持地图作者在地图编辑器中直接编写 Lua 脚本，动态查询并操作单位坐标、生命值等状态；同时支持模组作者将武器事件交给 Lua 回调处理，并按需开启各类引擎底层修复。
- **EnhancerCorona**：提供扩展对局规则、局内消息推送与自定义界面接口。RA3E 借助它实现收入倍率与禁用超级武器功能，自定义地图也可直接读取这些局内规则。

**直接沿用现有能力**：以 RA3E 为基础开发自己的模组时，只需保留两份 JSON 配置、预编译界面及配套资源，由提供对应组件的客户端启动，即可直接沿用这些引擎修复与扩展功能（记得将[脚本中的模组标识](docs/build.md#改版本要求或文字)替换为自己的名称）。如果只修改单位数据、脚本或本地化词条，无需重新编译菜单。

**从源码构建**：将本仓库放入 SDK 的 `Mods/RA/` 目录。使用 SDK-X 时直接保留 `Additional/` 即可；使用 Bibber 扩展时，请在工程副本中将其改名为 `Misc/`。随后打开 `EALAModStudio.exe` 选中 `RA`，参照[首次构建指南](docs/build.md#第一次构建)勾选对应步骤，点击 **Build Mod** 即可完成打包。

| 想做什么 | 从哪里开始 |
| --- | --- |
| 迈出第一步：在地图里显示消息并查询单位距离 | [Lua 入门](docs/lua.md) · [练习代码](docs/examples/FirstMap.lua) |
| 按场景查阅完整的 Lua 接口与事件回调 | [函数目录](docs/examples/README.md) · [LuaBridge 示例](docs/examples/Examples.lua) · [Enhancer 手册](docs/examples/EnhancerCorona.lua) |
| 了解两份 DLL 如何协作，按需开关引擎修复 | [LuaBridge 配置](Additional/Data/Scripts/RA3LuaBridge.json) · [Enhancer 配置](Additional/Data/enhancer/config.json) · [配置参考](docs/configuration.md) |
| 为自制单位、AI 或战役添加规则 | [按玩法选用引擎设置](docs/configuration.md#按玩法选用引擎设置) · [推土机施工示例](docs/configuration.md#用推土机建造机场) |
| 复用版本检查提示、定制扩展页或从 Flash 重编界面 | [菜单源码与接入指南](UI/README.md) · [CoronaUIMain](UI/flash/CoronaUIMain/) |
| 为自有玩法重新启用日冕 PvE 或散矿选项 | [界面源码 `createTab()`](UI/flash/CoronaUIMain/CoronaGameSettingsNewPanel.as) · [恢复步骤](tools/RULE-CONTROLS.md) |
| 调整最低兼容版本或修改界面词条 | [修改版本要求或文字](docs/build.md#改版本要求或文字) |
| 生成隔离测试包，或适配其他 MOD SDK | [独立预览包](docs/build.md#用脚本生成独立预览包) · [不同 SDK 的打包方式](docs/build.md#用不同的-sdk-打包) |

> 本仓库不包含游戏本体及启动插件。`docs/` 下的脚本示例仅供查阅，不会随对局自动加载。

## 项目与致谢

RA3E 由 RA3 战网团队与 RAT 红警社区共同牵头，SFT-水晶完成初期制作。项目代码由上述三方及日冕、钢铁帝国、装甲冲击制作组共同提供并获准开源，衷心感谢所有参与开发与测试的朋友。

启动提示所用的 [RA Menu SC](Additional/Data/Fonts/RA-Menu-CJK.ttf) 字体由 Noto Sans SC 常规字重裁剪并更名，遵循 [SIL 开放字体许可证 1.1](Additional/Data/Fonts/OFL.txt)。
