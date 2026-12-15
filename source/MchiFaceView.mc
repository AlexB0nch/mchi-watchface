import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Типы полей. Номера совпадают со списком FIELDS в tools/make_settings.py.
enum {
    F_OFF = 0,
    F_HR = 1,
    F_STEPS = 2,
    F_CALORIES = 3,
    F_BODY_BATTERY = 4,
    F_STRESS = 5,
    F_BATTERY = 6,
    F_DISTANCE = 7,
    F_FLOORS = 8,
    F_ACTIVE_MIN = 9,
    F_RECOVERY = 10,
    F_TEMPERATURE = 11,
    F_NOTIFICATIONS = 12,
    F_MCHI_READINESS = 13,
    F_SECONDS = 14,
    F_WEEK_KM = 15,
    F_RACE_DAYS = 16,
    F_LAST_SCORE = 17
}

// Циферблат «Тропа»: слева время, справа панель МЧИ, между ними дорога недели.
class MchiFaceView extends WatchUi.WatchFace {

    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    private const RIGHT = Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER;
    private const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

    private var _w = 0;
    private var _lowPower = false;   // часы «спят» (рука опущена)
    private var _burnIn = false;     // AMOLED: в Always On нужна защита от выгорания

    // Шрифты, картинки, строки
    private var _timeFont = null;
    private var _aodFont = null;
    private var _small = null;
    private var _medium = null;
    private var _large = null;
    private var _xl = null;
    private var _sloganFont = null;
    private var _elephant = null;

    // Тексты на выбранном языке, порядок — в tools/make_settings.py (FACE)
    private var _str = {};
    private var _captions = [];
    private var _raceWords = [];
    private var _days = [];
    private var _months = [];

    // Фон, время и дорога меняются раз в минуту, поэтому рисуются один раз в память
    // (_scene) и каждую секунду просто копируются на экран.
    private var _road = null;
    private var _scene = null;
    private var _sceneKey = "";

    // Настройки
    private var _accent = MchiTheme.LIME;
    private var _accentTo = MchiTheme.LIME;
    private var _roadColor = MchiTheme.ORANGE;
    private var _roadTo = MchiTheme.ORANGE;
    private var _gradient = true;
    private var _bg = 0x000000;
    private var _fields = [F_HR, F_BODY_BATTERY, F_LAST_SCORE, F_RACE_DAYS];
    private var _showSlogan = true;
    private var _showElephant = true;
    private var _demo = false;

    function initialize() {
        WatchFace.initialize();
        loadSettings();
    }

    function onLayout(dc as Dc) as Void {
        _w = dc.getWidth();
        var ds = System.getDeviceSettings();
        _burnIn = (ds has :requiresBurnInProtection) && ds.requiresBurnInProtection;

        _road = new MchiRoad(_w);
        _elephant = WatchUi.loadResource(Rez.Drawables.Elephant);
        _aodFont = WatchUi.loadResource(Rez.Fonts.AodFont);
        _small = vector(MchiTheme.SIZE_SMALL, Graphics.FONT_XTINY);
        _medium = vector(MchiTheme.SIZE_MEDIUM, Graphics.FONT_XTINY);
        _large = vector(MchiTheme.SIZE_LARGE, Graphics.FONT_TINY);
        _xl = vector(MchiTheme.SIZE_XL, Graphics.FONT_MEDIUM);
        _sloganFont = vector(MchiTheme.SIZE_SLOGAN, null);
    }

    private function vector(size, fallback) {
        var f = Graphics.getVectorFont({
            :face => ["RobotoCondensedBold", "RobotoCondensedRegular"],
            :size => (_w * size + 0.5).toNumber()
        });
        return f != null ? f : fallback;
    }

    // ------------------------------------------------------------------
    // Настройки
    // ------------------------------------------------------------------

