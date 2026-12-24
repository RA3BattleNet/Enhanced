# 给测试地图加一个报错栏

一波增援没来，错误信息说 `unit` 是空值。地图上有好几处都在用这个变量，怎么知道是哪一处？看调用栈，就能从出错的函数一路找到触发它的地编脚本。

下面的例子在屏幕左侧显示第一条错误，留出约十秒供你阅读或截图。这期间的新错误不会把它顶掉，也不会占用聊天和任务消息的位置。

## 开局时创建文字控件

这个例子用到 EnhancerCorona 的[自定义屏幕文字](EnhancerCorona.lua#L1396)。按[显示第一条消息](../lua.md#在地图中显示第一条消息)的方式添加地编动作。每段代码各占一个 **Display message and pause** 动作，保留开头的 `#!ra3luabridge` 和空格。

开局几秒后，依次执行下面三个动作，整局只执行一次。先选一个地图没用过的文字编号（这里用 `731`），再摆好报错栏，最后让 `_ALERT` 记下出错的帧号和原文。

```text
#!ra3luabridge MapErrors = {id = 731, duration = 150, previous = _ALERT}
```

```text
#!ra3luabridge exCreateCustomText({Index = MapErrors.id, Content = "", X = 50, Y = 230, Color = 16776960, Size = 15, AlignX = "left", AlignY = "top"})
```

```text
#!ra3luabridge function _ALERT(msg) local e = MapErrors if not e.frame then e.frame = GetFrame() e.pending = msg end if e.previous then e.previous(msg) end end
```

## 用地图自己的定时脚本刷新

把下面两个动作依次放进每秒执行一次的脚本。没有现成的定时脚本时，可以在开局设置一个一秒倒计时，倒计时结束时执行下面两个动作，再重设同一个倒计时。记得取消勾选“执行成功后停用”。

第一个动作把错误和调用栈一起写进文字控件。第二个动作在时间到了以后清空文字，准备显示下一条错误。

```text
#!ra3luabridge local e = MapErrors if e and e.pending then local s = gsub(e.pending, "&", "[amp]") exCustomTextUpdateText(e.id, "[Map "..e.frame.."]"..strrep(" ", 160).."\n"..s) e.pending = nil end
```

```text
#!ra3luabridge local e = MapErrors if e and e.frame and GetFrame() - e.frame >= e.duration then exCustomTextUpdateText(e.id, "") e.frame = nil end
```

想多留一点时间，把 `duration` 从 `150` 改为 `300`，就能看约二十秒。位置和字号可以调整 `X`、`Y` 和 `Size`，也可以把文字送到地图已有的[自定义界面](EnhancerCorona.lua#L1396)。

## 试着找一次错误

在报错栏创建后，让名为 `WaveFunctions` 的地编脚本执行下面两个动作。

```text
#!ra3luabridge function CheckTarget(unit) local hp = unit.health end
```

```text
#!ra3luabridge function StartWave() CheckTarget(nil) end
```

再用另一条名为 `SpawnUnits` 的地编脚本调用它。

```text
#!ra3luabridge StartWave()
```

报错栏会提示 `unit` 是空值。从调用栈的第一行往下看，就能还原发生了什么。

1. `CheckTarget` 在读取 `unit.health` 时出错。
2. `StartWave` 调用它时传入了 `nil`。这两个函数都定义在 `WaveFunctions` 里。
3. 最初调用 `StartWave` 的地编脚本是 `SpawnUnits`。

模组启用详细地编信息（`isolatedLuaStateWithDetailedContext`）后，调用栈会标出地编脚本名。在 `RA3LuaBridge~WB/SpawnUnits/True` 中，`SpawnUnits` 是脚本名，`True` 表示条件成立时执行的那组动作。地编动作经常只有一行，这时脚本名和函数名比行号更有用。测试结束后可以删掉这两条故意报错的脚本。发布地图前，停用报错栏的初始化和刷新动作即可。
