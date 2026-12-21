// 由 RA3LuaBridge 的 performanceStatisticsApt 选项加载。面板每帧通过
// LanyiRa3LuaGetPerformance 读取统计数据。只有收到 luaAvg 时才显示细分耗时。
class scripts.Script {
    public function Script(apt: MovieClip, textField: TextField) {
        var logicDurationBuffer = createCircularBuffer(30);
        var renderDurationBuffer = createCircularBuffer(30);

        apt.onEnterFrame = function() {
            // var xAlphaScale: Number = 1 - (apt._xmouse - 150) / 250;
            // var yAlphaScale: Number = 1 - (apt._ymouse - 150) / 350;
            // var alphaScale: Number = Math.min(xAlphaScale, yAlphaScale);
            // apt._alpha = 100 * Math.max(0.2, Math.min(alphaScale, 1));
            if (_level0.hud && _level0.hud.content && _level0.hud.content.main) {
                if (!_level0.hud.content.main._visible || _level0.hud.content.main._alpha < 10) {
                    apt._visible = false;
                }
                else {
                    apt._visible = true;
                }
            }

            var data = new Object();
            loadVariables("LanyiRa3LuaGetPerformance", data);

            var text: String = "";
            text += "帧率：" + format(data.fps) + " FPS\n";
            if (ParseNumber(data.logicFrame) === 0) {
                text += "更新耗时：" + format(data.logic) + " 毫秒\n";
                text += "渲染耗时：" + format(data.render) + " 毫秒\n";
            }
            else {
                logicDurationBuffer.pushIfNewFrame(data.logic, data.logicFrame);
                var renderMs: String = String(ParseNumber(data.render) * 1000);
                renderDurationBuffer.push(renderMs);

                text += "逻辑平均耗时：" + format(logicDurationBuffer.average()) + " 毫秒，最新：" + format(data.logic) + " 毫秒\n";
                text += "渲染平均耗时：" + format(renderDurationBuffer.average()) + " 毫秒，最新：" + format(renderMs) + " 毫秒\n";
            }
            text += "当前物体总数：" + format(data.objects) + "\n";
            text += "当前单位/建筑总数：" + format(data.units) + " / " + format(data.structures) + "\n";
            text += "逻辑帧：" + format(data.logicFrame) + "\n";
            if (data.luaAvg !== undefined) {
                text += "Lua 平均耗时：" + format(data.luaAvg) + " ms，最新：" + format(data.luaLast) + " ms\n";
                text += formatAll(data, "FireWeaponUpdate ", "fireWeaponUpdate");
                text += formatAll(data, "WeaponSetUpdate ", "weaponSetUpdate");
                text += formatAll(data, "UnitAiUpdate ", "unitAiUpdate");
                text += formatAll(data, "索敌", "targetChooserUpdate");
                text += formatAll(data, "贝塞尔更新", "bezierUpdate");
                text += formatAll(data, "贝塞尔爆炸", "bezierDetonate");
                text += "AI 平均/最新：" + format(data.theAiAvg) + " ms / " + format(data.theAiLast) + " ms\n";
                text += "PartitionManager 平均/最新：" + format(data.partitionManagerAvg) + " ms / " + format(data.partitionManagerLast) + " ms\n";
                text += "地编脚本 平均/最新：" + format(data.scriptEngineAvg) + " ms / " + format(data.scriptEngineLast) + " ms\n";
                text += "碰撞检测 平均/最新：" + format(data.collisionManagerAvg) + " ms / " + format(data.collisionManagerLast) + " m's\n";
            }

            textField.text = text;
        }
    }

    private static function ParseNumber(s: String): Number {
        // RA3 对 3e-04 等科学计数法的字符串需要单独处理。
        var indexOfE = s.indexOf("e");
        if (indexOfE !== -1 && indexOfE + 2 < s.length) {
            var sign: Number = 1;
            if (s.charAt(indexOfE + 1) === "-") {
                sign = -1;
            }
            else if (s.charAt(indexOfE + 1) === "+") {
                sign = 1;
            }
            else {
                return Number(s);
            }
            var base: Number = Number(s.substring(0, indexOfE));
            var exponentText: String = s.substring(indexOfE + 2);
            // remove leading zeros: "08" -> "8"
            while (exponentText.length > 1 && exponentText.charAt(0) === "0") {
                exponentText = exponentText.substring(1);
            }
            var exponent: Number = Number(exponentText);
            return base * Math.pow(10, sign * exponent);
        }
        return Number(s);
    }

    private static function formatAll(data: Object, prefix: String, key: String): String {
        prefix += "平均/最新：" + format(data[key + "Avg"]) + " ms / " + format(data[key + "Last"]) + " ms";
        if (data[key + "Slowest"] !== undefined) {
            if (data[key + "Slowest"] != "0") {
                var percent: Number = ParseNumber(data[key + "SlowestPercentage"]) * 100;
                prefix += "，最慢单位：" + data[key + "Slowest"] + " (" + format(String(percent)) + "%)";
            }
        }
        prefix += "\n";
        return prefix;
    }

    private static function format(stringValue: String): String {
        var value: Number = ParseNumber(stringValue);
        if (isNaN(value)) {
            return "NaN";
        }
        var text: String = "" + value;
        if (text.indexOf("e-") !== -1) {
            text = "0"; // 避免出现 1e-6 这种情况，直接显示 0
        }
        // 干掉太精确的小数
        var dotIndex = text.indexOf(".");
        if (dotIndex != -1 && text.length - dotIndex > 2) {
            text = text.substring(0, dotIndex + 2);
        }
        return text;
    }

    private static function createCircularBuffer(capacity: Number): Object {
        var buffer: Object = {
            capacity: capacity,
            data: new Array(capacity),
            previousIndex: 0,
            index: 0,
            size: 0,
            lastLogicalFrame: 0,
            push: function(stringValue: String): Void {
                var value: Number = ParseNumber(stringValue);
                if (isNaN(value)) {
                    return;
                }
                if (this.size < this.capacity) {
                    this.data[this.size] = value;
                    this.previousIndex = this.size;
                    this.size++;
                } else {
                    this.data[this.index] = value;
                    this.previousIndex = this.index;
                    this.index = (this.index + 1) % this.capacity;
                }
            },
            pushIfNewFrame: function(stringValue: String, stringFrame: String): Void {
                var value: Number = ParseNumber(stringValue);
                var frame: Number = ParseNumber(stringFrame);
                if (isNaN(value) || isNaN(frame)) {
                    return;
                }
                if (frame !== this.lastLogicalFrame) {
                    this.push(value);
                    this.lastLogicalFrame = frame;
                }
                else {
                    if (value > this.data[this.previousIndex]) {
                        this.data[this.previousIndex] = value;
                    }
                }
            },
            average: function(): Number {
                var sum: Number = 0;
                for (var i = 0; i < this.size; i++) {
                    sum += this.data[i];
                }
                return sum / this.size;
            }
        }
        return buffer;
    }
}
