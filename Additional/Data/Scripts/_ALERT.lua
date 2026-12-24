-- 对象脚本的报错提示。只在出错时访问界面，点击标题可隐藏本局提示。
if _ALERT_Data then return end

_ALERT_Data = {
    Show = function(self, msg)
        -- 第 0 帧界面还在加载，此时只走游戏原有的错误处理。
        local frame = GetFrame()
        if not frame or frame <= 0 or not exCreateCustomText or not InvokeAptFunction then return end

        -- 连续报错时保留第一条完整调用栈，最多每秒刷新一次。
        if self.lastFrame and frame >= self.lastFrame and frame - self.lastFrame < 15 then return end
        self.lastFrame = frame

        local hud = "_level0.hud.enhancerAptImpl"
        if not self.initialized then
            exCreateCustomText({
                Index = -999, Content = "", X = 50, Y = 50,
                Color = HexToUInt32("0xFFFF00"), Size = 15, AlignX = "left", AlignY = "top",
            })
            InvokeAptFunction(hud, "CustomTextIsErrorMessage", "-999",
                "$APTINGAME:LUAERRORDESC", tostring(HexToUInt32("0xFF4030")))
            self.initialized = 1
        end

        -- APT 用 & 分隔格式指令，并根据第一行的宽度排版。
        local text = gsub(tostring(msg), "&", "＆")
        local split = strfind(text, "\n", 1, 1) or (strlen(text) + 1)
        local padded = strsub(text, 1, split - 1) .. strrep(" ", 256) .. strsub(text, split)
        InvokeAptFunction(hud, "SetErrorMessage", format("[Frame %d] %s", frame, padded))
    end,
}

local previous = _ALERT
function _ALERT(msg)
    local state = _ALERT_Data
    if state.busy then return end
    state.busy = 1
    call(state.Show, { state, msg }, "x")
    if tag(%previous) == tag(_ALERT) then %previous(msg) end
    state.busy = nil
end