    function loadSettings() as Void {
        var panel = readNumber("AccentColor", 0);
        var road = readNumber("RoadColor", 3);
        _accent = pick(MchiTheme.ACCENTS, panel);
        _accentTo = pick(MchiTheme.ACCENTS_TO, panel);
        _roadColor = pick(MchiTheme.ACCENTS, road);
        _roadTo = pick(MchiTheme.ACCENTS_TO, road);
        _gradient = readBool("Gradients", true);
        _bg = pick(MchiTheme.BACKGROUNDS, readNumber("BgStyle", 0));
        _fields = [
            readNumber("Field1", F_HR),
            readNumber("Field2", F_BODY_BATTERY),
            readNumber("Row1", F_LAST_SCORE),
            readNumber("Row2", F_RACE_DAYS)
        ];
        _showSlogan = readBool("ShowSlogan", true);
        _showElephant = readBool("ShowElephant", true);
        _demo = readBool("DemoData", false);

        // Шрифт времени: 0 — спортивный Saira, 1 — системный Garmin.
        if (readNumber("TimeFontStyle", 0) == 0) {
            _timeFont = WatchUi.loadResource(Rez.Fonts.TimeFont);
        } else {
            _timeFont = Graphics.FONT_NUMBER_THAI_HOT;
        }
        loadLanguage(readNumber("Language", 0));
        _sceneKey = "";
    }

    // 0 — как на часах, 1 — русский, 2 — английский.
    private function loadLanguage(choice) {
        var ru = choice == 1
            || (choice == 0 && System.getDeviceSettings().systemLanguage == System.LANGUAGE_RUS);
        var s = split(WatchUi.loadResource(ru ? Rez.Strings.FaceRu : Rez.Strings.FaceEn), "|");
        _str = {
            :sloganTop => s[0], :sloganBottom => s[1], :plan => s[2], :rest => s[3],
            :week => s[4], :km => s[5], :mi => s[6]
        };
        _captions = split(s[7], ",");
        _raceWords = split(s[8], ",");
        _days = split(s[9], ",");
        _months = split(s[10], ",");
    }

    private function readNumber(key, def) {
        var v = Application.Properties.getValue(key);
        return (v instanceof Number) ? v : def;
    }

    private function readBool(key, def) {
        var v = Application.Properties.getValue(key);
        return (v instanceof Boolean) ? v : def;
    }

    private function pick(list, idx) {
        return list[(idx < 0 || idx >= list.size()) ? 0 : idx];
    }

    // ------------------------------------------------------------------
    // Отрисовка
    // ------------------------------------------------------------------

    function onUpdate(dc as Dc) as Void {
        dc.setAntiAlias(true);
        var clock = System.getClockTime();
        var hm = timeStrings(clock);

        if (_lowPower && _burnIn) {
            drawAlwaysOn(dc, clock, hm);
            return;
        }

        var feed = freshFeed();
        drawScene(dc, weekProgress(feed), hm);
        if (_showSlogan && _sloganFont != null) {
            drawSlogan(dc);
        }
        drawLeft(dc, clock, feed);
        drawPanel(dc, clock, feed);
    }

    // Фон, цифры времени и дорога со слоником: цифры чуть заходят под дорогу.
    private function drawScene(dc, frac, hm) {
        var key = (frac * 100).toNumber() + "|" + hm[0] + hm[1];
        if (!key.equals(_sceneKey)) {
            _sceneKey = key;
            try {
                if (_scene == null) {
                    _scene = Graphics.createBufferedBitmap({ :width => _w, :height => _w }).get();
                }
                var sdc = _scene.getDc();
                sdc.setAntiAlias(true);
                paintScene(sdc, frac, hm);
            } catch (ex) {
                _scene = null;   // не хватило графической памяти — рисуем прямо на экран
            }
        }
        if (_scene != null) {
            dc.drawBitmap(0, 0, _scene);
        } else {
            paintScene(dc, frac, hm);
        }
    }

    private function paintScene(dc, frac, hm) {
        _road.drawBackground(dc, _bg, _accent, _gradient, _accentTo);
        var x = _w * MchiTheme.X_TIME;
        put(dc, x, _w * MchiTheme.Y_HOURS, _timeFont, hm[0], MchiTheme.WHITE, RIGHT);
        put(dc, x, _w * MchiTheme.Y_MINUTES, _timeFont, hm[1], _accent, RIGHT);
        _road.drawRoad(dc, frac, _roadColor, _gradient ? _roadTo : null, _showElephant ? _elephant : null);
    }

