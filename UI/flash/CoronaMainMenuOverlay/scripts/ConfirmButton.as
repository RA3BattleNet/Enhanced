class scripts.ConfirmButton {
    private static var NORMAL: Number = 0;
    private static var HOVER: Number = 1;
    private static var PRESS: Number = 2;

    private var _movie: MovieClip;
    private var _text: TextField;
    private var _color: Number;
    private var _lightColor: Number;
    private var _darkColor: Number;
    private var _button: Button;
    private var _status: Number;
    private var _disabled: Boolean;

    public function ConfirmButton(movie: MovieClip) {
        _movie = movie;
        _button = _movie.hitRegion;
        _text = _movie.text;
        _color = 0xF2DC82;
        _lightColor = 0xFFFFFF;
        _darkColor = 0x808080;
        _status = NORMAL;
        _disabled = true;
    }

    public function init(enabled: Boolean): Void {
        var copy: TextFormat = new TextFormat("Red Alert Extended", 24);
        copy.bold = true;
        _text.setTextFormat(copy);
        _text.setNewTextFormat(copy);
        _text.textColor = _color;
        _button.onRollOver = bind(function() {
            _status = HOVER;
            update();
        });
        _button.onPress = bind(function() {
            _status = PRESS;
            update();
        });
        _button.onRollOut = bind(function() {
            _status = NORMAL;
            update();
        });
        setEnabled(enabled);
    }

    public function setEnabled(v: Boolean): Void {
        _disabled = !v;
        update();
    }

    public function setText(t: String): Void {
        _text.text = t + "&Outline";
    }

    public function setHandler(f: Function): Void {
        _button.onRelease = bind(function() {
            if (_disabled) {
                return;
            }
            f();
        });
    }

    private function update(): Void {
        if (_disabled) {
            _movie.gotoAndStop("dark");
            _text.textColor = _darkColor;
            return;
        }
        _text.textColor = 0xFFEA80;
        switch (_status) {
            case NORMAL:
                _movie.gotoAndStop("normal");
                _text.textColor = _color;
                break;
            case HOVER:
                _movie.gotoAndStop("light");
                _text.textColor = _lightColor;
                break;
            case PRESS:
                _movie.gotoAndStop("dark");
                _text.textColor = _darkColor;
                break;
        }
    }

    private function bind(f: Function): Function {
        var self = this;
        return function() { f.call(self); };
    }
}