-- EnhancerCorona  Lua 4.0.1 函数与事件手册
-- 211 个 ex 函数  ·  12 个事件回调  ·  以 RA3E 的配置为例
--
-- 用法  全文件为行注释，加载它不会执行示例，也不会覆盖已注册函数。
-- 查找  看下面的主题或按函数全名搜索。搜「§」加两位章节号可直达正文，例如搜 § 再接 07。
-- 复制  单行取「例」后面的代码，多行示例去掉行首的注释标记。示例彼此独立，
--       id、spec、imageData 等参数须按所在章节准备。不要依次执行整份手册。
--
-- 地图  在支持地图 Lua 的模组中，用地编动作调用相应的 ex 函数。入门见 ../lua.md。
-- 模组  在 RA3LuaBridge.json 中启用 loadEnhancerCorona，用 Data/enhancer/config.json 配置功能。
--       要向地图作者开放 Lua，启用 isolatedLuaStateForMapScript。接入指南见 ../modding.md。
--       ex 函数在对象脚本和隔离地图环境注册，动画脚本不在此列。两个环境的全局变量不共享。
--       计分板、弹窗、自定义按钮等需配套的 enhancerApt 已加载。注册并不等于画面上已可操作。
--
-- 签名  整为整数，数可带小数，无符指 32 位无符号整数，串为字符串，表为 Lua table。
--       中括号表示可以省略。多项返回按顺序接收。标有 v3+ 或 v4+ 的函数只在相应
--       Enhancer 配置 version 及以上注册，RA3E 使用 11。v10 起无符参数支持大于 2147483647 的值。
--       加载器上报的兼容版本与此配置字段是两套编号。移植到其他版本时先检查函数是否存在。
--
-- 注意  多数 ex 函数严格检查参数个数和类型。请传数字对象编号，只有明确说明的入口可接收对象表。
--       接收整数的参数会截去小数部分。数组通常按 1 开始。返回 0 的动作不能用来证明操作已成功。
--       Lua 4 中数字 0 也是真值。查询值为 0 或 1 时要写 if value == 1 then ... end。
--       ForPlayer 的界面和镜头调用在本机按玩家脚本名过滤，未匹配时不操作且通常也返回 0。
--       本机画面、鼠标和选择数据因人而异。不要用它们在单端触发创建单位、扣钱、授予科技等操作。
--
-- 主题目录

--   01   第一条消息、日志和局内规则  （6）
--   02   玩家、队伍和编队  （9）
--   03   地编脚本、计数器、标志和路径点  （7）
--   04   单位状态、视野与冷却  （13）
--   05   创建单位、附着和属性修正  （4）
--   06   移动、集结点和辅助建造  （7）
--   07   资源矿的剩余箱数  （5）
--   08   协议和科技栏  （9）
--   09   创建和死亡通知、升级与输入事件  （10）
--   10   地形、粒子、光照和染色  （11）
--   11   镜头位置、方向与插值  （19）
--   12   浮动文字、公告、计分板和弹窗  （21）
--   13   单位头顶的文字与按钮  （12）
--   14   顶部中央的六个按钮  （20）
--   15   自定义按钮与图像的创建  （8）
--   16   更新自定义按钮和图片  （20）
--   17   批量修改控件组与绘制次序  （20）
--   18   自定义屏幕文字  （8）
--   19   运行时纹理与图集区域  （2）
--   20   回调表  （12）
--   21   版本差异、旧名与查阅资料

