import scripts.ConfirmButton;

class scripts.CoronaMainMenuOverlay {
    private var _screen: MovieClip;
    private var _isInvalid: Boolean;
    private var _showUpdate: Boolean;
    private var _debugInfo: String;
    private var _title: TextField;
    private var _summary: TextField;
    private var _confirmButton: ConfirmButton;

    public function CoronaMainMenuOverlay(screen: MovieClip) {
        _screen = screen;
        _isInvalid = false;
        _debugInfo = "";

        var data = _root.lanyiTemporaryMainMenuOverlayData;
        delete _root.lanyiTemporaryMainMenuOverlayData;
        var previousEnterFrame = _screen.onEnterFrame;
        if (typeof(previousEnterFrame) === "function") {
            _screen.onEnterFrame = bind(function() {
                screen.onEnterFrame = previousEnterFrame;
                previousEnterFrame();
                this.frameDelayedInitialization();
            });
        }
        else {
            _screen.onEnterFrame = bind(function() {
                delete screen.onEnterFrame;
                this.frameDelayedInitialization();
            });
        }

        // RA3E 不拦截战役操作。旧 FLA 仍保留日冕的战役帧，入口只会请求版本检查。
        if (data === "CORONA_LAUNCHER_VERSION" && isCoronaLauncherOutdated()) {
            _screen.gotoAndStop("VersionWarning");
        }
        else {
            _isInvalid = true;
        }
    }

    public function frameDelayedInitialization(): Void {
        if (_isInvalid) {
            unloadSelf();
            return;
        }
        _summary = _screen.summary;
        initializeVersionWarning();
    }

    private function initializeVersionWarning(): Void {
        _title = _screen.mainTitle;
        // 正式 APT 在时间轴里设置了默认文案和布局。用原 FLA 重新发布时也要设置这些值。
        // 此时可能没有客户端，正文不能依赖扩展词表、脚本或插件。
        if (_showUpdate) {
            _title.text = "Update RA3BattleNet";
            _summary.text = "战网客户端版本过低。\r请更新战网平台后重新启动原版增强模组（RA3E）。\rYour RA3BattleNet client is out of date.\rUpdate the client and restart Red Alert 3 Enhanced.\rhttps://ra3battle.net/";
        }
        else {
            _title.text = "RA3BattleNet required";
            _summary.text = "未检测到战网客户端。\r请从红警3战网平台启动原版增强模组（RA3E）。\rRA3BattleNet was not detected.\rLaunch Red Alert 3 Enhanced from RA3BattleNet.\rhttps://ra3battle.net/";
        }
        _summary._y = 232;
        // 客户端加载前也要显示中英文。只为正文指定随包字体，标题和版本信息沿用原字体。
        var summaryFormat: TextFormat = new TextFormat("RA Menu SC", 24);
        summaryFormat.align = "center";
        _summary.setTextFormat(summaryFormat);
        if (_screen.debugInfo) {
            _screen.debugInfo.text = _debugInfo;
            _screen.debugInfo._alpha = 100;
            var debugFormat: TextFormat = new TextFormat();
            debugFormat.size = 16;
            debugFormat.align = "right";
            _screen.debugInfo.setTextFormat(debugFormat);
        }
        var titleFormat: TextFormat = new TextFormat("Red Alert Extended", 36);
        titleFormat.bold = true;
        _title.setTextFormat(titleFormat);

        _confirmButton = new ConfirmButton(_screen.confirmButton);
        _confirmButton.init(true);
        _confirmButton.setText("$APT:DISCONNECTQUITGAME");
        _confirmButton.setHandler(bind(this.exitGame));
    }

    private function exitGame(): Void {
        fscommand("CallGameFunction", "%ExitApplication");
        unloadSelf();
    }

    private function unloadSelf(): Void {
        _screen.removeMovieClip();
        delete _confirmButton;
        delete _summary;
        delete _title;
        delete _screen;
        // 删除全局构造函数，允许 APT 被回收。
        delete _global.scripts.CoronaMainMenuOverlay;
        delete _global.scripts.ConfirmButton;
    }

    private function isCoronaLauncherOutdated(): Boolean {
        var values: Object = new Object();
        loadVariables("LanyiRa3LuaGetDefines", values);
        var required: String = String(values.REQUIRED_CORONA_LAUNCHER_VERSION);
        var reported: String = String(values.CORONA_LAUNCHER_VERSION);
        var result: Number = compareVersions(required.split("."), reported.split("."));
        _showUpdate = result > 0;
        // 读取不到配置时不猜测最低版本。比较仍使用上面的原值。
        if (required === "" || required === "undefined" || required === "null") {
            required = "N/A (not supplied)";
            _showUpdate = false;
        }
        if (reported === "" || reported === "undefined" || reported === "null") {
            reported = "not reported";
            _showUpdate = false;
        }
        else {
            reported = "reported " + reported;
        }
        _debugInfo = "Corona DLL compat: min " + required + " | " + reported;
        return isNaN(result) || result > 0;
    }

    private function compareVersions(v1: Array, v2: Array): Number {
        var length: Number = Math.min(v1.length, v2.length);
        var i: Number = 0;
        while (i < length) {
            var result: Number = Number(v1[i]) - Number(v2[i]);
            if (result !== 0) {
                return result;
            }
            i = i + 1;
        }
        return v1.length - v2.length;
    }

    private function bind(f: Function): Function {
        var self = this;
        return function() { f.call(self); };
    }
}
