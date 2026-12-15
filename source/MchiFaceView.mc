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
    private const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

    private var _w = 0;
    private var _lowPower = false;   // часы «спят» (рука опущена)
    private var _burnIn = false;     // AMOLED: в Always On нужна защита от выгорания

    // Шрифты, картинки, строки
    private var _timeFont = null;
    private var _numFont = null;
    private var _small = null;
    private var _medium = null;
    private var _large = null;
    private var _sloganFont = null;
    private var _elephant = null;
    private var _captions = [];
    private var _days = [];
    private var _months = [];
    private var _raceWords = [];
    private var _str = {};

    // Дорога с панелью меняется редко, поэтому рисуется один раз в память (_scene)
    // и каждую секунду просто копируется на экран.
    private var _road = null;
    private var _scene = null;
    private var _sceneKey = "";

    // Настройки
    private var _accent = MchiTheme.LIME;
    private var _roadColor = MchiTheme.ORANGE;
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
        _numFont = WatchUi.loadResource(Rez.Fonts.NumFont);
        _small = vector(MchiTheme.SIZE_SMALL, Graphics.FONT_XTINY);
        _medium = vector(MchiTheme.SIZE_MEDIUM, Graphics.FONT_XTINY);
        _large = vector(MchiTheme.SIZE_LARGE, Graphics.FONT_TINY);
        _sloganFont = vector(MchiTheme.SIZE_SLOGAN, null);

        _captions = split(WatchUi.loadResource(Rez.Strings.Captions), ",");
        _days = split(WatchUi.loadResource(Rez.Strings.DayNames), ",");
        _months = split(WatchUi.loadResource(Rez.Strings.MonthNames), ",");
        _raceWords = split(WatchUi.loadResource(Rez.Strings.RaceWords), ",");
        _str = {
            :sloganTop => WatchUi.loadResource(Rez.Strings.SloganTop),
            :sloganBottom => WatchUi.loadResource(Rez.Strings.SloganBottom),
            :plan => WatchUi.loadResource(Rez.Strings.ChipPlan),
            :rest => WatchUi.loadResource(Rez.Strings.RestDay),
            :today => WatchUi.loadResource(Rez.Strings.Today),
            :done => WatchUi.loadResource(Rez.Strings.Done),
            :week => WatchUi.loadResource(Rez.Strings.Week),
            :km => WatchUi.loadResource(Rez.Strings.UnitKm),
            :mi => WatchUi.loadResource(Rez.Strings.UnitMi),
            :kcal => WatchUi.loadResource(Rez.Strings.UnitKcal)
        };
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
        _accent = pick(MchiTheme.ACCENTS, readNumber("AccentColor", 0));
        _roadColor = pick(MchiTheme.ACCENTS, readNumber("RoadColor", 3));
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

        // Шрифт: 0 — фирменный Unbounded (как на mchi.site), 1 — системный Garmin.
        if (readNumber("TimeFontStyle", 0) == 0) {
            _timeFont = WatchUi.loadResource(Rez.Fonts.TimeFont);
        } else {
            _timeFont = Graphics.FONT_NUMBER_MEDIUM;
        }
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
        drawScene(dc, weekProgress(feed));
        if (_showSlogan && _sloganFont != null) {
            drawSlogan(dc);
        }
        drawLeft(dc, clock, hm, feed);
        drawPanel(dc, clock, feed);
    }

    // Фон, цветная панель, дорога и слоник.
    private function drawScene(dc, frac) {
        var elephant = _showElephant ? _elephant : null;
        var key = (frac * 100).toNumber() + "|" + _bg + "|" + _accent + "|" + _roadColor + "|" + _showElephant;
        if (!key.equals(_sceneKey)) {
            _sceneKey = key;
            try {
                if (_scene == null) {
                    _scene = Graphics.createBufferedBitmap({ :width => _w, :height => _w }).get();
                }
                var sdc = _scene.getDc();
                sdc.setAntiAlias(true);
                _road.draw(sdc, frac, _bg, _accent, _roadColor, elephant);
            } catch (ex) {
                _scene = null;   // не хватило графической памяти — рисуем прямо на экран
            }
        }
        if (_scene != null) {
            dc.drawBitmap(0, 0, _scene);
        } else {
            _road.draw(dc, frac, _bg, _accent, _roadColor, elephant);
        }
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

    // --- Левая половина: дата, время, два поля ---

    private function drawLeft(dc, clock, hm, feed) {
        var x = _w * MchiTheme.X_TIME;
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var date = _days[(info.day_of_week - 1) % 7] + "  " + info.day + "  " + _months[(info.month - 1) % 12];
        put(dc, x, _w * MchiTheme.Y_DATE, _medium, date, MchiTheme.TEXT_2, CENTER);
        put(dc, x, _w * MchiTheme.Y_HOURS, _timeFont, hm[0], MchiTheme.WHITE, CENTER);
        put(dc, x, _w * MchiTheme.Y_MINUTES, _timeFont, hm[1], _accent, CENTER);
        drawField(dc, _w * MchiTheme.X_FIELD_1, _fields[0], clock, feed);
        drawField(dc, _w * MchiTheme.X_FIELD_2, _fields[1], clock, feed);
    }

    // Пульс и Body Battery — со значком, остальное — с подписью под числом.
    private function drawField(dc, x, type, clock, feed) {
        var value = fieldValue(type, clock, feed);
        if (value == null) {
            return;
        }
        var y = _w * MchiTheme.Y_FIELDS;
        if (type == F_HR || type == F_BODY_BATTERY) {
            var icon = _w * 0.045;
            var gap = _w * 0.012;
            var left = x - (icon + gap + dc.getTextWidthInPixels(value, _large)) / 2;
            if (type == F_HR) {
                drawHeart(dc, left + icon / 2, y, icon);
            } else {
                drawBolt(dc, left + icon / 2, y, icon);
            }
            put(dc, left + icon + gap, y, _large, value, MchiTheme.WHITE, LEFT);
        } else {
            put(dc, x, y - _w * 0.012, _large, value, MchiTheme.WHITE, CENTER);
            put(dc, x, y + _w * 0.034, _small, _captions[type], MchiTheme.TEXT_2, CENTER);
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
        var dim = mix(_accent, ink, 0.68);
        var x = _w * MchiTheme.X_PANEL;

        dc.setColor(mix(_accent, ink, 0.3), Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        for (var i = 0; i < MchiTheme.LINES.size(); i++) {
            var l = MchiTheme.LINES[i];
            dc.drawLine(l[0] * _w, l[2] * _w, l[1] * _w, l[2] * _w);
        }

        if (feed != null) {
            drawChips(dc, feed);
        } else {
            put(dc, _w * MchiTheme.X_CHIPS, _w * MchiTheme.Y_CHIPS, _medium, "mchi.site", ink, CENTER);
        }
        drawToday(dc, x, feed, ink, dim);

        // Неделя: 24 /42 км. Без данных МЧИ — шаги за день.
        var info = ActivityMonitor.getInfo();
        var week = hasWeek(feed);
        var label = week ? _str[:week] : _captions[F_STEPS];
        if (week && feed["wkIdx"] != null && feed["wkTotal"] != null) {
            label += " " + feed["wkIdx"].toNumber() + "/" + feed["wkTotal"].toNumber();
        }
        var big;
        var rest;
        if (week) {
            big = (feed["wkDone"] != null ? feed["wkDone"] : 0.0).format("%.0f");
            rest = "/" + feed["wkPlan"].format("%.0f") + " " + _str[:km];
        } else {
            big = (info.steps != null ? info.steps : 0).toString();
            rest = info.stepGoal != null ? "/" + MchiData.compact(info.stepGoal) : "";
        }
        put(dc, x, _w * MchiTheme.Y_WEEK_LABEL, _small, label, dim, CENTER);
        pair(dc, x, _w * MchiTheme.Y_WEEK, _numFont, big, ink, _medium, rest, ink);

        drawRow(dc, x, _w * MchiTheme.Y_ROW_1, _fields[2], clock, feed, ink, dim);
        drawRow(dc, _w * MchiTheme.X_ROW_2, _w * MchiTheme.Y_ROW_2, _fields[3], clock, feed, ink, dim);
        drawBattery(dc, ink);
    }

    // Индикаторы: Intervals, Garmin, план на следующую неделю.
    // Контур — всё в порядке, бледный — нет данных, оранжевая заливка — внимание, красная — ошибка.
    private function drawChips(dc, feed) {
        var items = [["I", feed["iv"]], ["G", feed["gm"]], [_str[:plan], feed["next"]]];
        var h = _w * 0.052;
        var pad = _w * 0.018;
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
                text = mix(_accent, text, 0.4);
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

    // Тренировка дня в две строки. Без данных МЧИ — километры и калории за день.
    private function drawToday(dc, x, feed, ink, dim) {
        var max = _w * MchiTheme.PANEL_WIDTH;
        var label = _str[:today];
        var first;
        var second;

        if (feed != null && (feed["title"] != null || feed["rest"] == true)) {
            var title = feed["title"] != null ? feed["title"] : _str[:rest];
            var sub = feed["subtitle"];
            var words = split(title, " ");
            first = words[0];
            var i = 1;
            while (i < words.size()
                && dc.getTextWidthInPixels(first + " " + words[i], _large) <= max) {
                first += " " + words[i];
                i++;
            }
            second = "";
            for (; i < words.size(); i++) {
                second += (second.length() > 0 ? " " : "") + words[i];
            }
            if (sub != null) {
                var both = second.length() > 0 ? second + " · " + sub : sub;
                if (second.length() == 0 || dc.getTextWidthInPixels(both, _medium) <= max) {
                    second = both;
                }
            }
            if (feed["done"] == true) {
                label = _str[:done];
                drawCheck(dc, x + dc.getTextWidthInPixels(label, _small) / 2 + _w * 0.035,
                    _w * MchiTheme.Y_TODAY, ink);
            }
        } else {
            var statute = System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE;
            var d = MchiData.distance();
            first = (d != null ? d : "--") + " " + (statute ? _str[:mi] : _str[:km]);
            var kcal = ActivityMonitor.getInfo().calories;
            second = (kcal != null ? kcal.toString() : "--") + " " + _str[:kcal];
        }

        put(dc, x, _w * MchiTheme.Y_TODAY, _small, label, dim, CENTER);
        put(dc, x, _w * MchiTheme.Y_TITLE, _large, fit(dc, first, _large, max), ink, CENTER);
        put(dc, x, _w * MchiTheme.Y_SUBTITLE, _medium, fit(dc, second, _medium, max), ink, CENTER);
    }

    private function drawCheck(dc, x, y, color) {
        var s = _w * 0.014;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawLine(x - s, y, x - s * 0.2, y + s * 0.8);
        dc.drawLine(x - s * 0.2, y + s * 0.8, x + s * 1.2, y - s);
    }

    // Строка панели: «ОЦЕНКА 8/10», «42 дня до старта», «ВОССТ 18».
    private function drawRow(dc, x, y, type, clock, feed, ink, dim) {
        type = withData(type, feed);
        var value = fieldValue(type, clock, feed);
        if (value == null) {
            return;
        }
        if (type == F_RACE_DAYS) {
            pair(dc, x, y, _large, value, ink, _small, raceWord(feed["race"].toNumber()), ink);
        } else {
            pair(dc, x, y, _small, _captions[type], dim, _large, value, ink);
        }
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
        var bw = _w * 0.076;
        var bh = _w * 0.036;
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

    // Смесь двух цветов: t = 0 — первый, t = 1 — второй.
    private function mix(a, b, t) {
        var r = ((a >> 16) & 0xFF) * (1 - t) + ((b >> 16) & 0xFF) * t;
        var g = ((a >> 8) & 0xFF) * (1 - t) + ((b >> 8) & 0xFF) * t;
        var c = (a & 0xFF) * (1 - t) + (b & 0xFF) * t;
        return (r.toNumber() << 16) | (g.toNumber() << 8) | c.toNumber();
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

    // Always On на AMOLED: тусклое время и слоник. Каждую минуту всё сдвигается
    // на несколько пикселей, чтобы экран не выгорал (горит меньше 10% пикселей).
    private function drawAlwaysOn(dc, clock, hm) {
        dc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_BLACK);
        dc.clear();
        var x = _w / 2 + ((clock.min % 5) - 2) * 6;
        var y = _w / 2 + (((clock.min / 5) % 5) - 2) * 6;
        put(dc, x, y, Graphics.FONT_NUMBER_MEDIUM, hm[0] + ":" + hm[1], MchiTheme.MUTED, CENTER);
        if (_elephant != null && _showElephant) {
            dc.drawBitmap(x - _elephant.getWidth() / 2, y + _w * 0.08, _elephant);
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
