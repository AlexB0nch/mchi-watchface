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

// Циферблат «Тропа»: слева время, справа слои с данными, между ними дорога недели.
class MchiFaceView extends WatchUi.WatchFace {

    private const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    private const RIGHT = Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER;
    private const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

    // Части строки для row(): текст, значок, промежуток
    private const TEXT = 0;
    private const ICON = 1;
    private const GAP = 2;

    private var _w = 0;
    private var _lowPower = false;   // часы «спят» (рука опущена)
    private var _burnIn = false;     // AMOLED: в Always On нужна защита от выгорания

    // Шрифты, картинки, строки
    private var _timeFont = null;
    private var _aodFont = null;
    private var _medium = null;
    private var _large = null;
    private var _siteFont = null;
    private var _sloganFont = null;
    private var _icons = [];         // [шрифт значков, его размер в пикселях]
    private var _fonts = {};         // Roboto Condensed по высоте строки в пикселях
    private var _fits = {};          // подобранный размер каждой строки
    private var _hero = null;

    // Тексты на выбранном языке, порядок — в tools/make_settings.py (FACE)
    private var _str = {};
    private var _captions = [];
    private var _days = [];
    private var _shortDays = [];
    private var _months = [];

    // Фон, время и дорога меняются раз в минуту, поэтому рисуются один раз в память
    // (_scene) и каждую секунду просто копируются на экран.
    private var _road = null;
    private var _scene = null;
    private var _sceneKey = "";

    // График пульса пересчитывается раз в пять минут
    private var _spark = null;
    private var _sparkAt = null;

