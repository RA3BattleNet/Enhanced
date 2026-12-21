-- 注意：
-- 第0帧游戏尚未加载完毕，游戏AptUI仍在另外一个线程执行，此时执行UI相关函数会导致崩溃
-- 所以这里的代码最好等到第1帧再执行

if _ALERT_Data then
    -- already initialized, do nothing
    return
end

_ALERT_Data = {
    MaxMessages = 5,
    MessageDurationInFrames = 10 * 15, -- 10 seconds at 15 FPS,
    _data = {},
    _uiInitialized = false,
    -- 由外部调用以添加报错信息
    AddMessage = function(self, msg)
        msg = tostring(msg)
        local frame = GetFrame() or 0
        -- replace all '&' inside message to full-width '＆' to avoid issues
        msg = gsub(msg, "&", "＆")
        self:RemoveOldMessages(self.MaxMessages - 1)
        tinsert(self._data, { M = msg, F = frame })
    end,
    RemoveOldMessages = function(self, maxMessagesToKeep)
        local oldestAllowedFrame = (GetFrame() or 0) - self.MessageDurationInFrames
        local data = self._data
        local i = 1
        local n = getn(data)
        while i <= n do
            -- remove if:
            -- 1. message is too old
            -- 2. we have too many messages
            if n > maxMessagesToKeep or data[i].F < oldestAllowedFrame then
                tremove(data, i)
                n = getn(data)
            else
                i = i + 1
            end
        end
    end,
    ShowMessages = function(self)
        local data = self._data
        local text = ""
        for i = 1, getn(self._data), 1 do
            local message = tostring(data[i].M)
            local frame = tonumber(data[i].F) or 0
            -- for each message, prepend "Frame <frame number>"
            -- also, the first line of first message needs to have a lot of spaces
            -- before newline, to trigger APT autosize
            if i == 1 then
                -- modify first line
                local firstLineEnd = strfind(message, "\n", 1, 1)
                if firstLineEnd then
                    local firstLine = strsub(message, 1, firstLineEnd - 1)
                    local restOfMessage = strsub(message, firstLineEnd)
                    text = format("[Frame %d] %s%s%s", frame, firstLine, strrep(" ", 256), restOfMessage)
                else
                    text = format("[Frame %d] %s%s", frame, message, strrep(" ", 256))
                end
            else
                text = text .. format("\n[Frame %d] %s", frame, message)
            end
        end
        if self._uiInitialized then
            InvokeAptFunction("_level0.hud.enhancerAptImpl",
                "SetErrorMessage",
                text
            )
        end
    end,
    -- 由外部调用以更新显示
    Update = function(self)
        if not self._uiInitialized then
            self:InitializeUI()
        end
        if getn(self._data) > 0 then
            self:RemoveOldMessages(self.MaxMessages)
            self:ShowMessages()
        end
    end,
    InitializeUI = function()
        if _ALERT_Data._uiInitialized then
            return
        end
        if GetFrame() == 0 then
            -- 游戏尚未加载完毕，等到第1帧再初始化UI
            return
        end
        _ALERT_Data._uiInitialized = true
        -- 创建自定义文本用于显示报错信息
        exCreateCustomText({
            Index = -999,
            Content = "",
            X = 50,
            Y = 50,
            Color = HexToUInt32("0xFFFF00"),
            Size = 15,
            AlignX = "left",
            AlignY = "top",
        })
        -- 注册自定义文本为错误信息显示
        InvokeAptFunction("_level0.hud.enhancerAptImpl",
            "CustomTextIsErrorMessage",
            "-999",
            "$APTINGAME:LUAERRORDESC",
            tostring(HexToUInt32("0xFF4030"))
        )
    end,
}


-- 替换默认 _ALERT 函数
local PreviousLuaAlertFunction = _ALERT
function _ALERT(msg)
	_ALERT_Data:AddMessage(msg)
    _ALERT_Data:ShowMessages()
	local previousAlert = %PreviousLuaAlertFunction
	if tag(previousAlert) == tag(_ALERT) then
		previousAlert(msg)
	end
end