    // Доля недели по км из плана МЧИ, а без него — доля цели по шагам за день.
    private function weekProgress(feed) {
        var frac = null;
        if (hasWeek(feed)) {
            frac = MchiData.ratio(feed["wkDone"] != null ? feed["wkDone"] : 0.0, feed["wkPlan"]);
        } else {
            var info = ActivityMonitor.getInfo();
            frac = MchiData.ratio(info.steps, info.stepGoal);
        }
        if (frac == null || frac < 0) {
            return 0.0;
        }
        return frac > 1.0 ? 1.0 : frac;
    }

    private function hasWeek(feed) {
        return feed != null && feed["wkPlan"] != null && feed["wkPlan"] > 0;
    }

    private function drawSlogan(dc) {
        var c = _w / 2;
        var r = _w * MchiTheme.SLOGAN_RADIUS;
        dc.setColor(MchiTheme.SLOGAN, Graphics.COLOR_TRANSPARENT);
        dc.drawRadialText(c, c, _sloganFont, _str[:sloganTop], CENTER, MchiTheme.SLOGAN_TOP, r,
            Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE);
        dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
        dc.drawRadialText(c, c, _sloganFont, _str[:sloganBottom], CENTER, MchiTheme.SLOGAN_BOTTOM, r,
            Graphics.RADIAL_TEXT_DIRECTION_COUNTER_CLOCKWISE);
    }

    // --- Левая половина: день недели, дата, два поля под временем ---

    private function drawLeft(dc, clock, feed) {
        var x = _w * MchiTheme.X_DATE;
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var day = weekday(info);
        var font = dc.getTextWidthInPixels(day, _large) > _w * MchiTheme.DATE_WIDTH ? _medium : _large;
        put(dc, x, _w * MchiTheme.Y_WEEKDAY, font, day, MchiTheme.WHITE, CENTER);
        put(dc, x, _w * MchiTheme.Y_DATE, _medium, dayMonth(info), MchiTheme.TEXT_2, CENTER);
        drawField(dc, _w * MchiTheme.X_FIELD_1, _fields[0], clock, feed);
        drawField(dc, _w * MchiTheme.X_FIELD_2, _fields[1], clock, feed);
    }

    private function weekday(info) {
        return _days[(info.day_of_week - 1) % 7];
    }

    private function dayMonth(info) {
        return info.day + " " + _months[(info.month - 1) % 12];
    }

    // Пульс и Body Battery — со значком, остальное — с подписью под числом.
    private function drawField(dc, x, type, clock, feed) {
        var value = fieldValue(type, clock, feed);
        if (value == null) {
            return;
        }
        var y = _w * MchiTheme.Y_FIELDS;
        if (type == F_HR || type == F_BODY_BATTERY) {
            var icon = _w * 0.048;
            var gap = _w * 0.010;
            var left = x - (icon + gap + dc.getTextWidthInPixels(value, _large)) / 2;
            if (type == F_HR) {
                drawHeart(dc, left + icon / 2, y, icon);
            } else {
                drawBolt(dc, left + icon / 2, y, icon);
            }
            put(dc, left + icon + gap, y, _large, value, MchiTheme.WHITE, LEFT);
        } else {
            put(dc, x, y - _w * 0.010, _large, value, MchiTheme.WHITE, CENTER);
            put(dc, x, y + _w * 0.044, _small, _captions[type], MchiTheme.TEXT_2, CENTER);
        }
    }

    private function drawHeart(dc, x, y, s) {
        dc.setColor(MchiTheme.MAGENTA, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - s * 0.23, y - s * 0.14, s * 0.27);
        dc.fillCircle(x + s * 0.23, y - s * 0.14, s * 0.27);
        dc.fillPolygon([[x - s * 0.46, y + s * 0.01], [x + s * 0.46, y + s * 0.01], [x, y + s * 0.5]]);
    }