    // Настройки
    private var _night = false;
    private var _accent = MchiTheme.LIME;
    private var _accentTo = MchiTheme.LIME;
    private var _roadStops = MchiTheme.NEON;
    private var _gradient = true;
    private var _bg = 0x000000;
    private var _blocks = [1, 0, 0];
    private var _fields = [F_RACE_DAYS, F_STRESS];
    private var _showSlogan = true;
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
        _aodFont = WatchUi.loadResource(Rez.Fonts.AodFont);
        _icons = [
            [WatchUi.loadResource(Rez.Fonts.IconsS), _w * 19 / 416.0],
            [WatchUi.loadResource(Rez.Fonts.IconsM), _w * 27 / 416.0],
            [WatchUi.loadResource(Rez.Fonts.IconsL), _w * 37 / 416.0]
        ];
        _medium = vector(_w * MchiTheme.SIZE_MEDIUM, Graphics.FONT_XTINY);
        _large = vector(_w * MchiTheme.SIZE_LARGE, Graphics.FONT_TINY);
        _siteFont = vector(_w * MchiTheme.SIZE_SITE, null);
        _sloganFont = vector(_w * MchiTheme.SIZE_SLOGAN, null);
    }

    private function vector(height, fallback) {
        if (Graphics has :getVectorFont) {
            var f = Graphics.getVectorFont({
                :face => ["RobotoCondensedBold", "RobotoCondensedRegular"],
                :size => (height + 0.5).toNumber()
            });
            if (f == null) {
                // Venu 3: есть только обычный Roboto, он шире узкого, поэтому берём его мельче.
                f = Graphics.getVectorFont({ :face => ["RobotoRegular"], :size => (height * 0.88 + 0.5).toNumber() });
            }
            if (f != null) {
                return f;
            }
        }
        return fallback;
    }

    // Шрифт по высоте строки, из запаса. На часах без векторных шрифтов — ближайший системный.
    private function fontOf(height) {
        var key = (height + 0.5).toNumber();
        if (!_fonts.hasKey(key)) {
            _fonts.put(key, vector(key, systemFont(key)));
        }
        return _fonts.get(key);
    }

    private function systemFont(height) {
        var list = [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY];
        for (var i = 0; i < list.size(); i++) {
            if (Graphics.getFontHeight(list[i]) <= height) {
                return list[i];
            }
        }
        return Graphics.FONT_XTINY;
    }

    // ------------------------------------------------------------------
    // Настройки
    // ------------------------------------------------------------------

    function loadSettings() as Void {
        _night = readNumber("Style", 0) == 1;
        var accent = readNumber("AccentColor", 0);
        _accent = pick(MchiTheme.ACCENTS, accent);
        _accentTo = pick(MchiTheme.ACCENTS_TO, accent);
        var road = readNumber("RoadColor", 3);
        _roadStops = road == 3 ? MchiTheme.NEON
            : [[0.0, pick(MchiTheme.ACCENTS, road)], [1.0, pick(MchiTheme.ACCENTS_TO, road)]];
        _gradient = readBool("Gradients", true);
        _bg = pick(MchiTheme.BACKGROUNDS, readNumber("BgStyle", 0));
        _blocks = [readNumber("Block1", 1), readNumber("Block2", 0), readNumber("Block3", 0)];
        _fields = [readNumber("Field1", F_RACE_DAYS), readNumber("Field2", F_STRESS)];
        _showSlogan = readBool("ShowSlogan", true);
        _demo = readBool("DemoData", false);
        _hero = loadHero(readNumber("Hero", 0));
        _sparkAt = null;

        // Шрифт времени: 0 — спортивный Saira, 1 — системный Garmin.
        if (readNumber("TimeFontStyle", 0) == 0) {
            _timeFont = WatchUi.loadResource(Rez.Fonts.TimeFont);
        } else {
            _timeFont = Graphics.FONT_NUMBER_THAI_HOT;
        }
        loadLanguage(readNumber("Language", 0));
        _sceneKey = "";
    }

    // Порядок — список HERO в tools/make_settings.py.
    private function loadHero(choice) {
        switch (choice) {
            case 0: return WatchUi.loadResource(Rez.Drawables.HeroDonkey);
            case 1: return WatchUi.loadResource(Rez.Drawables.HeroTurtle);
            case 2: return WatchUi.loadResource(Rez.Drawables.HeroSloth);
            case 3: return WatchUi.loadResource(Rez.Drawables.HeroHedgehog);
            case 4: return WatchUi.loadResource(Rez.Drawables.HeroSnail);
            case 5: return WatchUi.loadResource(Rez.Drawables.HeroElephant);
        }
        return null;
    }

    // 0 — как на часах, 1 — русский, 2 — английский.
    private function loadLanguage(choice) {
        var ru = choice == 1
            || (choice == 0 && System.getDeviceSettings().systemLanguage == System.LANGUAGE_RUS);
        var s = split(WatchUi.loadResource(ru ? Rez.Strings.FaceRu : Rez.Strings.FaceEn), "|");
        _str = {
            :sloganTop => s[0], :sloganBottom => s[1], :rest => s[2],
            :km => s[3], :mi => s[4], :day => s[8],
            :connecting => s[9], :badCode => s[10], :offline => s[11],
            :revoked => s[12], :rateLimit => s[13]
        };
        _captions = split(s[5], ",");
        _days = split(s[6], ",");
        _months = split(s[7], ",");
        _shortDays = split(s[14], ",");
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
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        var clock = System.getClockTime();
        var hm = timeStrings(clock);

        if (_lowPower && _burnIn) {
            drawAlwaysOn(dc, clock, hm);
            return;
        }

        var feed = freshFeed();
        var level = System.getSystemStats().battery;
        drawScene(dc, weekProgress(feed), hm, level);
        if (_showSlogan && _sloganFont != null && (dc has :drawRadialText)) {
            drawSlogan(dc);
        }
        drawLeft(dc, clock, feed);
        drawTop(dc, feed);
        drawMiddle(dc, feed);
        drawLower(dc, feed);
        drawBottom(dc, level);
    }

    // Фон, цифры времени, дорога с героем и полоса заряда: цифры чуть заходят под дорогу.
    private function drawScene(dc, frac, hm, level) {
        var key = (frac * 100).toNumber() + "|" + hm[0] + hm[1] + "|" + level.toNumber();
        if (!key.equals(_sceneKey)) {
            _sceneKey = key;
            try {
                if (_scene == null) {
                    _scene = Graphics.createBufferedBitmap({ :width => _w, :height => _w }).get();
                }
                var sdc = _scene.getDc();
                if (sdc has :setAntiAlias) {
                    sdc.setAntiAlias(true);
                }
                paintScene(sdc, frac, hm, level);
            } catch (ex) {
                _scene = null;   // не хватило графической памяти — рисуем прямо на экран
            }
        }
        if (_scene != null) {
            dc.drawBitmap(0, 0, _scene);
        } else {
            paintScene(dc, frac, hm, level);
        }
    }

    private function paintScene(dc, frac, hm, level) {
        _road.drawBackground(dc, _night, _bg, _accent, _gradient, _accentTo);
        var x = _w * MchiTheme.X_TIME;
        put(dc, x, _w * MchiTheme.Y_HOURS, _timeFont, hm[0], MchiTheme.WHITE, RIGHT);
        put(dc, x, _w * MchiTheme.Y_MINUTES, _timeFont, hm[1], _accent, RIGHT);
        _road.drawRoad(dc, frac, _roadStops, _hero);
        _road.drawLane(dc, level / 100.0, level <= 15 ? MchiTheme.SIGNAL : (_night ? _accent : MchiTheme.INK_900),
            _night ? 0x3A3D66 : MchiColor.mix(panelColor(), MchiTheme.INK_900, 0.2));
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

    // --- Левая половина: день недели, дата, две строки под временем ---

    private function drawLeft(dc, clock, feed) {
        var x = _w * MchiTheme.X_DATE;
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var day = weekday(info);
        var dm = dayMonth(info);
        var yDay = _w * MchiTheme.Y_WEEKDAY;
        var yDate = _w * MchiTheme.Y_DATE;
        var limit = _road.edge(yDate, -1) - _w * 0.016;
        var wide = dc.getTextWidthInPixels(day, _large);
        var font = wide > _w * MchiTheme.DATE_WIDTH || x + wide / 2 > limit ? _medium : _large;
        // Системные шрифты шире: что не помещается между краем экрана и дорогой, пишем коротко.
        var left = leftEdge(dc, yDay, font);
        if (dc.getTextWidthInPixels(day, font) > limit - left) {
            font = _medium;
            left = leftEdge(dc, yDay, font);
            if (dc.getTextWidthInPixels(day, font) > limit - left) {
                day = _shortDays[(info.day_of_week - 1) % 7];
            }
        }
        var leftDate = leftEdge(dc, yDate, _medium);
        if (dc.getTextWidthInPixels(dm, _medium) > limit - leftDate) {
            dm = info.day + " " + _months[(info.month - 1) % 12].substring(0, 3);
        }
        var half = dc.getTextWidthInPixels(day, font) / 2;
        var dmHalf = dc.getTextWidthInPixels(dm, _medium) / 2;
        var max = half > dmHalf ? half : dmHalf;
        var cx = x + max > limit ? limit - max : x;
        if (cx - half < left) {
            cx = left + half;
        }
        if (cx - dmHalf < leftDate) {
            cx = leftDate + dmHalf;
        }
        put(dc, cx, yDay, font, day, MchiTheme.WHITE, CENTER);
        put(dc, cx, yDate, _medium, dm, MchiTheme.TEXT_2, CENTER);
        for (var i = 0; i < 2; i++) {
            drawField(dc, i, clock, feed);
        }
    }

    // Левый край экрана (или слогана, если он есть) на высоте верха строки.
    private function leftEdge(dc, y, font) {
        var up = _w / 2 - y + dc.getFontHeight(font) * 0.36;
        var r = _w * (_showSlogan && _sloganFont != null ? 0.460 : 0.488);
        return _w / 2 - Math.sqrt(r * r - up * up);
    }

    private function weekday(info) {
        return _days[(info.day_of_week - 1) % 7];
    }

    private function dayMonth(info) {
        return info.day + " " + _months[(info.month - 1) % 12];
    }

    // Строка под временем: стоит посередине между слоганом и дорогой, поэтому на неё не заходит.
    private function drawField(dc, i, clock, feed) {
        var type = withData(_fields[i], feed);
        var value = fieldValue(type, clock, feed);
        if (value == null) {
            return;
        }
        var parts = [];
        var icon = fieldIcon(type);
        if (icon != null) {
            parts.add([ICON, icon[0], 0.70, icon[1]]);
            parts.add([GAP, 0.16]);
        }
        parts.add([TEXT, value, 1.0, MchiTheme.WHITE]);
        var caption = fieldCaption(type, icon != null);
        if (caption != null) {
            parts.add([GAP, 0.14]);
            parts.add([TEXT, caption, 0.62, MchiTheme.TEXT_2]);
        }
        var y = _w * MchiTheme.Y_FIELDS[i];
        var low = y + _w * 0.022 - _w / 2;
        var r = _w * (_showSlogan ? 0.452 : 0.485);
        row(dc, "f" + i, y, parts, 0.067, [
            _w / 2 - Math.sqrt(r * r - low * low),
            _road.edge(y + _w * 0.022, -1) - _w * 0.010
        ]);
    }

    private function fieldIcon(type) {
        switch (type) {
            case F_HR: return [MchiIcon.HEART, MchiTheme.MAGENTA];
            case F_BODY_BATTERY: return [MchiIcon.BOLT, MchiTheme.CYAN];
            case F_STRESS: return [MchiIcon.STRESS, MchiTheme.CYAN];
            case F_RACE_DAYS: return [MchiIcon.FLAG, _accent];
            case F_MCHI_READINESS: return [MchiIcon.RUNNER, _accent];
            case F_WEEK_KM: return [MchiIcon.WEEK, _accent];
            case F_STEPS: return [MchiIcon.STEPS, _accent];
            case F_DISTANCE: return [MchiIcon.ROUTE, _accent];
            case F_CALORIES: return [MchiIcon.FLAME, MchiTheme.ORANGE];
        }
        return null;
    }

    // Подпись нужна там, где по значку не понять единицу: «42 дн», «6.2 км».
    private function fieldCaption(type, hasIcon) {
        if (type == F_RACE_DAYS) {
            return _str[:day];
        }
        if (type == F_WEEK_KM) {
            return _str[:km];
        }
        if (type == F_DISTANCE) {
            return unit();
        }
        return hasIcon ? null : _captions[type];
    }

    private function unit() {
        return System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE ? _str[:mi] : _str[:km];
    }

    // Пока МЧИ не прислал нужное число, поле показывает похожую метрику часов.
    private function withData(type, feed) {
        if (type == F_LAST_SCORE && feedNumber(feed, "score") == null) {
            return F_RECOVERY;
        }
        if (type == F_RACE_DAYS && feedNumber(feed, "race") == null) {
            return F_STEPS;
        }
        if (type == F_MCHI_READINESS && feedNumber(feed, "readiness") == null) {
            return F_BODY_BATTERY;
        }
        if (type == F_WEEK_KM && feedNumber(feed, "wkDone") == null) {
            return F_DISTANCE;
        }
        return type;
    }

    // --- Правая половина ---

    // Верхний слой: две вещи из трёх — пульс, погода, тренировка дня.
    private function drawTop(dc, feed) {
        var hr = _demo ? 62 : MchiData.heartRate();
        var sky = _demo ? [MchiIcon.SNOW, "–3°"] : MchiData.weather();
        // «Тренировка и погода» без плана на сегодня показывает пульс: так блок не пустует без mchi.site.
        if (_blocks[0] == 0 || (_blocks[0] == 1 && !hasWorkout(feed))) {
            drawSpark(dc);
            var parts = [[TEXT, hr != null ? hr.toString() : "--", 1.0, MchiTheme.PULSE]];
            if (sky != null) {
                parts.add([GAP, 0.34]);
                addWeather(parts, sky);
            }
            right(dc, "pulse", MchiTheme.Y_PULSE, parts, 0.104);
            return;
        }

        var head = [];
        if (_blocks[0] == 2) {
            head = [[ICON, MchiIcon.HEART, 0.9, MchiTheme.PULSE], [GAP, 0.14],
                [TEXT, hr != null ? hr.toString() : "--", 1.0, MchiTheme.WHITE]];
        } else if (sky != null) {
            addWeather(head, sky);
        }
        if (head.size() > 0) {
            right(dc, "head", MchiTheme.Y_WEATHER, head, 0.068);
        }
        drawWorkout(dc, feed);
    }

    private function addWeather(parts, sky) {
        parts.add([ICON, sky[0], 0.95, sky[0].equals(MchiIcon.SUN) ? MchiTheme.YELLOW : MchiTheme.SKY]);
        parts.add([GAP, 0.10]);
        parts.add([TEXT, sky[1], 1.0, MchiTheme.WHITE]);
    }

    private function hasWorkout(feed) {
        return feed != null && (feed["title"] != null || feed["rest"] == true);
    }

    // Тренировка дня в две строки: «Интервалы» и крупно «6×800 Z4».
    // Название с mchi.site приходит как «Лёгкий бег · 8 км», подробности — «Z2 · 45 мин».
    private function drawWorkout(dc, feed) {
        if (!hasWorkout(feed)) {
            right(dc, "title", MchiTheme.Y_TITLE, [[TEXT, _captions[F_STEPS], 1.0, MchiTheme.WHITE]], 0.062);
            right(dc, "work", MchiTheme.Y_WORKOUT, [[TEXT, stepsText(), 1.0, _accent]], 0.104);
            return;
        }
        var name = feed["title"] != null ? feed["title"] : _str[:rest];
        var big = null;
        var dot = name.find(" · ");
        if (dot != null) {
            big = name.substring(dot + 3, name.length());
            name = name.substring(0, dot);
        } else {
            // «Интервалы 6×800»: крупно — то, что начинается с цифры
            var words = split(name, " ");
            for (var i = 1; i < words.size() && big == null; i++) {
                if ("0123456789".find(words[i].substring(0, 1)) != null) {
                    name = words[0];
                    for (var k = 1; k < i; k++) {
                        name += " " + words[k];
                    }
                    big = words[i];
                    for (var k = i + 1; k < words.size(); k++) {
                        big += " " + words[k];
                    }
                }
            }
        }
        var sub = feed["subtitle"];
        var zone = null;
        if (sub != null) {
            var d = sub.find(" · ");
            if (big == null) {
                big = sub;
            } else {
                zone = d != null ? sub.substring(0, d) : sub;
            }
        }

        // Длинное название обрезается, а не мельчает до нечитаемого.
        var y = _w * MchiTheme.Y_TITLE;
        var span = rightSpan(y, _w * MchiTheme.SIZE_TITLE_MIN * 0.63);
        var room = span[1] - span[0] - (feed["done"] == true ? _w * 0.055 : 0);
        var title = [[TEXT, shorten(dc, name, fontOf(_w * MchiTheme.SIZE_TITLE_MIN), room), 1.0, MchiTheme.WHITE]];
        if (feed["done"] == true) {
            title = [[ICON, MchiIcon.CHECK, 0.9, _accent], [GAP, 0.16], title[0]];
        }
        if (big == null) {
            right(dc, "work", MchiTheme.Y_WORKOUT - 0.020, title, 0.090);
            return;
        }
        right(dc, "title", MchiTheme.Y_TITLE, title, 0.062);
        var work = [[TEXT, big, 1.0, _accent]];
        if (zone != null && zone.length() <= 3) {
            work.add([GAP, 0.2]);
            work.add([TEXT, zone, 0.7, MchiTheme.WHITE]);
        }
        right(dc, "work", MchiTheme.Y_WORKOUT, work, 0.104);
    }

    // График пульса за четыре часа.
    private function drawSpark(dc) {
        var now = Time.now().value();
        if (_sparkAt == null || now - _sparkAt > 300) {
            _sparkAt = now;
            _spark = _demo
                ? [50, 49, 50, 52, 51, 50, 50, 53, 58, 55, 54, 66, 92, 118, 124, 112, 86, 70, 64, 61, 66, 60,
                   57, 62, 74, 82, 71, 62, 58, 60, 59, 62]
                : MchiData.heartHistory();
        }
        if (_spark == null) {
            return;
        }
        var min = 999.0;
        var max = 0.0;
        for (var i = 0; i < _spark.size(); i++) {
            min = _spark[i] < min ? _spark[i] : min;
            max = _spark[i] > max ? _spark[i] : max;
        }
        if (max - min < 30) {
            min -= 6;         // спокойные часы не должны выглядеть как тренировка
            max = min + 36;
        }
        var y0 = _w * MchiTheme.Y_SPARK_0;
        var y1 = _w * MchiTheme.Y_SPARK_1;
        var x0 = _road.edge(y1, 1) + _w * MchiTheme.X_SPARK;
        var r = _w * 0.478;
        var top = _w / 2 - (y0 + (y1 - y0) * 0.75);
        var x1 = _w / 2 + Math.sqrt(r * r - top * top);
        var line = [];
        for (var i = 0; i < _spark.size(); i++) {
            line.add([x0 + (x1 - x0) * i / (_spark.size() - 1), y1 - (_spark[i] - min) * (y1 - y0) / (max - min)]);
        }
        var area = line.slice(0, null);
        area.add([x1, y1 + 2]);
        area.add([x0, y1 + 2]);
        dc.setColor(MchiColor.mix(MchiTheme.LAYER_TOP, MchiTheme.PULSE, 0.17), Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(area);
        dc.setColor(MchiTheme.PULSE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(_w > 430 ? 4 : 3);
        for (var i = 1; i < line.size(); i++) {
            dc.drawLine(line[i - 1][0], line[i - 1][1], line[i][0], line[i][1]);
        }
        var last = line[line.size() - 1];
        dc.fillCircle(last[0], last[1], _w * 0.011);
    }

    // Средний слой: километры недели, нагрузка, пороги.
    private function drawMiddle(dc, feed) {
        var ink = _night ? MchiTheme.WHITE : MchiTheme.INK_900;
        var mark = _night ? _accent : MchiTheme.INK_900;
        var first = _blocks[1] == 2 ? loadRow(feed, ink, mark) : weekRow(feed, ink, mark);
        var second = _blocks[1] == 0 ? loadRow(feed, ink, mark) : thresholdRow(feed, ink, mark);
        if (first == null) {
            first = distanceRow(ink, mark);
        }
        if (second == null) {
            second = activityRow(ink, mark);
        }
        right(dc, "mid1", MchiTheme.Y_ROW_1, first, _blocks[1] == 2 ? 0.130 : 0.146);
        right(dc, "mid2", MchiTheme.Y_ROW_2, second, 0.130);
    }

    private function weekRow(feed, ink, mark) {
        if (!hasWeek(feed)) {
            return null;
        }
        return [
            [ICON, MchiIcon.WEEK, 0.82, mark], [GAP, 0.16],
            [TEXT, (feed["wkDone"] != null ? feed["wkDone"] : 0.0).format("%.0f"), 1.0, ink],
            [TEXT, "/" + feed["wkPlan"].format("%.0f"), 0.62, ink], [GAP, 0.10], [TEXT, _str[:km], 0.5, ink]
        ];
    }

    private function loadRow(feed, ink, mark) {
        if (feedNumber(feed, "fit") == null || feedNumber(feed, "fat") == null) {
            return null;
        }
        var form = feedNumber(feed, "form");
        if (form == null) {
            form = feedNumber(feed, "fit") - feedNumber(feed, "fat");
        }
        return [
            [ICON, MchiIcon.FITNESS, 0.66, mark], [GAP, 0.10], [TEXT, feedNumber(feed, "fit").toString(), 1.0, ink],
            [GAP, 0.26], [ICON, MchiIcon.FATIGUE, 0.66, mark], [GAP, 0.04],
            [TEXT, feedNumber(feed, "fat").toString(), 1.0, ink],
            [GAP, 0.26], [ICON, MchiIcon.FORM, 0.70, mark], [GAP, 0.08], [TEXT, MchiData.signed(form), 1.0, ink]
        ];
    }

    private function thresholdRow(feed, ink, mark) {
        var lthr = feedNumber(feed, "lthr");
        if (lthr == null) {
            return null;
        }
        var aet = feedNumber(feed, "aet");
        if (aet == null) {
            aet = lthr * 89 / 100;   // верх зоны Z2 на mchi.site
        }
        return [
            [ICON, MchiIcon.AEROBIC, 0.80, mark], [GAP, 0.12], [TEXT, aet.toString(), 1.0, ink], [GAP, 0.30],
            [ICON, MchiIcon.LACTATE, 0.80, mark], [GAP, 0.12], [TEXT, lthr.toString(), 1.0, ink]
        ];
    }

    // Без данных МЧИ: дистанция, шаги и калории за день.
    private function distanceRow(ink, mark) {
        var v = MchiData.distance();
        return [[ICON, MchiIcon.ROUTE, 0.82, mark], [GAP, 0.16], [TEXT, v != null ? v : "--", 1.0, ink],
            [GAP, 0.12], [TEXT, unit(), 0.5, ink]];
    }

    private function activityRow(ink, mark) {
        var info = ActivityMonitor.getInfo();
        return [[ICON, MchiIcon.STEPS, 0.80, mark], [GAP, 0.12], [TEXT, orDash(MchiData.compact(info.steps)), 1.0, ink],
            [GAP, 0.30], [ICON, MchiIcon.FLAME, 0.74, mark], [GAP, 0.08],
            [TEXT, orDash(MchiData.compact(info.calories)), 1.0, ink]];
    }

    // Нижний слой: готовность, Body Battery, стресс — два из трёх.
    private function drawLower(dc, feed) {
        var ready = [MchiIcon.RUNNER, _accent, feedNumber(feed, "readiness")];
        var body = [MchiIcon.BOLT, MchiTheme.CYAN, _demo ? 88 : MchiData.bodyBattery()];
        var stress = [MchiIcon.STRESS, MchiTheme.YELLOW, _demo ? 24 : MchiData.stress()];
        var mode = _blocks[2];
        var a = mode == 1 || ready[2] == null ? body : ready;
        var b = mode == 0 && ready[2] != null ? body : stress;
        right(dc, "low", MchiTheme.Y_ROW_3, [
            [ICON, a[0], 0.74, a[1]], [GAP, 0.12], [TEXT, orDash(a[2]), 1.0, MchiTheme.WHITE], [GAP, 0.42],
            [ICON, b[0], 0.74, b[1]], [GAP, 0.12], [TEXT, orDash(b[2]), 1.0, MchiTheme.WHITE]
        ], 0.104);
    }

    // Низ: число заряда рядом с полосой и mchi.site (или состояние подключения) по краю.
    private function drawBottom(dc, level) {
        var ink = _night ? MchiTheme.WHITE : MchiTheme.INK_900;
        var y = _w * MchiTheme.Y_BATTERY;
        var span = rightSpan(y, _w * 0.085);
        span[0] += _w * 0.062;
        row(dc, "bat", y, [[TEXT, level.format("%d") + "%", 1.0, ink]], 0.141, span);

        var st = edgeStatus();
        var color = _night ? (st[1] ? MchiTheme.YELLOW : _accent) : ink;
        if (_siteFont != null && (dc has :drawRadialText)) {
            var font = _siteFont;
            var w = dc.getTextWidthInPixels(st[0], font);
            var maxW = _w * 0.37;
            if (w > maxW) {
                font = fontOf(_w * MchiTheme.SIZE_SITE * maxW / w);
            }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.drawRadialText(_w / 2, _w / 2, font, st[0], CENTER, MchiTheme.SITE_ANGLE,
                _w * MchiTheme.SITE_RADIUS, Graphics.RADIAL_TEXT_DIRECTION_COUNTER_CLOCKWISE);
        } else {
            put(dc, _w * 0.53, _w * 0.880, Graphics.FONT_XTINY,
                shorten(dc, st[0], Graphics.FONT_XTINY, _w * 0.31), color, LEFT);
        }
    }

    // Строка по нижнему краю: [текст, ошибка]. Когда всё хорошо или без подключения — mchi.site.
    private function edgeStatus() {
        if (_demo) {
            return ["mchi.site", false];
        }
        var code = MchiPair.cleanCode(Application.Properties.getValue("MchiCode"));
        if (code.length() > 0) {
            if (!MchiPair.isValidCode(code)) {
                return [_str[:badCode], true];
            }
            var auth = Application.Storage.getValue("mchiAuth");
            if (!(auth instanceof Dictionary) || !code.equals(auth["code"])) {
                return [_str[:connecting], false];
            }
            if (auth["revoked"] == true) {
                return [_str[:revoked], true];
            }
            var err = auth["err"];
            if (err == 404) {
                return [_str[:badCode], true];
            }
            if (err == 429) {
                return [_str[:rateLimit], true];
            }
            if (err != null) {
                return [_str[:offline], true];
            }
            return feedStatusLabel();
        }
        if (MchiPair.hasLegacy()) {
            return feedStatusLabel();
        }
        return ["mchi.site", false];
    }

    private function feedStatusLabel() {
        var st = Application.Storage.getValue("mchiStatus");
        if (!(st instanceof Dictionary) || st["code"] == null) {
            var feed = Application.Storage.getValue("mchi");
            if (feed instanceof Dictionary && feed["code"] == 200) {
                return ["mchi.site", false];
            }
            return [_str[:connecting], false];
        }
        if (st["code"] == 401) {
            return [_str[:revoked], true];
        }
        if (st["code"] != 200) {
            return [_str[:offline], true];
        }
        return ["mchi.site", false];
    }

    // Средний цвет зелёного слоя: от него считается непройденная часть полосы заряда.
    private function panelColor() {
        return _gradient ? MchiColor.mix(_accent, _accentTo, 0.5) : _accent;
    }

    private function orDash(v) {
        return v != null ? v.toString() : "--";
    }

    private function stepsText() {
        return orDash(ActivityMonitor.getInfo().steps);
    }

    // --- Строка из значков и текста, которая сама подбирает размер ---

    private function right(dc, name, y, parts, max) {
        y *= _w;
        row(dc, name, y, parts, max, rightSpan(y, _w * max * 0.63));
    }

    // Свободное место на высоте y: слева дорога (и герой), справа край экрана.
    private function rightSpan(y, height) {
        var left = 0.0;
        var to = _w;
        for (var k = -1; k <= 1; k++) {
            var at = y + k * height / 2;
            var edge = _road.edge(at, 1) + _w * 0.017;
            left = edge > left ? edge : left;
            var d = at - _w / 2;
            var r = _w * 0.478;
            var end = _w / 2 + Math.sqrt(r * r - d * d);
            to = end < to ? end : to;
        }
        if (_hero != null && y > _w * 0.40 && y < _w * 0.56) {
            left = left < _w * 0.587 ? _w * 0.587 : left;
        }
        return [left, to];
    }

    // parts: [TEXT, строка, доля размера, цвет], [ICON, буква, доля, цвет], [GAP, доля].
    // max — высота строки самого крупного текста в долях экрана; если не влезает, всё уменьшается.
    private function row(dc, name, y, parts, max, span) {
        var key = "";
        for (var i = 0; i < parts.size(); i++) {
            if (parts[i][0] == TEXT) {
                key += parts[i][1] + "|";
            }
        }
        var fit = _fits.get(name);
        if (fit == null || !fit[0].equals(key)) {
            var h = _w * max;
            var w = rowWidth(dc, parts, h);
            for (var n = 0; n < 12 && w > span[1] - span[0]; n++) {
                h *= (span[1] - span[0]) / w < 0.97 ? (span[1] - span[0]) / w : 0.97;
                w = rowWidth(dc, parts, h);
            }
            fit = [key, h, w];
            _fits.put(name, fit);
        }

        var h = fit[1];
        var em = h / 1.172;   // кегль: у шрифтов Garmin размер — это высота строки
        var x = (span[0] + span[1] - fit[2]) / 2;
        for (var i = 0; i < parts.size(); i++) {
            var p = parts[i];
            if (p[0] == GAP) {
                x += em * p[1];
            } else if (p[0] == TEXT) {
                var font = fontOf(h * p[2]);
                put(dc, x, y + 0.342 * em * (1 - p[2]), font, p[1], p[3], LEFT);
                x += dc.getTextWidthInPixels(p[1], font);
            } else {
                // Значок стоит по середине следующего за ним текста
                var k = 1.0;
                for (var j = i + 1; j < parts.size(); j++) {
                    if (parts[j][0] == TEXT) {
                        k = parts[j][2];
                        break;
                    }
                }
                var icon = iconOf(em * p[2]);
                put(dc, x + icon[1] / 2, y + 0.342 * em * (1 - k), icon[0], p[1], p[3], CENTER);
                x += icon[1];
            }
        }
    }

    private function rowWidth(dc, parts, h) {
        var em = h / 1.172;
        var w = 0.0;
        for (var i = 0; i < parts.size(); i++) {
            var p = parts[i];
            if (p[0] == GAP) {
                w += em * p[1];
            } else if (p[0] == TEXT) {
                w += dc.getTextWidthInPixels(p[1], fontOf(h * p[2]));
            } else {
                w += iconOf(em * p[2])[1];
            }
        }
        return w;
    }

    // Ближайший по размеру шрифт значков.
    private function iconOf(size) {
        var best = _icons[0];
        for (var i = 1; i < _icons.size(); i++) {
            if ((_icons[i][1] - size).abs() < (best[1] - size).abs()) {
                best = _icons[i];
            }
        }
        return best;
    }

    // --- Помощники рисования ---

    private function put(dc, x, y, font, text, color, just) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, text, just);
    }

    private function shorten(dc, text, font, max) {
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

    // Always On на AMOLED: день недели и дата, тусклое время, герой. Каждую минуту всё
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
        if (_hero != null) {
            // Герой здесь меньше: вместе с датой всё должно уложиться в лимит Garmin.
            var drawn = false;
            if ((dc has :drawBitmap2) && (Graphics has :AffineTransform)) {
                try {
                    var t = new Graphics.AffineTransform();
                    t.scale(0.7, 0.7);
                    dc.drawBitmap2(x - _hero.getWidth() * 0.35, y + _w * 0.095, _hero,
                        { :transform => t, :filterMode => Graphics.FILTER_MODE_BILINEAR });
                    drawn = true;
                } catch (ex) {
                }
            }
            if (!drawn) {
                dc.drawBitmap(x - _hero.getWidth() / 2, y + _w * 0.085, _hero);
            }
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
                "fit" => 52.0, "fat" => 61.0, "form" => -9.0, "aet" => 149.0, "lthr" => 168.0,
                "score" => 8.0, "race" => 42.0, "readiness" => 74.0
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