-- 函数索引    目录用 E 编号，正文标题用 § 编号。搜「函数名(」直接找签名。

-- 01  第一条消息、日志和局内规则
--   E01.01  exMessageAppendToMessageArea   把文字追加到左下方消息区
--   E01.02  exPrintln   把测试消息写入插件日志
--   E01.03  exModeGetCheatMultiplier   查询玩家收入倍率选项
--   E01.04  exModeGetAICheatMultiplier   查询 AI 收入倍率选项
--   E01.05  exIsCoronaPVEEnabled   判断日冕 PvE 扩展模式是否开启
--   E01.06  exIsLooseOreEnable   判断散矿规则是否开启

-- 02  玩家、队伍和编队
--   E02.01  exGetLocalPlayer   取得当前客户端玩家脚本名
--   E02.02  exPlayerGetCurrentMoney   查询当前资金余额
--   E02.03  exPlayerGetProducePower   查询当前供电量
--   E02.04  exPlayerGetConsumePower   查询当前耗电量
--   E02.05  exPlayerGetColor   查询玩家偏好色
--   E02.06  exPlayerGetRelationShip   查询第一位玩家对第二位玩家的关系
--   E02.07  exPlayerGetSelectedObjectIds   读取玩家当前选择的对象 ID
--   E02.08  exPlayerGetFormationTeam   读取玩家指定编队的成员 ID
--   E02.09  exTeamGetMembers   读取地编队伍的成员 ID

-- 03  地编脚本、计数器、标志和路径点
--   E03.01  exCounterGetByName   读取计数器
--   E03.02  exCounterSetByName   修改已有计数器
--   E03.03  exFlagSetByName   设置地图标志
--   E03.04  exEnableWBScript   启用地编脚本
--   E03.05  exDisableWBScript   停用地编脚本
--   E03.06  exWaypointGetPos   查询路径点坐标
--   E03.07  exWaypointSetPos   移动已有路径点

-- 04  单位状态、视野与冷却
--   E04.01  exObjectGetInstanceId   查询对象的模板编号
--   E04.02  exObjectGetCurrentHealth   读取当前生命值
--   E04.03  exObjectGetMaxHealth   读取当前生命上限
--   E04.04  exObjectSetHealth   设置当前生命值
--   E04.05  exObjectGetCurrentSecondaryDamage   读取次级伤害累计量
--   E04.06  exObjectDealSecondaryDamage   向次级伤害跟踪模块施加伤害
--   E04.07  exObjectGetShroudClearingDistance   查询消除战争迷雾的距离
--   E04.08  exObjectSetShroudClearingDistance   写入消除战争迷雾的距离
--   E04.09  exObjectSetVisionRange   写入视野距离
--   E04.10  exObjectSetGeometryMajorRadius   写入几何体主半径
--   E04.11  exObjectSetFixedScale   设置模型缩放
--   E04.12  exObjectGetTemporaryOwnedObjectId   从临时控制技能的施放者查当前目标
--   E04.13  exObjectGetSpecialCountDownFrame   查询指定技能剩余的逻辑帧数

-- 05  创建单位、附着和属性修正
--   E05.01  exCreateObject   按一张参数表创建单位
--   E05.02  exCreateObjects   按多张参数表创建单位
--   E05.03  exObjectAttachToObject   让前一个对象附着到后一个对象
--   E05.04  exAttributeModifierCreate   创建本局可用的属性修正资源

-- 06  移动、集结点和辅助建造
--   E06.01  exObjectMoveTo   下达移动指令
--   E06.02  exObjectAttackMoveTo   下达攻击移动指令
--   E06.03  exObjectGetRallyPointPos   读取生产建筑集结点
--   E06.04  exObjectSetRallyPointPos   设置生产建筑集结点
--   E06.05  exObjectGetCurrentLocomotorSpeed   读取当前移动模块中的速度相关字段
--   E06.06  exObjectSetCurrentLocomotorSpeed   写入当前移动模块中的速度相关字段
--   E06.07  exTruckerContinueBuild   尝试延续施工并在暂停时恢复建造

-- 07  资源矿的剩余箱数
--   E07.01  exTiberiumCrystalObjectGetLeftBoxes   查询矿点剩余箱数
--   E07.02  exTiberiumCrystalGetLeftBoxes   按编号查询矿点剩余箱数
--   E07.03  exTiberiumCrystalObjectGetMaxBoxes   查询矿点最大箱数
--   E07.04  exTiberiumCrystalGetMaxBoxes   按编号查询矿点最大箱数
--   E07.05  exTiberiumCrystalSetLeftBoxes   改写矿点剩余箱数

-- 08  协议和科技栏
--   E08.01  exPlayerTechChangeTechFaction   切换本机玩家的科技商店
--   E08.02  exPlayerTechUnlockBaseTechForPlayer   向指定逻辑玩家授予多阵营基础科技
--   E08.03  exUnlockPlayerGenericRankTech   授予从 2 级到指定级别的通用等级科技
--   E08.04  exAptHidePlayerTechButton   隐藏协议经验面板
--   E08.05  exAptShowPlayerTechButton   恢复协议经验面板
--   E08.06  exAptHideObjectDetailsArea   隐藏侧栏的选中对象详情
--   E08.07  exAptShowObjectDetailsArea   恢复侧栏的选中对象详情
--   E08.08  exHideTopRightUIComponents   请求隐藏右上方界面组件
--   E08.09  exHideTopRightUIComponentsForPlayer   请求隐藏右上方界面组件（指定玩家）

-- 09  创建和死亡通知、升级与输入事件
--   E09.01  exObjectRegisterDieEvent   监听指定模板的死亡
--   E09.02  exObjectUnRegisterDieEvent   停止监听指定模板的死亡
--   E09.03  exObjectRegisterCreateEvent   监听指定模板的创建
--   E09.04  exObjectUnRegisterCreateEvent   停止监听指定模板的创建
--   E09.05  exTogglePlayerGetTechEvent   开关玩家获得科技事件
--   E09.06  exRegisterUpgradeCompleteEvent   按升级模板名监听升级完成
--   E09.07  exRegisterHotKey   按键关联到自定义命令号
--   E09.08  exUnregisterHotKey   按命令号撤销快捷键
--   E09.09  exEnableMousePosEvent   请求发送指定玩家的鼠标位置
--   E09.10  exDisableMousePosEvent   停止请求鼠标位置

-- 10  地形、粒子、光照和染色
--   E10.01  exTerrainGetHeightByPos   查询地形高度
--   E10.02  exTerrainGetTextureNameByPos   查询地形类别名称
--   E10.03  exFXShowFXTemplate   在指定位置播放粒子模板
--   E10.04  exFXShowFXList   在指定位置播放 FXList
--   E10.05  exLightSetMainLightColor   设置地形主光颜色
--   E10.06  exLightSetMainLightDirection   设置地形主光方向
--   E10.07  exLightSetAccent1Color   设置地形第一辅助光颜色
--   E10.08  exLightSetAccent1Direction   设置地形第一辅助光方向
--   E10.09  exLightSetAccent2Color   设置地形第二辅助光颜色
--   E10.10  exLightSetAccent2Direction   设置地形第二辅助光方向
--   E10.11  exObjectTintColor   对单位施加染色效果

-- 11  镜头位置、方向与插值
--   E11.01  exCameraAdjustPos   设置镜头位置
--   E11.02  exCameraAdjustPosForPlayer   设置镜头位置（指定玩家）
--   E11.03  exCameraAdjustPosBy   移动镜头
--   E11.04  exCameraAdjustPosByForPlayer   移动镜头（指定玩家）
--   E11.05  exCameraAdjustRotation   设置镜头水平旋转
--   E11.06  exCameraAdjustRotationForPlayer   设置镜头水平旋转（指定玩家）
--   E11.07  exCameraAdjustRotationBy   给镜头水平旋转加偏移
--   E11.08  exCameraAdjustRotationByForPlayer   给镜头水平旋转加偏移（指定玩家）
--   E11.09  exCameraAdjustPitch   设置镜头俯仰
--   E11.10  exCameraAdjustPitchForPlayer   设置镜头俯仰（指定玩家）
--   E11.11  exCameraAdjustPitchBy   给镜头俯仰加偏移
--   E11.12  exCameraAdjustPitchByForPlayer   给镜头俯仰加偏移（指定玩家）
--   E11.13  exCameraAdjustRoll   设置镜头滚转
--   E11.14  exCameraAdjustRollForPlayer   设置镜头滚转（指定玩家）
--   E11.15  exCameraAdjustRollBy   给镜头滚转加偏移
--   E11.16  exCameraAdjustRollByForPlayer   给镜头滚转加偏移（指定玩家）
--   E11.17  exEnableCameraInterpolate   启用镜头插值
--   E11.18  exSetFollowCameraParam   向指定玩家的镜头缓冲区提交一组参数
--   E11.19  exDisableCameraInterpolate   关闭插值并清空镜头缓冲区

-- 12  浮动文字、公告、计分板和弹窗
--   E12.01  exInfoBoxTopCenterShowForPlayer   向指定本机玩家显示顶部字幕
--   E12.02  exShowFloatingIntAtObject   在单位位置显示有符号整数
--   E12.03  exShowTextAtPos   在世界坐标显示浮动文字
--   E12.04  exShowTextAtPosForPlayer   在世界坐标显示浮动文字（指定玩家）
--   E12.05  exAddTextToPublicBoard   向公共公告板追加文字
--   E12.06  exAddTextToPublicBoardForPlayer   向公共公告板追加文字（指定玩家）
--   E12.07  exSetPublicBoardColor   设置公告板文字颜色
--   E12.08  exScoreBoardSetTitle   更新计分板标题
--   E12.09  exScoreBoardSetTitleForPlayer   更新计分板标题（指定玩家）
--   E12.10  exScoreBoardSetText   更新计分板单元格
--   E12.11  exScoreBoardSetTextForPlayer   更新计分板单元格（指定玩家）
--   E12.12  exScoreBoardSetVisibility   开关计分板
--   E12.13  exScoreBoardSetVisibilityForPlayer   开关计分板（指定玩家）
--   E12.14  exShowCustomBtnChoiceDialog   显示最多七项的选择框
--   E12.15  exShowCustomBtnChoiceDialogForPlayer   显示最多七项的选择框（指定玩家）
--   E12.16  exHideCustomBtnChoiceDialog   隐藏选择框
--   E12.17  exHideCustomBtnChoiceDialogForPlayer   隐藏选择框（指定玩家）
--   E12.18  exShowLongTextDialog   显示长文本对话框
--   E12.19  exShowLongTextDialogForPlayer   显示长文本对话框（指定玩家）
--   E12.20  exHideLongTextDialog   隐藏长文本对话框
--   E12.21  exHideLongTextDialogForPlayer   隐藏长文本对话框（指定玩家）

-- 13  单位头顶的文字与按钮
--   E13.01  exObjectShowTextAtTop   添加头顶文字
--   E13.02  exObjectShowTextAtTopForPlayer   添加头顶文字（指定玩家）
--   E13.03  exObjectUpdateTextAtTop   更新已有头顶文字、偏移和颜色
--   E13.04  exObjectUpdateTextAtTopForPlayer   更新已有头顶文字、偏移和颜色（指定玩家）
--   E13.05  exObjectDeleteTextAtTop   删除头顶文字
--   E13.06  exObjectDeleteTextAtTopForPlayer   删除头顶文字（指定玩家）
--   E13.07  exObjectShowBtnAtTop   添加头顶按钮
--   E13.08  exObjectShowBtnAtTopForPlayer   添加头顶按钮（指定玩家）
--   E13.09  exObjectChangeBtnAtTopVisibility   开关头顶按钮显示
--   E13.10  exObjectChangeBtnAtTopVisibilityForPlayer   开关头顶按钮显示（指定玩家）
--   E13.11  exObjectDeleteBtnAtTop   删除头顶按钮
--   E13.12  exObjectDeleteBtnAtTopForPlayer   删除头顶按钮（指定玩家）

-- 14  顶部中央的六个按钮
--   E14.01  exCenterTopBtnShow   设置顶部按钮图标和说明
--   E14.02  exCenterTopBtnShowForPlayer   设置顶部按钮图标和说明（指定玩家）
--   E14.03  exCenterTopBtnToggleHighLight   设置顶部按钮高亮
--   E14.04  exCenterTopBtnToggleHighLightForPlayer   设置顶部按钮高亮（指定玩家）
--   E14.05  exCenterTopBtnSetTimerOverlayValue   设置顶部按钮倒计时遮罩数值
--   E14.06  exCenterTopBtnSetTimerOverlayValueForPlayer   设置顶部按钮倒计时遮罩数值（指定玩家）
--   E14.07  exCenterTopBtnSetTimerOverlayVisibility   设置顶部按钮倒计时遮罩可见性
--   E14.08  exCenterTopBtnSetTimerOverlayVisibilityForPlayer   设置顶部按钮倒计时遮罩可见性（指定玩家）
--   E14.09  exCenterTopBtnSetHealthBarValue   设置顶部按钮血条数值
--   E14.10  exCenterTopBtnSetHealthBarValueForPlayer   设置顶部按钮血条数值（指定玩家）
--   E14.11  exCenterTopBtnSetHealthBarVisibility   设置顶部按钮血条可见性
--   E14.12  exCenterTopBtnSetHealthBarVisibilityForPlayer   设置顶部按钮血条可见性（指定玩家）
--   E14.13  exCenterTopBtnSetVisibility   设置顶部按钮可见性
--   E14.14  exCenterTopBtnSetVisibilityForPlayer   设置顶部按钮可见性（指定玩家）
--   E14.15  exCenterTopBtnSetSelected   设置顶部按钮选中状态
--   E14.16  exCenterTopBtnSetSelectedForPlayer   设置顶部按钮选中状态（指定玩家）
--   E14.17  exCenterTopBtnSetEnable   设置顶部按钮启用外观
--   E14.18  exCenterTopBtnSetEnableForPlayer   设置顶部按钮启用外观（指定玩家）
--   E14.19  exCenterTopBtnsChangeVisibility   开关整组顶部按钮
--   E14.20  exCenterTopBtnsChangeVisibilityForPlayer   开关整组顶部按钮（指定玩家）

-- 15  自定义按钮与图像的创建
--   E15.01  exCreateCustomButton   创建一个自定义按钮
--   E15.02  exCreateCustomButtonForPlayer   创建一个自定义按钮（指定玩家）
--   E15.03  exCreateCustomButtons   批量创建自定义按钮
--   E15.04  exCreateCustomButtonsForPlayer   批量创建自定义按钮（指定玩家）
--   E15.05  exCreateCustomImage   创建一个自定义图片
--   E15.06  exCreateCustomImageForPlayer   创建一个自定义图片（指定玩家）
--   E15.07  exCreateCustomImages   批量创建自定义图片
--   E15.08  exCreateCustomImagesForPlayer   批量创建自定义图片（指定玩家）

-- 16  更新自定义按钮和图片
--   E16.01  exCustomBtnToggleHighLight   设置自定义按钮高亮
--   E16.02  exCustomBtnToggleHighLightForPlayer   设置自定义按钮高亮（指定玩家）
--   E16.03  exCustomBtnSetTimerOverlayValue   设置自定义按钮倒计时遮罩数值
--   E16.04  exCustomBtnSetTimerOverlayValueForPlayer   设置自定义按钮倒计时遮罩数值（指定玩家）
--   E16.05  exCustomBtnSetTimerOverlayVisibility   设置自定义按钮倒计时遮罩可见性
--   E16.06  exCustomBtnSetTimerOverlayVisibilityForPlayer   设置自定义按钮倒计时遮罩可见性（指定玩家）
--   E16.07  exCustomBtnSetHealthBarValue   设置自定义按钮血条数值
--   E16.08  exCustomBtnSetHealthBarValueForPlayer   设置自定义按钮血条数值（指定玩家）
--   E16.09  exCustomBtnSetHealthBarVisibility   设置自定义按钮血条可见性
--   E16.10  exCustomBtnSetHealthBarVisibilityForPlayer   设置自定义按钮血条可见性（指定玩家）
--   E16.11  exCustomBtnSetVisibility   设置自定义按钮可见性
--   E16.12  exCustomBtnSetVisibilityForPlayer   设置自定义按钮可见性（指定玩家）
--   E16.13  exCustomBtnSetSelected   设置自定义按钮选中状态
--   E16.14  exCustomBtnSetSelectedForPlayer   设置自定义按钮选中状态（指定玩家）
--   E16.15  exCustomBtnSetEnable   设置自定义按钮启用外观
--   E16.16  exCustomBtnSetEnableForPlayer   设置自定义按钮启用外观（指定玩家）
--   E16.17  exCustomImageSetColor   设置自定义图片颜色
--   E16.18  exCustomImageSetColorForPlayer   设置自定义图片颜色（指定玩家）
--   E16.19  exCustomBtnRemove   删除同一编号的控件
--   E16.20  exCustomBtnRemoveForPlayer   删除同一编号的控件（指定玩家）

-- 17  批量修改控件组与绘制次序
--   E17.01  exCustomBtnGroupToggleHighLight   设置组内按钮高亮
--   E17.02  exCustomBtnGroupToggleHighLightForPlayer   设置组内按钮高亮（指定玩家）
--   E17.03  exCustomBtnGroupSetTimerOverlayValue   设置组内按钮倒计时遮罩数值
--   E17.04  exCustomBtnGroupSetTimerOverlayValueForPlayer   设置组内按钮倒计时遮罩数值（指定玩家）
--   E17.05  exCustomBtnGroupSetTimerOverlayVisibility   设置组内按钮倒计时遮罩可见性
--   E17.06  exCustomBtnGroupSetTimerOverlayVisibilityForPlayer   设置组内按钮倒计时遮罩可见性（指定玩家）
--   E17.07  exCustomBtnGroupSetHealthBarValue   设置组内按钮血条数值
--   E17.08  exCustomBtnGroupSetHealthBarValueForPlayer   设置组内按钮血条数值（指定玩家）
--   E17.09  exCustomBtnGroupSetHealthBarVisibility   设置组内按钮血条可见性
--   E17.10  exCustomBtnGroupSetHealthBarVisibilityForPlayer   设置组内按钮血条可见性（指定玩家）
--   E17.11  exCustomBtnGroupSetVisibility   设置组内按钮可见性
--   E17.12  exCustomBtnGroupSetVisibilityForPlayer   设置组内按钮可见性（指定玩家）
--   E17.13  exCustomBtnGroupSetSelected   设置组内按钮选中状态
--   E17.14  exCustomBtnGroupSetSelectedForPlayer   设置组内按钮选中状态（指定玩家）
--   E17.15  exCustomBtnGroupSetEnable   设置组内按钮启用外观
--   E17.16  exCustomBtnGroupSetEnableForPlayer   设置组内按钮启用外观（指定玩家）
--   E17.17  exCustomImageGroupSetColor   设置组内图片颜色
--   E17.18  exCustomImageGroupSetColorForPlayer   设置组内图片颜色（指定玩家）
--   E17.19  exCustomBtnGroupSortDepthByIndex   按编号整理组内绘制次序
--   E17.20  exCustomBtnGroupSortDepthAboveAnotherGroup   将前一个组放到后一个组上方

-- 18  自定义屏幕文字
--   E18.01  exCreateCustomText   创建文字控件
--   E18.02  exCreateCustomTextForPlayer   创建文字控件（指定玩家）
--   E18.03  exCustomTextUpdateText   更新文字内容
--   E18.04  exCustomTextUpdateTextForPlayer   更新文字内容（指定玩家）
--   E18.05  exCustomTextUpdatePos   设置文字新位置与对齐
--   E18.06  exCustomTextUpdatePosForPlayer   设置文字新位置与对齐（指定玩家）
--   E18.07  exCustomTextUpdateVisibility   设置文字可见性
--   E18.08  exCustomTextUpdateVisibilityForPlayer   设置文字可见性（指定玩家）

-- 19  运行时纹理与图集区域
--   E19.01  exTextureCreateFromBase64   解码图片并创建纹理资源
--   E19.02  exPackedTextureImageCreate   用已有纹理注册图集中的图像

-- 20  回调表
--   E20.01  onUnitCreateEvent
--   E20.02  onUnitDieEvent
--   E20.03  onPlayerGetTechEvent
--   E20.04  onPlayerUpgradeCompleteEvent
--   E20.05  onUserHotKeyEvent
--   E20.06  onUserMousePosEvent
--   E20.07  onUserShortChatMsg
--   E20.08  onUserBtnChoiceDialogEvent
--   E20.09  onUserLongTextDialogEvent
--   E20.10  onUnitTopBtnClickEvent
--   E20.11  onCenterTopBtnClickEvent
--   E20.12  onCustomBtnClickEvent

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §01  第一条消息、日志和局内规则

-- 在地图编辑器脚本中新建 Lua 地图动作，等进入对局、界面可用后运行。使用 RA3LuaBridge 标记举例
-- #!ra3luabridge if exMessageAppendToMessageArea then exMessageAppendToMessageArea("Enhancer ready") end
--
-- 测试隐藏规则时，先区分局内值和最终效果。RA3E 预编译界面隐藏了两项开关，
-- 保留了 DLL 规则槽与查询接口。读取到 1 并不会凭空增加日冕单位或改造矿场。
-- 如需恢复勾选框、词条和替换表，请参阅 tools/RULE-CONTROLS.md、docs/configuration.md。

-- §01.01  把文字追加到左下方消息区
--   exMessageAppendToMessageArea(msg·串)  →  0
--   参数是要显示的字符串。要显示词条，可先用 RA3LuaBridge 的 TextTranslate 取译文。
--   例  exMessageAppendToMessageArea("Reinforcements ready")

-- §01.02  把测试消息写入插件日志
--   exPrintln(str·串)  →  0
--   频繁回调中请少记日志，避免逐帧刷屏。
--   例  exPrintln("Wave 2 started")

-- §01.03  查询玩家收入倍率选项
--   exModeGetCheatMultiplier()  →  数，读不到时 1
--   这是选项的原始数值。要验证一笔收入，比较入账前后的实际余额。
--   例  local humanRate = exModeGetCheatMultiplier()

-- §01.04  查询 AI 收入倍率选项
--   exModeGetAICheatMultiplier()  →  数，未指定或读不到时 -1
--   先检查是否大于 0。-1 代表未指定，不要直接当作乘数。
--   例  local aiRate = exModeGetAICheatMultiplier()

-- §01.05  判断日冕 PvE 扩展模式是否开启
--   exIsCoronaPVEEnabled()  →  1 开，0 关
--   任务目标 ID 恰为 ForceCoronaPVE=1 时也可能开启。读的是局内状态。
--   例  local pve = exIsCoronaPVEEnabled()

-- §01.06  判断散矿规则是否开启
--   exIsLooseOreEnable()  →  1 开，0 关
--   注意名称以 Enable 结尾。任务目标扫描器取 ForceLooseOre 后的文本并去掉两端空白。
--   按本版解析逻辑，ForceLooseOre 1 开启，ForceLooseOre=1 的后缀是 =1，反而关闭。详见配置说明。
--   例  local loose = exIsLooseOreEnable()


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §02  玩家、队伍和编队

-- playerName 是地编脚本名，如 "Player_1"。teamName 是队伍名，如 "Player_1/teamPlayer_1"。
-- 区别玩家编队和地编队伍。查询表与数量时，用 local ids, n = ... 一次接收两个返回值。
-- 本机玩家和选择数据宜用于显示。联机与回放中不要据本地界面状态直接改变游戏逻辑。

-- §02.01  取得当前客户端玩家脚本名
--   exGetLocalPlayer()  →  串，找不到时为空串
--   旁观、回放、初始化期间不应假设它等于特定玩家。
--   例  local localName = exGetLocalPlayer()

-- §02.02  查询当前资金余额
--   exPlayerGetCurrentMoney(playerName·串)  →  整，找不到玩家时也返回 0
--   例  local money = exPlayerGetCurrentMoney("Player_1")

-- §02.03  查询当前供电量
--   exPlayerGetProducePower(playerName·串)  →  整，找不到玩家时也返回 0
--   例  local power = exPlayerGetProducePower("Player_1")

-- §02.04  查询当前耗电量
--   exPlayerGetConsumePower(playerName·串)  →  整，找不到玩家时也返回 0
--   例  local consumed = exPlayerGetConsumePower("Player_1")

-- §02.05  查询玩家偏好色  [v3+]
--   exPlayerGetColor(playerName·串)  →  RGB 表、数量 3
--   按 red、green、blue 顺序，找不到玩家返回三个 -1。
--   例  local rgb, n = exPlayerGetColor("Player_1")

-- §02.06  查询第一位玩家对第二位玩家的关系
--   exPlayerGetRelationShip(playerName1·串, playerName2·串)  →  引擎关系码，找不到任一玩家返回 0
--   函数名中 Ship 首字母大写。区分阵营和当前外交关系，先核实两个玩家名。
--   例  local relation = exPlayerGetRelationShip("Player_1", "Player_2")

-- §02.07  读取玩家当前选择的对象 ID
--   exPlayerGetSelectedObjectIds(playerName·串)  →  升序表、数量，找不到玩家为空表和 0
--   返回顺序与点击顺序无关。
--   例  local ids, n = exPlayerGetSelectedObjectIds("Player_1")

-- §02.08  读取玩家指定编队的成员 ID
--   exPlayerGetFormationTeam(playerName·串, index·整)  →  升序表、数量
--   index 接受 0 至 9。越界、未找到玩家或没有成员时为空表和 0。
--   例  local ids, n = exPlayerGetFormationTeam("Player_1", 1)

-- §02.09  读取地编队伍的成员 ID
--   exTeamGetMembers(teamName·串)  →  升序表、数量
--   找不到队伍或没有成员时为空表和 0。
--   例  local ids, n = exTeamGetMembers("Player_1/teamPlayer_1")


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §03  地编脚本、计数器、标志和路径点

-- 下列示例假定地图已有 WaveCount、GateOpen、SpawnWave 和 RallyA。
-- 脚本名和路径点名要与地图一致。请先查已有路径点，再尝试移动它。

-- §03.01  读取计数器
--   exCounterGetByName(name·串)  →  整，查不到时 -2147483648
--   例  local wave = exCounterGetByName("WaveCount")

-- §03.02  修改已有计数器
--   exCounterSetByName(name·串, value·整)  →  0
--   写入 value 并将其内部 flag 清零。查不到时不写。
--   例  exCounterSetByName("WaveCount", 2)

-- §03.03  设置地图标志  [v4+]
--   exFlagSetByName(name·串, value·整)  →  0
--   value 为 0 时关闭，非零时开启。
--   例  exFlagSetByName("GateOpen", 1)

-- §03.04  启用地编脚本  [v3+]
--   exEnableWBScript(scriptName·串)  →  0
--   只是启用，后续是否执行仍看脚本条件。
--   例  exEnableWBScript("SpawnWave")

-- §03.05  停用地编脚本  [v3+]
--   exDisableWBScript(scriptName·串)  →  0
--   例  exDisableWBScript("SpawnWave")

-- §03.06  查询路径点坐标
--   exWaypointGetPos(name·串)  →  XYZ 整数表、数量 3
--   坐标截为整数，找不到时三个分量均为 -1。
--   例  local pos, n = exWaypointGetPos("RallyA")

-- §03.07  移动已有路径点  [v3+]
--   exWaypointSetPos(name·串, x·整, y·整, z·整)  →  0
--   调用前确认路径点存在。该函数没有检查空路径点。
--   例  exWaypointSetPos("RallyA", 600, 800, 0)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §04  单位状态、视野与冷却

-- 先用 RA3LuaBridge 函数取得地编对象的本局数字编号。示例用地编名称 ProbeA。
-- local unit = GetObjectByScriptName("ProbeA")
-- if unit and ObjectIsAlive(unit) then
--     local id = ObjectGetId(unit)
--     local hp = exObjectGetCurrentHealth(id)
--     if hp >= 0 then exMessageAppendToMessageArea("HP " .. hp) end
-- end
-- 本节以下样例的 id 均在上面 if 的范围内使用。shieldId 还须指向带防暴盾技能的维和步兵。
-- 涉及位置、几何及视野的修改，宜等创建等回调结束后再做，避免与初始化相互覆盖。

-- §04.01  查询对象的模板编号
--   exObjectGetInstanceId(objectId·整)  →  整，找不到对象或模板返回 0
--   同种单位共享这个编号。返回类型为有符号整数，高位为 1 时可能显示为负数。
--   例  local templateId = exObjectGetInstanceId(id)

-- §04.02  读取当前生命值
--   exObjectGetCurrentHealth(objectId·整)  →  数，找不到对象返回 -1
--   仅用于有生命模块的单位或建筑。
--   例  local hp = exObjectGetCurrentHealth(id)

-- §04.03  读取当前生命上限
--   exObjectGetMaxHealth(objectId·整)  →  数，找不到对象返回 -1
--   仅用于有生命模块的单位或建筑。
--   例  local maximum = exObjectGetMaxHealth(id)

-- §04.04  设置当前生命值
--   exObjectSetHealth(objectId·整, value·整)  →  0
--   value 是生命值，不是百分数。找不到对象时不写。
--   例  exObjectSetHealth(id, 80)

-- §04.05  读取次级伤害累计量
--   exObjectGetCurrentSecondaryDamage(objectId·整)  →  整，未找到对象或跟踪模块返回 0
--   例如跟踪冻结伤害的单位。
--   例  local stored = exObjectGetCurrentSecondaryDamage(id)

-- §04.06  向次级伤害跟踪模块施加伤害
--   exObjectDealSecondaryDamage(objectId·整, damage·整)  →  0
--   缺少跟踪模块时无效果，不能用它代替普通武器伤害。
--   例  exObjectDealSecondaryDamage(id, 10)

-- §04.07  查询消除战争迷雾的距离
--   exObjectGetShroudClearingDistance(objectId·整)  →  数，找不到对象返回 -1
--   例  local distance = exObjectGetShroudClearingDistance(id)

-- §04.08  写入消除战争迷雾的距离  [v4+]
--   exObjectSetShroudClearingDistance(objectId·整, distance·整)  →  写入 1，距离非正或对象不存在 -1
--   只写该字段，其他视野或迷雾参数需单独处理。
--   例  local result = exObjectSetShroudClearingDistance(id, 300)

-- §04.09  写入视野距离  [v4+]
--   exObjectSetVisionRange(objectId·整, distance·整)  →  写入 1，距离非正或对象不存在 -1
--   只写该字段，其他视野或迷雾参数需单独处理。
--   例  local result = exObjectSetVisionRange(id, 300)

-- §04.10  写入几何体主半径  [v4+]
--   exObjectSetGeometryMajorRadius(objectId·整, distance·整)  →  写入 1，距离非正或对象不存在 -1
--   只写主半径。不要假定会同时缩放模型或重建寻路网格。
--   例  local result = exObjectSetGeometryMajorRadius(id, 20)

-- §04.11  设置模型缩放
--   exObjectSetFixedScale(objectId·整, scale·数)  →  写入 1，缩放非正、未找到对象或显示组件时 -1
--   1 表示原始比例。只作用于 drawable。
--   例  local result = exObjectSetFixedScale(id, 1.25)

-- §04.12  从临时控制技能的施放者查当前目标  [v4+]
--   exObjectGetTemporaryOwnedObjectId(objectId·整)  →  目标对象编号，无可用目标时 0
--   需要 TemporaryOwnerSpecialPower 模块。
--   例  local targetId = exObjectGetTemporaryOwnedObjectId(id)

-- §04.13  查询指定技能剩余的逻辑帧数
--   exObjectGetSpecialCountDownFrame(objectId·整, specialPowerName·串)  →  整，冷却完成为 0，对象或技能资源不存在为 -1
--   只查询该单位确实挂有的技能。仅全局存在该模板仍不足以保证能安全调用。
--   例  local frames = exObjectGetSpecialCountDownFrame(shieldId, "SpecialPower_ToggleRiotShield")


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §05  创建单位、附着和属性修正

-- 建造可视单位时，先确认队伍和对象模板存在。这里让 prototype 指向地编预置的普通作战单位。
-- ObjectType（数字模板实例 ID）和 TeamName（队伍脚本名）都必须填写。示例从地图取模板
-- local prototype = GetObjectByScriptName("ProbeA")
-- if prototype and ObjectIsAlive(prototype) then
--     local kind = ObjectGetInstanceId(prototype)
--     if kind < 0 then kind = kind + 4294967296 end
--     local spec = {ObjectType = kind, TeamName = "Player_1/teamPlayer_1",
--                   Position = {X = 600, Y = 800, Z = 0}, Angle = 90, Scale = 1}
--     local spawned, err = exCreateObject(spec)
--     if spawned and spawned > 0 then exPrintln("Created " .. spawned) end
-- end
--
-- 参数表的其他字段可选。Position 的大写 X、Y、Z 缺省为 0，Angle 用角度，默认 0。
-- Health 写正整数生命值，Scale 为正数时写模型比例（默认 1），Stance 是游戏姿态名，
-- ObjectStatus 是状态名称的列表。对象须具备所用模块。先选能正确放置的坐标。
-- 下列 spec 与 spec2 为不同位置的创建表。attachmentId 是有附着模块的对象，hostId 是目标编号。

-- §05.01  按一张参数表创建单位
--   exCreateObject(spec·表)  →  对象编号，队伍或模板未找到为 0，入参非表返回 nil、错误串
--   返回 0 时不能当作对象继续使用。
--   例  local createdId, err = exCreateObject(spec)

-- §05.02  按多张参数表创建单位
--   exCreateObjects(specs·表)  →  编号表、数量，整体非表返回 nil、错误串
--   按 Lua 表遍历次序处理，跳过非表项，创建失败项保留 0。不要依赖键顺序配对结果。
--   例  local ids, n = exCreateObjects({spec, spec2})

-- §05.03  让前一个对象附着到后一个对象
--   exObjectAttachToObject(objectId·整, attachToObjectId·整)  →  0
--   首个对象须有 AttachUpdate，缺少模块或找不到对象时不处理。
--   例  exObjectAttachToObject(attachmentId, hostId)

-- §05.04  创建本局可用的属性修正资源
--   exAttributeModifierCreate(values·表, stackLimit·整)  →  资源名，失败返回 nil、错误串
--   仅创建定义。stackLimit 为正整数，属性名按引擎枚举大写填写，无法识别的键被忽略。
--   数值直接传给引擎，各属性单位分别核实。不要写成 "120%"。类别为 NONE，定义时长为 0。
--   可用 RA3LuaBridge 的 ObjectLoadAttributeModifier(unit, key, 30) 施加给单位，先检查 key 有值。
--   例  local key, err = exAttributeModifierCreate({SPEED = 1.2}, 1)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §06  移动、集结点和辅助建造

-- id 为可移动单位，factoryId 为带生产出口模块的生产建筑。世界坐标须落在可用地图区域。
-- builder 是辅助建造者，site 是施工目标。除 exTruckerContinueBuild 外，以下都传数字编号。

-- §06.01  下达移动指令
--   exObjectMoveTo(objectId·整, x·整, y·整, z·整)  →  正常调用 0，无对象或 AI 模块时 -1
--   坐标取整数。返回 0 不保证最终可到达。
--   例  local result = exObjectMoveTo(id, 600, 800, 0)

-- §06.02  下达攻击移动指令
--   exObjectAttackMoveTo(objectId·整, x·数, y·数, z·数)  →  正常调用 0，无对象或 AI 模块时 -1，非有限坐标 -3
--   请先确认所用客户端版本提供该函数。
--   例  local result = exObjectAttackMoveTo(id, 600, 800, 0)

-- §06.03  读取生产建筑集结点
--   exObjectGetRallyPointPos(objectId·整)  →  XYZ 整数表、数量 3
--   找不到对象时三个分量均为 0。只对确认带生产出口的对象调用。
--   例  local pos, n = exObjectGetRallyPointPos(factoryId)

-- §06.04  设置生产建筑集结点
--   exObjectSetRallyPointPos(objectId·整, x·整, y·整, z·整)  →  0
--   对无效对象编号不处理。
--   例  exObjectSetRallyPointPos(factoryId, 600, 800, 0)

-- §06.05  读取当前移动模块中的速度相关字段
--   exObjectGetCurrentLocomotorSpeed(objectId·整)  →  整，无相应模块时 0
--   原始字段语义仍待核实，读取会截去小数部分。不要用它替代两帧间位移测量。
--   例  local speed = exObjectGetCurrentLocomotorSpeed(id)

-- §06.06  写入当前移动模块中的速度相关字段
--   exObjectSetCurrentLocomotorSpeed(objectId·整, speed·整)  →  0
--   实验性设置。缺少 AI 或 Locomotor 时无作用，该值也可能被引擎覆盖。
--   例  exObjectSetCurrentLocomotorSpeed(id, 20)

-- §06.07  尝试延续施工并在暂停时恢复建造
--   exTruckerContinueBuild(builder·对象或编号, site·对象或编号)  →  1 或 0，建造者无效返回 nil、错误串
--   RA3E 未配置 TruckerAssistStructure，即使函数存在也请勿调用。配置示例见 docs/configuration.md「用推土机建造机场」。
--   显式传入有效的建造者和工地。目标须在名单内、处于 UNPACKING、有展开模块和生产队列，并满足资金检查。
--   成功时续建期限刷新至当前帧加 5。省略工地或工地失效时会改查当前目标，空名单下有崩溃风险。
--   例  local accepted, err = exTruckerContinueBuild(builder, site)  -- 用 accepted == 1 判断，0 在 Lua 4 中也为真。


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §07  资源矿的剩余箱数

-- mineId 为有 TiberiumCrystalObject 模块的矿点编号，mine 为它的对象表。
-- 带 Object 的两个查询对缺少模块的情况做了检查，优先使用。另三个接口只在确定模块存在时调用。

-- §07.01  查询矿点剩余箱数
--   exTiberiumCrystalObjectGetLeftBoxes(mine·对象或编号)  →  数，未找到对象或缺少模块时 nil
--   例  local boxes = exTiberiumCrystalObjectGetLeftBoxes(mine)

-- §07.02  按编号查询矿点剩余箱数
--   exTiberiumCrystalGetLeftBoxes(objectId·整)  →  整，找不到对象时 0
--   此版本不检查矿点模块。
--   例  local boxes = exTiberiumCrystalGetLeftBoxes(mineId)

-- §07.03  查询矿点最大箱数
--   exTiberiumCrystalObjectGetMaxBoxes(mine·对象或编号)  →  数，未找到对象或缺少模块时 nil
--   例  local boxes = exTiberiumCrystalObjectGetMaxBoxes(mine)

-- §07.04  按编号查询矿点最大箱数
--   exTiberiumCrystalGetMaxBoxes(objectId·整)  →  整，找不到对象时 0
--   此版本不检查矿点模块。
--   例  local boxes = exTiberiumCrystalGetMaxBoxes(mineId)

-- §07.05  改写矿点剩余箱数
--   exTiberiumCrystalSetLeftBoxes(objectId·整, boxes·整)  →  已写入 1，非正值或无对象时 0
--   未见自动按最大箱数截断。不可用 0 清空，需先确认模块与范围。
--   例  local result = exTiberiumCrystalSetLeftBoxes(mineId, 20)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §08  协议和科技栏

-- 切换某位玩家在本机看到的面板与向逻辑玩家授予科技是两件事。
-- 授予操作会改变游戏状态，必须在同一逻辑帧、以相同参数在各端执行。

-- §08.01  切换本机玩家的科技商店
--   exPlayerTechChangeTechFaction(playerName·串, factionTech·串)  →  0
--   仅 playerName 匹配本机时生效。可选 PlayerTechStore_Allied、PlayerTechStore_Soviet、
--   PlayerTechStore_Japan 和 PlayerTechStore_Neutral，其他值忽略。
--   例  exPlayerTechChangeTechFaction("Player_1", "PlayerTechStore_Soviet")

-- §08.02  向指定逻辑玩家授予多阵营基础科技
--   exPlayerTechUnlockBaseTechForPlayer(playerName·串)  →  0
--   本项虽以 ForPlayer 结尾，实际会授予科技。会依次查找 PlayerTech_Allied、PlayerTech_Soviet、
--   PlayerTech_Japan 和 PlayerTech_Celestial。RA3E 未配置神州阵营，调用前需核实缺失资产的兼容性。
--   例  exPlayerTechUnlockBaseTechForPlayer("Player_1")

-- §08.03  授予从 2 级到指定级别的通用等级科技  [v3+]
--   exUnlockPlayerGenericRankTech(playerName·串, level·整)  →  0
--   level 取 2 至 10，越界忽略。先确认相应 PlayerTech_Generic_Rank_N 模板齐全。
--   例  exUnlockPlayerGenericRankTech("Player_1", 3)

-- §08.04  隐藏协议经验面板
--   exAptHidePlayerTechButton()  →  0
--   例  exAptHidePlayerTechButton()

-- §08.05  恢复协议经验面板
--   exAptShowPlayerTechButton()  →  0
--   例  exAptShowPlayerTechButton()

-- §08.06  隐藏侧栏的选中对象详情
--   exAptHideObjectDetailsArea()  →  0
--   例  exAptHideObjectDetailsArea()

-- §08.07  恢复侧栏的选中对象详情
--   exAptShowObjectDetailsArea()  →  0
--   例  exAptShowObjectDetailsArea()

-- §08.08  请求隐藏右上方界面组件
--   exHideTopRightUIComponents()  →  1
--   该注册表未提供同名 Show 恢复接口，测试时先在独立对局验证。
--   例  exHideTopRightUIComponents()

-- §08.09  请求隐藏右上方界面组件（指定玩家）
--   exHideTopRightUIComponentsForPlayer(playerName·串)  →  本机匹配 1，否则 0
--   例  exHideTopRightUIComponentsForPlayer("Player_1")


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §09  创建和死亡通知、升级与输入事件

-- 先在隔离地图脚本中定义对应的全局回调，再打开事件。入参是要监听的对象模板名、升级名
-- 或按键代码，不能写成回调函数名。回调签名见文末「回调表」。
-- 下面只统计后续创建的维和步兵，不包括事件开启前已经存在的单位
-- function onUnitCreateEvent(id, kind, owner)
--     if owner == "Player_1" then exPrintln("New unit " .. id) end
-- end
-- exObjectRegisterCreateEvent("AlliedAntiInfantryInfantry")

-- §09.01  监听指定模板的死亡  [v3+]
--   exObjectRegisterDieEvent(name·串)  →  0
--   把模板名加入监听集合，事件回调为 onUnitDieEvent。每局重新注册。
--   例  exObjectRegisterDieEvent("AlliedAntiInfantryInfantry")

-- §09.02  停止监听指定模板的死亡
--   exObjectUnRegisterDieEvent(name·串)  →  0
--   UnRegister 中 R 大写。
--   例  exObjectUnRegisterDieEvent("AlliedAntiInfantryInfantry")

-- §09.03  监听指定模板的创建  [v4+]
--   exObjectRegisterCreateEvent(name·串)  →  0
--   把模板名加入监听集合，事件回调为 onUnitCreateEvent。每局重新注册。
--   例  exObjectRegisterCreateEvent("AlliedAntiInfantryInfantry")

-- §09.04  停止监听指定模板的创建
--   exObjectUnRegisterCreateEvent(name·串)  →  0
--   UnRegister 中 R 大写。
--   例  exObjectUnRegisterCreateEvent("AlliedAntiInfantryInfantry")

-- §09.05  开关玩家获得科技事件
--   exTogglePlayerGetTechEvent(enable·整)  →  0
--   1 开启，其他值关闭，每局初始化时关闭。回调 onPlayerGetTechEvent。
--   例  exTogglePlayerGetTechEvent(1)

-- §09.06  按升级模板名监听升级完成
--   exRegisterUpgradeCompleteEvent(upgradeName·串)  →  0
--   回调 onPlayerUpgradeCompleteEvent。只在实际走到升级完成消息路径时触发，
--   不补发已有升级。没有配套的注销接口，勿假定跨局注册一定清空。
--   例  exRegisterUpgradeCompleteEvent("Upgrade_AlliesFaction")

-- §09.07  按键关联到自定义命令号
--   exRegisterHotKey(keycode·整, assistKey·整, commandCode·整)  →  0
--   例中 K 的虚拟键码为 75，Ctrl 为 17。无需辅助键时用 0。commandCode 为非负整数。
--   避免重复按键组合和命令号，先注册回调 onUserHotKeyEvent。按键可能连续触发。
--   例  exRegisterHotKey(75, 17, 1001)

-- §09.08  按命令号撤销快捷键
--   exUnregisterHotKey(commandCode·整)  →  0
--   使用自己已注册的命令号，注意此处是 Unregister。
--   例  exUnregisterHotKey(1001)

-- §09.09  请求发送指定玩家的鼠标位置  [v4+]
--   exEnableMousePosEvent(playerName·串)  →  0
--   配合 onUserMousePosEvent。只对支持的玩家脚本名生效，有持续事件成本。
--   例  exEnableMousePosEvent("Player_1")

-- §09.10  停止请求鼠标位置  [v4+]
--   exDisableMousePosEvent(playerName·串)  →  0
--   例  exDisableMousePosEvent("Player_1")


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §10  地形、粒子、光照和染色

-- x、y、z 是地图世界坐标。下面的粒子和特效列表示例取自 RA3E 的 Data/GlobalData/FXList.xml。
-- 灯光颜色使用引擎浮点分量，方向直接写入三维向量。没有自动恢复步骤，请先记下地图原有参数。

-- §10.01  查询地形高度
--   exTerrainGetHeightByPos(x·数, y·数)  →  数，世界高度
--   注意地形高度与海面、桥面或飞行单位的实际高度可能不同。
--   例  local z = exTerrainGetHeightByPos(600, 800)

-- §10.02  查询地形类别名称
--   exTerrainGetTextureNameByPos(x·数, y·数)  →  串
--   查询地表资源类别，不能据此判定可通行性。
--   例  local terrain = exTerrainGetTextureNameByPos(600, 800)

-- §10.03  在指定位置播放粒子模板
--   exFXShowFXTemplate(fxTemplateName·串, x·数, y·数, z·数)  →  0
--   fxTemplateName 使用 FXParticleSystemTemplate 的资源名。
--   例  exFXShowFXTemplate("FXAlliedGunshipProton01", 600, 800, 0)

-- §10.04  在指定位置播放 FXList
--   exFXShowFXList(fxListName·串, x·数, y·数, z·数)  →  0
--   例  exFXShowFXList("FX_AlliedGunshipProtonHit", 600, 800, 0)

-- §10.05  设置地形主光颜色
--   exLightSetMainLightColor(r·数, g·数, b·数)  →  0
--   依次是红、绿、蓝分量。
--   例  exLightSetMainLightColor(1, 0.9, 0.8)

-- §10.06  设置地形主光方向
--   exLightSetMainLightDirection(x·数, y·数, z·数)  →  0
--   例  exLightSetMainLightDirection(0, 0, -1)

-- §10.07  设置地形第一辅助光颜色
--   exLightSetAccent1Color(x·数, y·数, z·数)  →  0
--   依次是红、绿、蓝分量。
--   例  exLightSetAccent1Color(1, 0.9, 0.8)

-- §10.08  设置地形第一辅助光方向
--   exLightSetAccent1Direction(x·数, y·数, z·数)  →  0
--   例  exLightSetAccent1Direction(0, 0, -1)

-- §10.09  设置地形第二辅助光颜色
--   exLightSetAccent2Color(x·数, y·数, z·数)  →  0
--   依次是红、绿、蓝分量。
--   例  exLightSetAccent2Color(1, 0.9, 0.8)

-- §10.10  设置地形第二辅助光方向
--   exLightSetAccent2Direction(x·数, y·数, z·数)  →  0
--   例  exLightSetAccent2Direction(0, 0, -1)

-- §10.11  对单位施加染色效果
--   exObjectTintColor(objectId·整, R·整, G·整, B·整, preColorTime·数, PostColorTime·数, SustainedColorTime·数, Frequency·数, Amplitude·数)  →  0
--   必须传有效对象编号。RGB 后依次是前段、后段、保持时间、频率和幅度，直接交给引擎。
--   这组时间参数的单位尚未从实现确认，先用短值观察。
--   例  exObjectTintColor(id, 255, 96, 32, 1, 1, 3, 0, 0)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §11  镜头位置、方向与插值

-- 仅改变本机视图。带 By 的调用累加偏移，未带 By 的调用覆盖原值。
-- 直接调节 Rotation、Pitch、Roll 会写引擎原值，不做角度转换。SetFollowCameraParam 另有约定。

-- §11.01  设置镜头位置
--   exCameraAdjustPos(x·数, y·数, z·数)  →  0
--   例  exCameraAdjustPos(600, 800, 200)

-- §11.02  设置镜头位置（指定玩家）
--   exCameraAdjustPosForPlayer(playerName·串, x·数, y·数, z·数)  →  0
--   例  exCameraAdjustPosForPlayer("Player_1", 600, 800, 200)

-- §11.03  移动镜头
--   exCameraAdjustPosBy(dx·数, dy·数, dz·数)  →  0
--   例  exCameraAdjustPosBy(20, 0, 0)

-- §11.04  移动镜头（指定玩家）
--   exCameraAdjustPosByForPlayer(playerName·串, dx·数, dy·数, dz·数)  →  0
--   例  exCameraAdjustPosByForPlayer("Player_1", 20, 0, 0)

-- §11.05  设置镜头水平旋转
--   exCameraAdjustRotation(value·数)  →  0
--   例  exCameraAdjustRotation(0)

-- §11.06  设置镜头水平旋转（指定玩家）
--   exCameraAdjustRotationForPlayer(playerName·串, value·数)  →  0
--   例  exCameraAdjustRotationForPlayer("Player_1", 0)

-- §11.07  给镜头水平旋转加偏移
--   exCameraAdjustRotationBy(value·数)  →  0
--   例  exCameraAdjustRotationBy(0.05)

-- §11.08  给镜头水平旋转加偏移（指定玩家）
--   exCameraAdjustRotationByForPlayer(playerName·串, value·数)  →  0
--   例  exCameraAdjustRotationByForPlayer("Player_1", 0.05)

-- §11.09  设置镜头俯仰
--   exCameraAdjustPitch(value·数)  →  0
--   例  exCameraAdjustPitch(0.5)

-- §11.10  设置镜头俯仰（指定玩家）
--   exCameraAdjustPitchForPlayer(playerName·串, value·数)  →  0
--   例  exCameraAdjustPitchForPlayer("Player_1", 0.5)

-- §11.11  给镜头俯仰加偏移
--   exCameraAdjustPitchBy(value·数)  →  0
--   例  exCameraAdjustPitchBy(0.05)

-- §11.12  给镜头俯仰加偏移（指定玩家）
--   exCameraAdjustPitchByForPlayer(playerName·串, value·数)  →  0
--   例  exCameraAdjustPitchByForPlayer("Player_1", 0.05)

-- §11.13  设置镜头滚转
--   exCameraAdjustRoll(value·数)  →  0
--   例  exCameraAdjustRoll(0)

-- §11.14  设置镜头滚转（指定玩家）
--   exCameraAdjustRollForPlayer(playerName·串, value·数)  →  0
--   例  exCameraAdjustRollForPlayer("Player_1", 0)

-- §11.15  给镜头滚转加偏移
--   exCameraAdjustRollBy(value·数)  →  0
--   例  exCameraAdjustRollBy(0.05)

-- §11.16  给镜头滚转加偏移（指定玩家）
--   exCameraAdjustRollByForPlayer(playerName·串, value·数)  →  0
--   例  exCameraAdjustRollByForPlayer("Player_1", 0.05)

-- §11.17  启用镜头插值
--   exEnableCameraInterpolate()  →  0
--   例  exEnableCameraInterpolate()

-- §11.18  向指定玩家的镜头缓冲区提交一组参数
--   exSetFollowCameraParam(playerName·串, posX·数, posY·数, posZ·数, yaw·数, pitch·数, roll·数)  →  0
--   只处理本机玩家。yaw 和 roll 按度数转换，pitch 原样传递。启用插值后在绘制时应用。
--   需要脚本持续给出要跟随的位置，不会自动绑定单位。
--   例  exSetFollowCameraParam("Player_1", 600, 800, 200, 90, 0.5, 0)

-- §11.19  关闭插值并清空镜头缓冲区
--   exDisableCameraInterpolate()  →  0
--   例  exDisableCameraInterpolate()


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §12  浮动文字、公告、计分板和弹窗

-- 显示前等待 HUD 载入。ForPlayer 只影响指定本机玩家的呈现。
-- 计分板示例
-- exScoreBoardSetTitle("Mission")
-- exScoreBoardSetText("Team", 1, 1)
-- exScoreBoardSetText("Points", 1, 2)
-- exScoreBoardSetText("Blue", 2, 1)
-- exScoreBoardSetText("10", 2, 2)
-- exScoreBoardSetVisibility(1)
--
-- 计分板行列从 1 开始，共 3 列。C++ 在 v11 可存 9 行，RA3E 的预编译界面仅显示 7 行。
-- 首行作表头时还可显示 6 行，不能靠把配置改为 11 扩展界面。

-- §12.01  向指定本机玩家显示顶部字幕
--   exInfoBoxTopCenterShowForPlayer(playerName·串, msg·串, time·数)  →  0
--   参数 msg 和 time 转交地编动作 SHOW_MILITARY_CAPTION。
--   例  exInfoBoxTopCenterShowForPlayer("Player_1", "Hold the line", 4)

-- §12.02  在单位位置显示有符号整数
--   exShowFloatingIntAtObject(objectId·整, value·整)  →  0，找不到对象为 -1
--   只做数值提示，不改变生命值或钱数。
--   例  exShowFloatingIntAtObject(id, 25)

-- §12.03  在世界坐标显示浮动文字
--   exShowTextAtPos(text·串, x·整, y·整, z·整, color·整)  →  0
--   color 示例为黄色 RGB，内部还会按位合入 0xE6000000。
--   例  exShowTextAtPos("Goal", 600, 800, 0, 16776960)

-- §12.04  在世界坐标显示浮动文字（指定玩家）
--   exShowTextAtPosForPlayer(playerName·串, text·串, x·整, y·整, z·整, color·整)  →  0
--   例  exShowTextAtPosForPlayer("Player_1", "Goal", 600, 800, 0, 16776960)

-- §12.05  向公共公告板追加文字
--   exAddTextToPublicBoard(content·串, time·数)  →  0
--   time 以秒计，建议大于 0 且不超过 30。按换行切分，跳过空行，仅保留最近 16 行。
--   每行截到 120 字节，长中文可能在半个字符处截断。
--   例  exAddTextToPublicBoard("Wave 2", 5)

-- §12.06  向公共公告板追加文字（指定玩家）
--   exAddTextToPublicBoardForPlayer(playerName·串, content·串, time·数)  →  0
--   例  exAddTextToPublicBoardForPlayer("Player_1", "Wave 2", 5)

-- §12.07  设置公告板文字颜色  [v3+]
--   exSetPublicBoardColor(color·无符)  →  0
--   例  exSetPublicBoardColor(16776960)

-- §12.08  更新计分板标题  [v3+]
--   exScoreBoardSetTitle(text·串)  →  0
--   例  exScoreBoardSetTitle("Mission")

-- §12.09  更新计分板标题（指定玩家）  [v3+]
--   exScoreBoardSetTitleForPlayer(playerName·串, text·串)  →  0
--   例  exScoreBoardSetTitleForPlayer("Player_1", "Mission")

-- §12.10  更新计分板单元格  [v3+]
--   exScoreBoardSetText(text·串, row·整, col·整)  →  0
--   先给文字，再给行、列。越界不写。
--   例  exScoreBoardSetText("10", 2, 2)

-- §12.11  更新计分板单元格（指定玩家）  [v3+]
--   exScoreBoardSetTextForPlayer(playerName·串, text·串, row·整, col·整)  →  0
--   例  exScoreBoardSetTextForPlayer("Player_1", "10", 2, 2)

-- §12.12  开关计分板  [v3+]
--   exScoreBoardSetVisibility(visible·整)  →  0
--   例  exScoreBoardSetVisibility(1)

-- §12.13  开关计分板（指定玩家）  [v3+]
--   exScoreBoardSetVisibilityForPlayer(playerName·串, visible·整)  →  0
--   例  exScoreBoardSetVisibilityForPlayer("Player_1", 1)

-- §12.14  显示最多七项的选择框
--   exShowCustomBtnChoiceDialog(dialogId·整, title·串, btn1·串, btn2·串, btn3·串, btn4·串, btn5·串, btn6·串, btn7·串)  →  0
--   dialogId 用于区分对话框，选项从前往后填写，用空串补齐。回调 onUserBtnChoiceDialogEvent。
--   新弹窗会覆盖同类旧内容。
--   例  exShowCustomBtnChoiceDialog(1, "Route", "East", "West", "", "", "", "", "")

-- §12.15  显示最多七项的选择框（指定玩家）
--   exShowCustomBtnChoiceDialogForPlayer(playerName·串, dialogId·整, title·串, btn1·串, btn2·串, btn3·串, btn4·串, btn5·串, btn6·串, btn7·串)  →  0
--   例  exShowCustomBtnChoiceDialogForPlayer("Player_1", 1, "Route", "East", "West", "", "", "", "", "")

-- §12.16  隐藏选择框
--   exHideCustomBtnChoiceDialog()  →  0
--   例  exHideCustomBtnChoiceDialog()

-- §12.17  隐藏选择框（指定玩家）
--   exHideCustomBtnChoiceDialogForPlayer(playerName·串)  →  0
--   例  exHideCustomBtnChoiceDialogForPlayer("Player_1")

-- §12.18  显示长文本对话框
--   exShowLongTextDialog(dialogId·整, content·串, btn1·串, btn2·串, btn3·串)  →  0
--   三个按钮文本必须传齐，不需要的填空串。回调 onUserLongTextDialogEvent。
--   例  exShowLongTextDialog(2, "Defend the base", "OK", "", "")

-- §12.19  显示长文本对话框（指定玩家）
--   exShowLongTextDialogForPlayer(playerName·串, dialogId·整, content·串, btn1·串, btn2·串, btn3·串)  →  0
--   例  exShowLongTextDialogForPlayer("Player_1", 2, "Defend the base", "OK", "", "")

-- §12.20  隐藏长文本对话框
--   exHideLongTextDialog()  →  0
--   例  exHideLongTextDialog()

-- §12.21  隐藏长文本对话框（指定玩家）
--   exHideLongTextDialogForPlayer(playerName·串)  →  0
--   例  exHideLongTextDialogForPlayer("Player_1")


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §13  单位头顶的文字与按钮

-- 以同一个 unitId 连接创建、更新、删除操作。id 是本局对象编号，aboveOffset 是相对单位上方的偏移。
-- 先在隔离地图定义 onUnitTopBtnClickEvent(playerName, unitId)，再显示可点击的按钮。

-- §13.01  添加头顶文字
--   exObjectShowTextAtTop(unitId·整, content·串, aboveOffset·整, color·无符)  →  0
--   每个单位一条。重复添加会被忽略，要改变已有文字请调用更新函数。
--   例  exObjectShowTextAtTop(id, "VIP", 24, 16776960)

-- §13.02  添加头顶文字（指定玩家）
--   exObjectShowTextAtTopForPlayer(playerName·串, unitId·整, content·串, aboveOffset·整, color·无符)  →  0
--   例  exObjectShowTextAtTopForPlayer("Player_1", id, "VIP", 24, 16776960)

-- §13.03  更新已有头顶文字、偏移和颜色
--   exObjectUpdateTextAtTop(unitId·整, content·串, aboveOffset·整, color·无符)  →  0
--   没有创建过文字时忽略。
--   例  exObjectUpdateTextAtTop(id, "Ready", 24, 65280)

-- §13.04  更新已有头顶文字、偏移和颜色（指定玩家）
--   exObjectUpdateTextAtTopForPlayer(playerName·串, unitId·整, content·串, aboveOffset·整, color·无符)  →  0
--   例  exObjectUpdateTextAtTopForPlayer("Player_1", id, "Ready", 24, 65280)

-- §13.05  删除头顶文字
--   exObjectDeleteTextAtTop(unitId·整, content·串, aboveOffset·整)  →  0
--   只按 unitId 删除，仍须补齐 content 和 aboveOffset。
--   例  exObjectDeleteTextAtTop(id, "", 0)

-- §13.06  删除头顶文字（指定玩家）
--   exObjectDeleteTextAtTopForPlayer(playerName·串, unitId·整, content·串, aboveOffset·整)  →  0
--   例  exObjectDeleteTextAtTopForPlayer("Player_1", id, "", 0)

-- §13.07  添加头顶按钮
--   exObjectShowBtnAtTop(unitId·整, aboveOffset·整)  →  0
--   例  exObjectShowBtnAtTop(id, 36)

-- §13.08  添加头顶按钮（指定玩家）
--   exObjectShowBtnAtTopForPlayer(playerName·串, unitId·整, aboveOffset·整)  →  0
--   例  exObjectShowBtnAtTopForPlayer("Player_1", id, 36)

-- §13.09  开关头顶按钮显示
--   exObjectChangeBtnAtTopVisibility(unitId·整, visible·整)  →  0
--   例  exObjectChangeBtnAtTopVisibility(id, 1)

-- §13.10  开关头顶按钮显示（指定玩家）
--   exObjectChangeBtnAtTopVisibilityForPlayer(playerName·串, unitId·整, visible·整)  →  0
--   例  exObjectChangeBtnAtTopVisibilityForPlayer("Player_1", id, 1)

-- §13.11  删除头顶按钮
--   exObjectDeleteBtnAtTop(unitId·整)  →  0
--   例  exObjectDeleteBtnAtTop(id)

-- §13.12  删除头顶按钮（指定玩家）
--   exObjectDeleteBtnAtTopForPlayer(playerName·串, unitId·整)  →  0
--   例  exObjectDeleteBtnAtTopForPlayer("Player_1", id)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §14  顶部中央的六个按钮

-- 槽位 index 取 1 至 6。textureName 填已有图像资源名，desc 为悬停说明。
-- 开关传 1 或 0。计时遮罩值截到 0 至 99，血条值截到 1 至 100，传的是进度而非秒数。
-- 先定义 onCenterTopBtnClickEvent(playerName, index, shift)，再配置按钮。
-- 显示为禁用时仍应在回调中检查使用条件，不要只靠置灰拦截操作。
-- exCenterTopBtnsChangeVisibility(1)
-- exCenterTopBtnShow(1, "Button_AlliedAntiInfantryVehicle_on", "Scout")
-- exCenterTopBtnSetTimerOverlayVisibility(1, 1)
-- exCenterTopBtnSetTimerOverlayValue(1, 50)

-- §14.01  设置顶部按钮图标和说明
--   exCenterTopBtnShow(index·整, textureName·串, desc·串)  →  0
--   例  exCenterTopBtnShow(1, "Button_AlliedAntiInfantryVehicle_on", "Scout")

-- §14.02  设置顶部按钮图标和说明（指定玩家）
--   exCenterTopBtnShowForPlayer(playerName·串, index·整, textureName·串, desc·串)  →  0
--   例  exCenterTopBtnShowForPlayer("Player_1", 1, "Button_AlliedAntiInfantryVehicle_on", "Scout")

-- §14.03  设置顶部按钮高亮
--   exCenterTopBtnToggleHighLight(index·整, enable·整)  →  0
--   例  exCenterTopBtnToggleHighLight(1, 1)

-- §14.04  设置顶部按钮高亮（指定玩家）
--   exCenterTopBtnToggleHighLightForPlayer(playerName·串, index·整, enable·整)  →  0
--   例  exCenterTopBtnToggleHighLightForPlayer("Player_1", 1, 1)

-- §14.05  设置顶部按钮倒计时遮罩数值
--   exCenterTopBtnSetTimerOverlayValue(index·整, timerValue·整)  →  0
--   例  exCenterTopBtnSetTimerOverlayValue(1, 50)

-- §14.06  设置顶部按钮倒计时遮罩数值（指定玩家）
--   exCenterTopBtnSetTimerOverlayValueForPlayer(playerName·串, index·整, timerValue·整)  →  0
--   例  exCenterTopBtnSetTimerOverlayValueForPlayer("Player_1", 1, 50)

-- §14.07  设置顶部按钮倒计时遮罩可见性
--   exCenterTopBtnSetTimerOverlayVisibility(index·整, visible·整)  →  0
--   例  exCenterTopBtnSetTimerOverlayVisibility(1, 1)

-- §14.08  设置顶部按钮倒计时遮罩可见性（指定玩家）
--   exCenterTopBtnSetTimerOverlayVisibilityForPlayer(playerName·串, index·整, visible·整)  →  0
--   例  exCenterTopBtnSetTimerOverlayVisibilityForPlayer("Player_1", 1, 1)

-- §14.09  设置顶部按钮血条数值
--   exCenterTopBtnSetHealthBarValue(index·整, value·整)  →  0
--   例  exCenterTopBtnSetHealthBarValue(1, 75)

-- §14.10  设置顶部按钮血条数值（指定玩家）
--   exCenterTopBtnSetHealthBarValueForPlayer(playerName·串, index·整, value·整)  →  0
--   例  exCenterTopBtnSetHealthBarValueForPlayer("Player_1", 1, 75)

-- §14.11  设置顶部按钮血条可见性
--   exCenterTopBtnSetHealthBarVisibility(index·整, visible·整)  →  0
--   例  exCenterTopBtnSetHealthBarVisibility(1, 1)

-- §14.12  设置顶部按钮血条可见性（指定玩家）
--   exCenterTopBtnSetHealthBarVisibilityForPlayer(playerName·串, index·整, visible·整)  →  0
--   例  exCenterTopBtnSetHealthBarVisibilityForPlayer("Player_1", 1, 1)

-- §14.13  设置顶部按钮可见性
--   exCenterTopBtnSetVisibility(index·整, visible·整)  →  0
--   例  exCenterTopBtnSetVisibility(1, 1)

-- §14.14  设置顶部按钮可见性（指定玩家）
--   exCenterTopBtnSetVisibilityForPlayer(playerName·串, index·整, visible·整)  →  0
--   例  exCenterTopBtnSetVisibilityForPlayer("Player_1", 1, 1)

-- §14.15  设置顶部按钮选中状态
--   exCenterTopBtnSetSelected(index·整, selected·整)  →  0
--   例  exCenterTopBtnSetSelected(1, 1)

-- §14.16  设置顶部按钮选中状态（指定玩家）
--   exCenterTopBtnSetSelectedForPlayer(playerName·串, index·整, selected·整)  →  0
--   例  exCenterTopBtnSetSelectedForPlayer("Player_1", 1, 1)

-- §14.17  设置顶部按钮启用外观
--   exCenterTopBtnSetEnable(index·整, enable·整)  →  0
--   例  exCenterTopBtnSetEnable(1, 1)

-- §14.18  设置顶部按钮启用外观（指定玩家）
--   exCenterTopBtnSetEnableForPlayer(playerName·串, index·整, enable·整)  →  0
--   例  exCenterTopBtnSetEnableForPlayer("Player_1", 1, 1)

-- §14.19  开关整组顶部按钮
--   exCenterTopBtnsChangeVisibility(visible·整)  →  0
--   例  exCenterTopBtnsChangeVisibility(1)

-- §14.20  开关整组顶部按钮（指定玩家）
--   exCenterTopBtnsChangeVisibilityForPlayer(playerName·串, visible·整)  →  0
--   例  exCenterTopBtnsChangeVisibilityForPlayer("Player_1", 1)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §15  自定义按钮与图像的创建

-- 按钮和图像共用编号空间。Index 用整数，地图作者优先用唯一正数。
-- 非负点击编号交给隔离地图脚本，负数交给对象脚本。-1 会被点击查找当作未命中，应避开。
-- 注册接收函数 onCustomBtnClickEvent 后再创建可点击按钮。自定义控件要求加载配套的 enhancerApt。
--
-- 参数表
--   Index        控件编号。GroupIndex 是分组编号，默认为 0。
--   TextureName  已加载的图像资源名。Desc 为说明字符串。
--   X、Y         整数位置，使用 APT 坐标。AlignX 可填 "left" 或 "right"，
--                AlignY 可填 "top" 或 "bottom"。省略时使用原始坐标。
--   SizeX、SizeY 为整数宽高，默认 50。写入任一字段就走自定义尺寸分支，推荐都传正数。
--                只填一边时另一边使用相同值。右、下对齐会减去宽、高。
--
-- 示例用的 button、image 及其数组按下面建立
-- local icon = "Button_AlliedAntiInfantryVehicle_on"
-- local button = {Index = 21, GroupIndex = 2, TextureName = icon, Desc = "Scout",
--                 X = 24, Y = 140, AlignX = "left", AlignY = "top"}
-- local image = {Index = 22, GroupIndex = 3, TextureName = icon,
--                X = 96, Y = 140, AlignX = "left", AlignY = "top", SizeX = 64, SizeY = 64}
--
-- 实现差异值得注意。没有尺寸时按钮和图片都走常规按钮更新路径。
-- 当前单个全局图片接口在解析后又把自定义尺寸标志设成按钮。若要创建单张非按钮图片，
-- 优先调用 exCreateCustomImages({image}) 并指定宽高，最后检查所在版本 APT 的实际表现。
-- 单个 ForPlayer 的第一项是玩家名字符串，部分报错文本误写成了表。批量入口遍历参数表，跳过非表项。

-- §15.01  创建一个自定义按钮
--   exCreateCustomButton(item·表)  →  0，参数类型不符时可返回 nil、错误串
--   例  exCreateCustomButton(button)

-- §15.02  创建一个自定义按钮（指定玩家）
--   exCreateCustomButtonForPlayer(playerName·串, item·表)  →  0，参数类型不符时可返回 nil、错误串
--   例  exCreateCustomButtonForPlayer("Player_1", button)

-- §15.03  批量创建自定义按钮
--   exCreateCustomButtons(items·表)  →  0，参数类型不符时可返回 nil、错误串
--   例  exCreateCustomButtons({button})

-- §15.04  批量创建自定义按钮（指定玩家）
--   exCreateCustomButtonsForPlayer(playerName·串, items·表)  →  0，参数类型不符时可返回 nil、错误串
--   例  exCreateCustomButtonsForPlayer("Player_1", {button})

-- §15.05  创建一个自定义图片
--   exCreateCustomImage(item·表)  →  0，参数类型不符时可返回 nil、错误串
--   若需要纯图片，请看本节开头关于尺寸分支的说明。
--   例  exCreateCustomImage(image)

-- §15.06  创建一个自定义图片（指定玩家）
--   exCreateCustomImageForPlayer(playerName·串, item·表)  →  0，参数类型不符时可返回 nil、错误串
--   例  exCreateCustomImageForPlayer("Player_1", image)

-- §15.07  批量创建自定义图片
--   exCreateCustomImages(items·表)  →  0，参数类型不符时可返回 nil、错误串
--   例  exCreateCustomImages({image})

-- §15.08  批量创建自定义图片（指定玩家）
--   exCreateCustomImagesForPlayer(playerName·串, items·表)  →  0，参数类型不符时可返回 nil、错误串
--   例  exCreateCustomImagesForPlayer("Player_1", {image})


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §16  更新自定义按钮和图片

-- 以下编号接上节示例。21 为按钮，22 为图片。操作现有控件时保持编号一致。
-- 开关传 1 或 0。计时遮罩值截到 0 至 99，血条值截到 1 至 100，传的是进度而非秒数。
-- 图片颜色按 AARRGGBB 分离透明度和 RGB 值，例如 4294901760 对应十六进制 FFFF0000。

-- §16.01  设置自定义按钮高亮
--   exCustomBtnToggleHighLight(index·整, enable·整)  →  0
--   例  exCustomBtnToggleHighLight(21, 1)

-- §16.02  设置自定义按钮高亮（指定玩家）
--   exCustomBtnToggleHighLightForPlayer(playerName·串, index·整, enable·整)  →  0
--   例  exCustomBtnToggleHighLightForPlayer("Player_1", 21, 1)

-- §16.03  设置自定义按钮倒计时遮罩数值
--   exCustomBtnSetTimerOverlayValue(index·整, timerValue·整)  →  0
--   例  exCustomBtnSetTimerOverlayValue(21, 50)

-- §16.04  设置自定义按钮倒计时遮罩数值（指定玩家）
--   exCustomBtnSetTimerOverlayValueForPlayer(playerName·串, index·整, timerValue·整)  →  0
--   例  exCustomBtnSetTimerOverlayValueForPlayer("Player_1", 21, 50)

-- §16.05  设置自定义按钮倒计时遮罩可见性
--   exCustomBtnSetTimerOverlayVisibility(index·整, visible·整)  →  0
--   例  exCustomBtnSetTimerOverlayVisibility(21, 1)

-- §16.06  设置自定义按钮倒计时遮罩可见性（指定玩家）
--   exCustomBtnSetTimerOverlayVisibilityForPlayer(playerName·串, index·整, visible·整)  →  0
--   例  exCustomBtnSetTimerOverlayVisibilityForPlayer("Player_1", 21, 1)

-- §16.07  设置自定义按钮血条数值
--   exCustomBtnSetHealthBarValue(index·整, value·整)  →  0
--   例  exCustomBtnSetHealthBarValue(21, 75)

-- §16.08  设置自定义按钮血条数值（指定玩家）
--   exCustomBtnSetHealthBarValueForPlayer(playerName·串, index·整, value·整)  →  0
--   例  exCustomBtnSetHealthBarValueForPlayer("Player_1", 21, 75)

-- §16.09  设置自定义按钮血条可见性
--   exCustomBtnSetHealthBarVisibility(index·整, visible·整)  →  0
--   例  exCustomBtnSetHealthBarVisibility(21, 1)

-- §16.10  设置自定义按钮血条可见性（指定玩家）
--   exCustomBtnSetHealthBarVisibilityForPlayer(playerName·串, index·整, visible·整)  →  0
--   例  exCustomBtnSetHealthBarVisibilityForPlayer("Player_1", 21, 1)

-- §16.11  设置自定义按钮可见性
--   exCustomBtnSetVisibility(index·整, visible·整)  →  0
--   例  exCustomBtnSetVisibility(21, 1)

-- §16.12  设置自定义按钮可见性（指定玩家）
--   exCustomBtnSetVisibilityForPlayer(playerName·串, index·整, visible·整)  →  0
--   例  exCustomBtnSetVisibilityForPlayer("Player_1", 21, 1)

-- §16.13  设置自定义按钮选中状态
--   exCustomBtnSetSelected(index·整, selected·整)  →  0
--   例  exCustomBtnSetSelected(21, 1)

-- §16.14  设置自定义按钮选中状态（指定玩家）
--   exCustomBtnSetSelectedForPlayer(playerName·串, index·整, selected·整)  →  0
--   例  exCustomBtnSetSelectedForPlayer("Player_1", 21, 1)

-- §16.15  设置自定义按钮启用外观
--   exCustomBtnSetEnable(index·整, enable·整)  →  0
--   例  exCustomBtnSetEnable(21, 1)

-- §16.16  设置自定义按钮启用外观（指定玩家）
--   exCustomBtnSetEnableForPlayer(playerName·串, index·整, enable·整)  →  0
--   例  exCustomBtnSetEnableForPlayer("Player_1", 21, 1)

-- §16.17  设置自定义图片颜色
--   exCustomImageSetColor(index·整, color·无符)  →  0
--   例  exCustomImageSetColor(22, 4294901760)

-- §16.18  设置自定义图片颜色（指定玩家）
--   exCustomImageSetColorForPlayer(playerName·串, index·整, color·无符)  →  0
--   例  exCustomImageSetColorForPlayer("Player_1", 22, 4294901760)

-- §16.19  删除同一编号的控件
--   exCustomBtnRemove(index·整)  →  0
--   例  exCustomBtnRemove(21)

-- §16.20  删除同一编号的控件（指定玩家）
--   exCustomBtnRemoveForPlayer(playerName·串, index·整)  →  0
--   例  exCustomBtnRemoveForPlayer("Player_1", 21)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §17  批量修改控件组与绘制次序

-- 以下参数是 GroupIndex，组 2 为按钮、组 3 为图片。组操作会遍历已创建且组号匹配的控件。
-- 开关传 1 或 0。计时遮罩值截到 0 至 99，血条值截到 1 至 100，传的是进度而非秒数。
-- 绘制次序函数还要求界面提供相应排序动作。

-- §17.01  设置组内按钮高亮
--   exCustomBtnGroupToggleHighLight(groupIndex·整, enable·整)  →  0
--   例  exCustomBtnGroupToggleHighLight(2, 1)

-- §17.02  设置组内按钮高亮（指定玩家）
--   exCustomBtnGroupToggleHighLightForPlayer(playerName·串, groupIndex·整, enable·整)  →  0
--   例  exCustomBtnGroupToggleHighLightForPlayer("Player_1", 2, 1)

-- §17.03  设置组内按钮倒计时遮罩数值
--   exCustomBtnGroupSetTimerOverlayValue(groupIndex·整, timerValue·整)  →  0
--   例  exCustomBtnGroupSetTimerOverlayValue(2, 50)

-- §17.04  设置组内按钮倒计时遮罩数值（指定玩家）
--   exCustomBtnGroupSetTimerOverlayValueForPlayer(playerName·串, groupIndex·整, timerValue·整)  →  0
--   例  exCustomBtnGroupSetTimerOverlayValueForPlayer("Player_1", 2, 50)

-- §17.05  设置组内按钮倒计时遮罩可见性
--   exCustomBtnGroupSetTimerOverlayVisibility(groupIndex·整, visible·整)  →  0
--   例  exCustomBtnGroupSetTimerOverlayVisibility(2, 1)

-- §17.06  设置组内按钮倒计时遮罩可见性（指定玩家）
--   exCustomBtnGroupSetTimerOverlayVisibilityForPlayer(playerName·串, groupIndex·整, visible·整)  →  0
--   例  exCustomBtnGroupSetTimerOverlayVisibilityForPlayer("Player_1", 2, 1)

-- §17.07  设置组内按钮血条数值
--   exCustomBtnGroupSetHealthBarValue(groupIndex·整, value·整)  →  0
--   例  exCustomBtnGroupSetHealthBarValue(2, 75)

-- §17.08  设置组内按钮血条数值（指定玩家）
--   exCustomBtnGroupSetHealthBarValueForPlayer(playerName·串, groupIndex·整, value·整)  →  0
--   例  exCustomBtnGroupSetHealthBarValueForPlayer("Player_1", 2, 75)

-- §17.09  设置组内按钮血条可见性
--   exCustomBtnGroupSetHealthBarVisibility(groupIndex·整, visible·整)  →  0
--   例  exCustomBtnGroupSetHealthBarVisibility(2, 1)

-- §17.10  设置组内按钮血条可见性（指定玩家）
--   exCustomBtnGroupSetHealthBarVisibilityForPlayer(playerName·串, groupIndex·整, visible·整)  →  0
--   例  exCustomBtnGroupSetHealthBarVisibilityForPlayer("Player_1", 2, 1)

-- §17.11  设置组内按钮可见性
--   exCustomBtnGroupSetVisibility(groupIndex·整, visible·整)  →  0
--   例  exCustomBtnGroupSetVisibility(2, 1)

-- §17.12  设置组内按钮可见性（指定玩家）
--   exCustomBtnGroupSetVisibilityForPlayer(playerName·串, groupIndex·整, visible·整)  →  0
--   例  exCustomBtnGroupSetVisibilityForPlayer("Player_1", 2, 1)

-- §17.13  设置组内按钮选中状态
--   exCustomBtnGroupSetSelected(groupIndex·整, selected·整)  →  0
--   例  exCustomBtnGroupSetSelected(2, 1)

-- §17.14  设置组内按钮选中状态（指定玩家）
--   exCustomBtnGroupSetSelectedForPlayer(playerName·串, groupIndex·整, selected·整)  →  0
--   例  exCustomBtnGroupSetSelectedForPlayer("Player_1", 2, 1)

-- §17.15  设置组内按钮启用外观
--   exCustomBtnGroupSetEnable(groupIndex·整, enable·整)  →  0
--   例  exCustomBtnGroupSetEnable(2, 1)

-- §17.16  设置组内按钮启用外观（指定玩家）
--   exCustomBtnGroupSetEnableForPlayer(playerName·串, groupIndex·整, enable·整)  →  0
--   例  exCustomBtnGroupSetEnableForPlayer("Player_1", 2, 1)

-- §17.17  设置组内图片颜色
--   exCustomImageGroupSetColor(groupIndex·整, color·无符)  →  0
--   例  exCustomImageGroupSetColor(3, 4294901760)

-- §17.18  设置组内图片颜色（指定玩家）
--   exCustomImageGroupSetColorForPlayer(playerName·串, groupIndex·整, color·无符)  →  0
--   例  exCustomImageGroupSetColorForPlayer("Player_1", 3, 4294901760)

-- §17.19  按编号整理组内绘制次序
--   exCustomBtnGroupSortDepthByIndex(groupIndex·整)  →  0
--   例  exCustomBtnGroupSortDepthByIndex(2)

-- §17.20  将前一个组放到后一个组上方
--   exCustomBtnGroupSortDepthAboveAnotherGroup(topGroupIndex·整, bottomGroupIndex·整)  →  0
--   例  exCustomBtnGroupSortDepthAboveAnotherGroup(2, 3)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §18  自定义屏幕文字

-- 与单位头顶文字分开维护。通过 Index 更新，隐藏时传 0。
-- 参数表的 Index、X、Y、Size、Color、BackgroundColor 和 BackgroundAlpha 均用整数。
-- 默认字号 16，默认文字颜色为白色。未设置的背景颜色与透明度使用 APT 默认值。
-- Content 为字符串。AlignX 和 AlignY 的取值与自定义按钮相同，右或下对齐时以文字锚点计。
-- local label = {Index = 8, Content = "Wave 1", X = 30, Y = 100, Size = 18,
--                Color = 16777215, AlignX = "left", AlignY = "top"}
-- exCreateCustomText(label)
-- exCustomTextUpdateText(8, "Wave 2")

-- §18.01  创建文字控件
--   exCreateCustomText(label·表)  →  0，参数不符时可返回 nil、错误串
--   例  exCreateCustomText(label)

-- §18.02  创建文字控件（指定玩家）
--   exCreateCustomTextForPlayer(playerName·串, label·表)  →  0，参数不符时可返回 nil、错误串
--   例  exCreateCustomTextForPlayer("Player_1", label)

-- §18.03  更新文字内容
--   exCustomTextUpdateText(index·整, content·串)  →  1
--   例  exCustomTextUpdateText(8, "Wave 2")

-- §18.04  更新文字内容（指定玩家）
--   exCustomTextUpdateTextForPlayer(playerName·串, index·整, content·串)  →  本机匹配 1，否则 0
--   例  exCustomTextUpdateTextForPlayer("Player_1", 8, "Wave 2")

-- §18.05  设置文字新位置与对齐
--   exCustomTextUpdatePos(index·整, nx·整, ny·整, alignX·串, alignY·串)  →  1
--   例  exCustomTextUpdatePos(8, 40, 100, "left", "top")

-- §18.06  设置文字新位置与对齐（指定玩家）
--   exCustomTextUpdatePosForPlayer(playerName·串, index·整, nx·整, ny·整, alignX·串, alignY·串)  →  本机匹配 1，否则 0
--   例  exCustomTextUpdatePosForPlayer("Player_1", 8, 40, 100, "left", "top")

-- §18.07  设置文字可见性
--   exCustomTextUpdateVisibility(index·整, visible·整)  →  1
--   例  exCustomTextUpdateVisibility(8, 1)

-- §18.08  设置文字可见性（指定玩家）
--   exCustomTextUpdateVisibilityForPlayer(playerName·串, index·整, visible·整)  →  本机匹配 1，否则 0
--   例  exCustomTextUpdateVisibilityForPlayer("Player_1", 8, 1)


-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §19  运行时纹理与图集区域

-- 这两个接口生成本局资源标识符。请按需创建一次，保存返回的字符串，后续复用。
-- 示例假定 imageData 是一幅 64 × 64 图片的 Base64 文本，不含 data URI 头。
-- local texture, err = exTextureCreateFromBase64(imageData, "DXT5", 0)
-- if texture then
--     local region = {Texture = texture, CoordsX = 0, CoordsY = 0,
--                     DimensionsX = 64, DimensionsY = 64,
--                     TextureDimensionsX = 64, TextureDimensionsY = 64, Rotated = 0}
--     local icon, detail = exPackedTextureImageCreate(region)
--     if icon then exPrintln(icon) end
-- end
-- CoordsX、CoordsY 为图集起点，DimensionsX、DimensionsY 为截取区域宽高。
-- TextureDimensionsX、TextureDimensionsY 为整幅纹理宽高，Rotated 使用数字标志。
-- 请核实目标资源及实际尺寸，默认占位纹理也可能通过资源查找。

-- §19.01  解码图片并创建纹理资源
--   exTextureCreateFromBase64(imageData·串, [compression·串, generateMips·数])  →  纹理名，失败返回 nil、错误串
--   可使用 PNG、JPEG 或有效 DDS。有效 DDS 按原格式使用。转换时默认 DXT1，
--   还可选 DXT5 或 A8R8G8B8，第三项传 1 生成多级纹理，0 关闭。
--   例  local texture, err = exTextureCreateFromBase64(imageData, "DXT5", 0)

-- §19.02  用已有纹理注册图集中的图像
--   exPackedTextureImageCreate(region·表)  →  图像资源名，失败返回 nil、错误串
--   Texture 是纹理名字符串，其他字段见上方 region 表。
--   例  local icon, err = exPackedTextureImageCreate(region)

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §20  回调表

-- 回调是脚本要定义的全局函数，DLL 在事件发生时调用，不要拿它们当作主动调用的 ex 函数。
-- 除负编号自定义按钮外，下列回调都发往隔离地图环境。先放置函数定义，再启用相应监听或控件。
-- playerName 表示玩家脚本名，数字参数按各项说明。DLL 不接收这些回调的返回值。
--
-- 示例  点击编号为 21 的自定义按钮后，向点击者显示选择框，再处理其答复。
-- function onCustomBtnClickEvent(playerName, index, left)
--     if index == 21 and left == 1 then
--         exShowCustomBtnChoiceDialogForPlayer(playerName, 7, "Route", "East", "West", "", "", "", "", "")
--     end
-- end
-- function onUserBtnChoiceDialogEvent(playerName, choice, dialogId)
--     if dialogId == 7 then
--         exPrintln(playerName .. " picked " .. choice)
--     end
-- end
-- 在第 15 节构造 button 表后，用 exCreateCustomButton(button) 显示按钮。
-- 多人地图应在逻辑脚本中检查触发者、状态、次数和权限。

-- §20.01  onUnitCreateEvent(id, kind, owner)
--   模板创建通知。原对象的创建事件先执行，之后才调用地图函数。id、kind 是数字，owner 是玩家脚本名或空串。

-- §20.02  onUnitDieEvent(id, attackerId, kind, attackerKind, owner)
--   死亡通知。kind 与 attackerKind 都是模板编号。无攻击者时 attackerId 为 nil，找不到攻击者时 attackerKind 为 nil。
--   owner 是死亡单位的玩家脚本名或空串。不要假定死亡单位还能被按编号重新找到。

-- §20.03  onPlayerGetTechEvent(playerName, techId)
--   exTogglePlayerGetTechEvent(1) 开启，techId 是玩家科技的数字实例编号。

-- §20.04  onPlayerUpgradeCompleteEvent(playerName, upgradeId, id)
--   按 exRegisterUpgradeCompleteEvent 注册的模板过滤，依次为玩家脚本名、升级实例编号和该对象编号。

-- §20.05  onUserHotKeyEvent(playerName, commandCode, world)
--   第二项是 exRegisterHotKey 传入的命令号。world 是含 X、Y、Z 的世界坐标表或 nil。

-- §20.06  onUserMousePosEvent(playerName, screen, world)
--   开启鼠标事件后，screen 含 X、Y，world 含 X、Y、Z。两项分别可能为 nil，使用前单独检查。

-- §20.07  onUserShortChatMsg(playerName, msg)
--   对局中向全部或队伍频道发送 / 开头的短消息时，msg 为去掉 / 的字符串。例 /wave 2 得到 "wave 2"。
--   仅接收 1 到 45 字节的许可字符，适合英数短指令。此通道不是私密通信，不要发送敏感信息。

-- §20.08  onUserBtnChoiceDialogEvent(playerName, choice, dialogId)
--   七项选择框点击。choice 为界面上报的按钮编号，随后才是打开窗口时设置的 dialogId。

-- §20.09  onUserLongTextDialogEvent(playerName, choice, dialogId)
--   长文本窗点击。choice 为按钮编号，dialogId 用来区分窗口。

-- §20.10  onUnitTopBtnClickEvent(playerName, unitId)
--   点击单位头顶按钮，unitId 是对象编号。处理时重新确认单位存在及控制权。

-- §20.11  onCenterTopBtnClickEvent(playerName, index, shift)
--   点击顶部中央按钮，index 为槽位，第三项 1 表示按下 Shift，0 表示没有按下。

-- §20.12  onCustomBtnClickEvent(playerName, index, left)
--   点击自定义按钮，index 是控件编号，第三项 1 表示左键，0 表示非左键。
--   非负编号送入隔离地图脚本，负数编号送入对象脚本，避开 -1。部分 DLL 内置控件会先在本地处理。

-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- §21  版本差异、旧名与查阅资料

-- 对照范围
-- EnhancerCorona c9d6395，Lua/Ra3Lua.cpp 负责选择环境，Lua/LuaExtRegistry.cpp
-- 的 doRegisterNewLuaFunc 决定注册名，Lua/LuaFuncExt.h 负责通用参数检查及返回值封装。
-- 共 193 个通用包装入口和 18 个直接操作 Lua 栈的入口。批量、ForPlayer 等不同注册名分别列出。
-- C++ 的 version >= 5 注册条件在此版本已注释。已标出的 v3+、v4+ 条件仍有效。
-- 地图 UI 的实际效果还取决于配套资源。本文基于源码与 RA3E 工程核对，未逐项实机测试。
--
-- 版本和旧名
-- 地编百科「LuaAPI-EnhancerCorona」通用一节的示例中还可见 exPlayerGetSelectedObjects。
-- 本版 Lua 注册表使用 exPlayerGetSelectedObjectIds，未注册前一拼法。
-- https://www.yuque.com/muzeqaq/ra3mapwiki/eksx1whrfix7tlno#u6ec4d191
-- 按名称自行查文档时请保留原大小写，例如 exIsLooseOreEnable、exIsCoronaPVEEnabled。
-- exTiberiumCrystalObjectGetLeftBoxes 与 exTiberiumCrystalGetLeftBoxes 的无效输入行为不同，
-- 不要把它们看作别名。创建按钮和创建图片也共用部分实现，具体区别见第 15 节。
--
-- 容易误认的接口
-- exGetPlayerNickNameByScriptName、exObjectGetValue、exCreateVirtualObject 以及注释中的
-- exGameObjectUpdateAttrInfo 和 exThingTemplateUpdateAttrInfo 等未在此版注册。
-- onStructureSellEvent 有独立实现，但没有确认它在本版启用。不要依赖它触发。
-- 房间设置里的 Enhancer#Query#… 是界面查询命令，不能直接当作地图 Lua 函数。
-- 读取 PvE 和散矿使用第 01 节的两个查询。此注册表没有同类的禁超武状态查询。
--
-- 延伸阅读
-- docs/lua.md  地图编辑器里的 Lua 动作与脚本环境
-- docs/examples/Examples.lua  RA3LuaBridge 对象、过滤器与其他函数
-- docs/configuration.md  DLL 选项、规则值和配套资源
-- tools/RULE-CONTROLS.md  恢复扩展设置中隐藏的入口