    private function drawBolt(dc, x, y, s) {
        dc.setColor(MchiTheme.CYAN, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [x + s * 0.12, y - s * 0.55], [x - s * 0.34, y + s * 0.1], [x - s * 0.02, y + s * 0.1],
            [x - s * 0.12, y + s * 0.55], [x + s * 0.34, y - s * 0.1], [x + s * 0.02, y - s * 0.1]
        ]);
    }

    // --- Правая половина: панель МЧИ ---

    private function drawPanel(dc, clock, feed) {
        var ink = MchiTheme.INK_900;
        var dim = MchiColor.mix(panelColor(), ink, 0.74);

        if (_sloganFont != null) {
            dc.setColor(ink, Graphics.COLOR_TRANSPARENT);
            dc.drawRadialText(_w / 2, _w / 2, _medium, "mchi.site", CENTER, MchiTheme.SITE_ANGLE,
                _w * MchiTheme.SITE_RADIUS, Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE);
        }
        if (feed != null) {
            drawMchi(dc, clock, feed, ink, dim);
        } else {
            drawMetrics(dc, clock, ink, dim);
        }
        drawBattery(dc, ink);
    }

    // Средний цвет панели: от него считаются подписи и линии.
    private function panelColor() {
        return _gradient ? MchiColor.mix(_accent, _accentTo, 0.5) : _accent;
    }

    // Без данных МЧИ: пять крупных метрик часов столбиком.
    private function drawMetrics(dc, clock, ink, dim) {
        var types = [F_STEPS, F_DISTANCE, F_CALORIES, withData(_fields[2], null), withData(_fields[3], null)];
        for (var i = 0; i < types.size(); i++) {
            var at = MchiTheme.METRICS[i];
            var value = types[i] == F_STEPS ? stepsText() : fieldValue(types[i], clock, null);
            if (value == null) {
                continue;
            }
            // Числа выровнены по правому краю, подписи — в столбик справа от них.
            var font = value.length() > 4 ? _large : _xl;
            put(dc, at[0] * _w, at[1] * _w, font, value, ink, RIGHT);
            put(dc, (at[0] + 0.016) * _w, (at[1] + 0.010) * _w, _small, caption(types[i], null), dim, LEFT);
        }
    }

    private function drawMchi(dc, clock, feed, ink, dim) {
        var x = _w * MchiTheme.X_PANEL;
        dc.setColor(MchiColor.mix(panelColor(), ink, 0.35), Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(_w * 0.625, _w * MchiTheme.Y_LINE_1, _w * 0.935, _w * MchiTheme.Y_LINE_1);
        dc.drawLine(_w * 0.620, _w * MchiTheme.Y_LINE_2, _w * 0.930, _w * MchiTheme.Y_LINE_2);

        drawChips(dc, feed);
        drawToday(dc, x, feed, ink);

        // Неделя: «24 /42 км», ниже номер недели плана.
        if (hasWeek(feed)) {
            var label = _str[:week];
            if (feed["wkIdx"] != null && feed["wkTotal"] != null) {
                label += " " + feed["wkIdx"].toNumber() + "/" + feed["wkTotal"].toNumber();
            }
            pair(dc, x, _w * MchiTheme.Y_WEEK, _xl, (feed["wkDone"] != null ? feed["wkDone"] : 0.0).format("%.0f"), ink,
                _medium, "/" + feed["wkPlan"].format("%.0f") + " " + _str[:km], ink);
            put(dc, x, _w * MchiTheme.Y_WEEK_LABEL, _small, label, dim, CENTER);
        } else {
            drawRow(dc, x, _w * MchiTheme.Y_WEEK, F_STEPS, clock, feed, ink, dim);
        }

        drawRow(dc, x, _w * MchiTheme.Y_ROW_1, withData(_fields[2], feed), clock, feed, ink, dim);
        drawRow(dc, _w * MchiTheme.X_ROW_2, _w * MchiTheme.Y_ROW_2, withData(_fields[3], feed), clock, feed, ink, dim);
    }

    // Индикаторы: Intervals, Garmin, план на следующую неделю.
    // Контур — всё в порядке, бледный — нет данных, оранжевая заливка — внимание, красная — ошибка.
    private function drawChips(dc, feed) {
        var items = [["I", feed["iv"]], ["G", feed["gm"]], [_str[:plan], feed["next"]]];
        var h = _w * 0.060;
        var pad = _w * 0.019;
        var gap = _w * 0.010;
        var widths = [0, 0, 0];
        var total = -gap;
        for (var i = 0; i < 3; i++) {
            widths[i] = dc.getTextWidthInPixels(items[i][0], _small) + pad * 2;
            total += widths[i] + gap;
        }
        var x = _w * MchiTheme.X_CHIPS - total / 2;
        var y = _w * MchiTheme.Y_CHIPS;
        dc.setPenWidth(2);
        for (var i = 0; i < 3; i++) {
            var state = items[i][1];
            var text = MchiTheme.INK_900;
            var fill = null;
            if (state == null || state.equals("off") || state.equals("none")) {
                text = MchiColor.mix(panelColor(), text, 0.45);
            } else if (state.equals("error")) {
                fill = MchiTheme.SIGNAL;
                text = MchiTheme.WHITE;
            } else if (!state.equals("ok") && !state.equals("published")) {
                fill = MchiTheme.ORANGE;
            }
            if (fill != null) {
                dc.setColor(fill, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(x, y - h / 2, widths[i], h, h / 2);
            } else {
                dc.setColor(text, Graphics.COLOR_TRANSPARENT);
                dc.drawRoundedRectangle(x, y - h / 2, widths[i], h, h / 2);
            }
            put(dc, x + widths[i] / 2, y, _small, items[i][0], text, CENTER);
            x += widths[i] + gap;
        }
    }

    // Тренировка дня в две строки, с галочкой, если выполнена.
    private function drawToday(dc, x, feed, ink) {
        if (feed["title"] == null && feed["rest"] != true) {
            return;
        }
        var max = _w * MchiTheme.PANEL_WIDTH;
        var done = feed["done"] == true;
        var room = done ? max - _w * 0.06 : max;
        var words = split(feed["title"] != null ? feed["title"] : _str[:rest], " ");
        var first = words[0];
        var i = 1;
        while (i < words.size() && dc.getTextWidthInPixels(first + " " + words[i], _large) <= room) {
            first += " " + words[i];
            i++;
        }
        var second = "";
        for (; i < words.size(); i++) {
            second += (second.length() > 0 ? " " : "") + words[i];
        }
        var sub = feed["subtitle"];
        if (sub != null) {
            var both = second.length() > 0 ? second + " · " + sub : sub;
            if (second.length() == 0 || dc.getTextWidthInPixels(both, _medium) <= max) {
                second = both;
            }
        }

        first = fit(dc, first, _large, room);
        var y = _w * MchiTheme.Y_TITLE;
        if (done) {
            drawCheck(dc, x - dc.getTextWidthInPixels(first, _large) / 2 - _w * 0.005, y, ink);
            x += _w * 0.028;
        }
        put(dc, x, y, _large, first, ink, CENTER);
        put(dc, _w * MchiTheme.X_PANEL, _w * MchiTheme.Y_SUBTITLE, _medium, fit(dc, second, _medium, max), ink, CENTER);
    }

    private function drawCheck(dc, x, y, color) {
        var s = _w * 0.017;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(4);
        dc.drawLine(x - s, y, x - s * 0.2, y + s * 0.8);
        dc.drawLine(x - s * 0.2, y + s * 0.8, x + s * 1.2, y - s);
    }

    // Строка панели: крупное число и подпись — «8/10 оценка», «42 дня до старта», «5 восст. ч».
    private function drawRow(dc, x, y, type, clock, feed, ink, dim) {
        var value = type == F_STEPS ? stepsText() : fieldValue(type, clock, feed);
        if (value == null) {
            return;
        }
        var label = caption(type, feed);
        var width = dc.getTextWidthInPixels(value, _xl) + dc.getTextWidthInPixels(label, _small);
        pair(dc, x, y, width > _w * MchiTheme.PANEL_WIDTH * 0.92 ? _large : _xl, value, ink, _small, label, dim);
    }

    private function caption(type, feed) {
        if (type == F_RACE_DAYS) {
            return raceWord(feed["race"].toNumber());
        }
        if (type == F_DISTANCE && System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE) {
            return _str[:mi];
        }
        return _captions[type];
    }

    private function stepsText() {
        var steps = ActivityMonitor.getInfo().steps;
        return steps != null ? steps.toString() : "--";
    }

    // Пока МЧИ не прислал нужное число, строка показывает похожую метрику часов.
    private function withData(type, feed) {
        if (type == F_LAST_SCORE && feedNumber(feed, "score") == null) {
            return F_RECOVERY;
        }
        if (type == F_RACE_DAYS && feedNumber(feed, "race") == null) {
            return F_ACTIVE_MIN;
        }
        if (type == F_MCHI_READINESS && feedNumber(feed, "readiness") == null) {
            return F_STRESS;
        }
        if (type == F_WEEK_KM && feedNumber(feed, "wkDone") == null) {
            return F_DISTANCE;
        }
        return type;
    }

    // «день / дня / дней до старта». В английском формы 2 и 3 совпадают.
    private function raceWord(n) {
        if (_raceWords[1].equals(_raceWords[2])) {
            return _raceWords[n == 1 ? 0 : 1];
        }
        var d = n % 10;
        var teen = n % 100 >= 11 && n % 100 <= 14;
        if (d == 1 && !teen) {
            return _raceWords[0];
        }
        return _raceWords[(d >= 2 && d <= 4 && !teen) ? 1 : 2];
    }

    private function drawBattery(dc, ink) {
        var level = System.getSystemStats().battery;
        var bw = _w * 0.084;
        var bh = _w * 0.042;
        var gap = _w * 0.022;
        var text = level.format("%d") + "%";
        var y = _w * MchiTheme.Y_BATTERY;
        var x = _w * MchiTheme.X_BATTERY - (bw + gap + dc.getTextWidthInPixels(text, _medium)) / 2;
        dc.setColor(level <= 15 ? MchiTheme.SIGNAL : ink, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(x, y - bh / 2, bw, bh, 3);
        dc.fillRectangle(x + bw + 1, y - bh / 5, 3, bh / 2.5);
        dc.fillRectangle(x + 4, y - bh / 2 + 4, (bw - 8) * level / 100.0, bh - 8);
        put(dc, x + bw + gap, y, _medium, text, ink, LEFT);
    }

    // --- Помощники рисования ---

    private function put(dc, x, y, font, text, color, just) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, text, just);
    }

    // Два текста разными шрифтами, вместе отцентрованные по x.
    private function pair(dc, x, y, fontA, a, colorA, fontB, b, colorB) {
        var gap = _w * 0.014;
        var wa = dc.getTextWidthInPixels(a, fontA);
        var left = x - (wa + gap + dc.getTextWidthInPixels(b, fontB)) / 2;
        put(dc, left, y, fontA, a, colorA, LEFT);
        put(dc, left + wa + gap, y, fontB, b, colorB, LEFT);
    }

    private function fit(dc, text, font, max) {
        if (dc.getTextWidthInPixels(text, font) <= max) {
            return text;
        }
        while (text.length() > 1 && dc.getTextWidthInPixels(text + "…", font) > max) {
            text = text.substring(0, text.length() - 1);
        }
        return text + "…";
    }

    // "А,Б,В" -> ["А", "Б", "В"]
    private function split(s, sep) {
        var out = [];
        var i = s.find(sep);
        while (i != null) {
            out.add(s.substring(0, i));
            s = s.substring(i + 1, s.length());
            i = s.find(sep);
        }
        out.add(s);
        return out;
    }

    // Часы и минуты строками с учётом 12/24-часового формата из настроек часов.
    private function timeStrings(clock) {
        var hour = clock.hour;
        var fmt = "%02d";
        if (!System.getDeviceSettings().is24Hour) {
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
            fmt = "%d";
        }
        return [hour.format(fmt), clock.min.format("%02d")];
    }

    // Always On на AMOLED: день недели и дата, тусклое время, слоник. Каждую минуту всё
    // сдвигается на несколько пикселей, чтобы экран не выгорал (горит меньше 10% пикселей).
    private function drawAlwaysOn(dc, clock, hm) {
        dc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_BLACK);
        dc.clear();
        var x = _w / 2 + ((clock.min % 5) - 2) * 6;
        var y = _w / 2 + (((clock.min / 5) % 5) - 2) * 6;
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        put(dc, x, y - _w * 0.195, _large, weekday(info), MchiTheme.TEXT_2, CENTER);
        put(dc, x, y - _w * 0.128, _medium, dayMonth(info), MchiTheme.MUTED, CENTER);
        put(dc, x, y, _aodFont, hm[0] + ":" + hm[1], MchiTheme.MUTED, CENTER);
        if (_elephant != null && _showElephant) {
            // Слоник здесь меньше: вместе с датой всё должно уложиться в лимит Garmin.
            var t = new Graphics.AffineTransform();
            t.scale(0.7, 0.7);
            dc.drawBitmap2(x - _elephant.getWidth() * 0.35, y + _w * 0.095, _elephant,
                { :transform => t, :filterMode => Graphics.FILTER_MODE_BILINEAR });
        }
    }

    // ------------------------------------------------------------------
    // Данные
    // ------------------------------------------------------------------

    // Значение поля строкой, "--" если данных нет, null если поле выключено.
    private function fieldValue(type, clock, feed) {
        var info = ActivityMonitor.getInfo();
        var v = null;
        switch (type) {
            case F_HR:
                v = MchiData.heartRate();
                break;
            case F_STEPS:
                v = MchiData.compact(info.steps);
                break;
            case F_CALORIES:
                v = MchiData.compact(info.calories);
                break;
            case F_BODY_BATTERY:
                v = MchiData.bodyBattery();
                break;
            case F_STRESS:
                v = MchiData.stress();
                break;
            case F_BATTERY:
                v = System.getSystemStats().battery.format("%d") + "%";
                break;
            case F_DISTANCE:
                v = MchiData.distance();
                break;
            case F_FLOORS:
                v = (info has :floorsClimbed) ? info.floorsClimbed : null;
                break;
            case F_ACTIVE_MIN:
                v = ((info has :activeMinutesWeek) && info.activeMinutesWeek != null)
                    ? info.activeMinutesWeek.total : null;
                break;
            case F_RECOVERY:
                v = (info has :timeToRecovery) ? info.timeToRecovery : null;
                break;
            case F_TEMPERATURE:
                v = MchiData.temperature();
                break;
            case F_NOTIFICATIONS:
                v = System.getDeviceSettings().notificationCount;
                break;
            case F_MCHI_READINESS:
                v = feedNumber(feed, "readiness");
                break;
            case F_SECONDS:
                v = _lowPower ? null : clock.sec.format("%02d");
                break;
            case F_WEEK_KM:
                v = feedNumber(feed, "wkDone");
                break;
            case F_RACE_DAYS:
                v = feedNumber(feed, "race");
                break;
            case F_LAST_SCORE:
                v = feedNumber(feed, "score");
                v = v != null ? v + "/10" : null;
                break;
            default:
                return null;
        }
        return v != null ? v.toString() : "--";
    }

    private function feedNumber(feed, key) {
        return (feed != null && feed[key] != null) ? feed[key].toNumber() : null;
    }

    // Данные mchi.site, если они не старше суток.
    // В режиме «Демо-данные» показывает пример, чтобы оценить вид без сервера.
    private function freshFeed() {
        if (_demo) {
            return {
                "title" => "Интервалы 6×800", "subtitle" => "Z4", "done" => false, "rest" => false,
                "wkDone" => 24.0, "wkPlan" => 42.0, "wkIdx" => 5.0, "wkTotal" => 16.0,
                "next" => "published", "iv" => "ok", "gm" => "ok",
                "score" => 8.0, "race" => 42.0, "readiness" => 81.0
            };
        }
        var feed = Application.Storage.getValue("mchi");
        if (!(feed instanceof Dictionary)) {
            return null;
        }
        var ts = feed["ts"];
        if (ts == null || feed["code"] != 200 || Time.now().value() - ts > 24 * 3600) {
            return null;
        }
        return feed;
    }

    // ------------------------------------------------------------------
    // Сон / пробуждение
    // ------------------------------------------------------------------

    function onEnterSleep() as Void {
        _lowPower = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _lowPower = false;
        WatchUi.requestUpdate();
    }
}
