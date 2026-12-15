import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Типы полей. Номера совпадают со списком в resources/settings/settings.xml.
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

// Типы колец прогресса.
enum {
    R_OFF = 0,
    R_STEPS = 1,
    R_BODY_BATTERY = 2,
    R_BATTERY = 3,
    R_ACTIVE_MIN = 4,
    R_FLOORS = 5,
    R_STRESS = 6,
    R_MCHI_READINESS = 7,
    R_WEEK_KM = 8
}

// Что показывать над датой.
enum {
    TOP_CHIPS = 0,
    TOP_LOGO = 1,
    TOP_NONE = 2
}

class MchiFaceView extends WatchUi.WatchFace {

    // Геометрия экрана
    private var _w = 0;
    private var _h = 0;
    private var _cx = 0;
    private var _cy = 0;

    // Состояние
    private var _lowPower = false;   // часы «спят» (рука опущена)
    private var _burnIn = false;     // AMOLED: в режиме Always On нужна защита от выгорания

    // Ресурсы
    private var _timeFont = null;
    private var _sloganFont = null;  // векторный шрифт для текста по кругу
    private var _logo = null;
    private var _elephant = null;
    private var _captions = [];
    private var _sloganTop = "";
    private var _sloganBottom = "";
    private var _chipPlan = "";
    private var _rest = "";
    private var _days = [];
    private var _months = [];

    // Настройки
    private var _accent = MchiTheme.LIME;
    private var _second = MchiTheme.VIOLET;
    private var _bg = 0x000000;
    private var _fields = [F_HR, F_BODY_BATTERY, F_STEPS, F_SECONDS];
    private var _ringLeft = R_STEPS;
    private var _ringRight = R_BODY_BATTERY;
    private var _top = TOP_CHIPS;
    private var _showSlogan = true;
    private var _showElephant = true;
    private var _showToday = true;
    private var _showTicks = true;
    private var _demo = false;

    function initialize() {
        WatchFace.initialize();
        loadSettings();
    }

    function onLayout(dc as Dc) as Void {
        _w = dc.getWidth();
        _h = dc.getHeight();
        _cx = _w / 2;
        _cy = _h / 2;

        var ds = System.getDeviceSettings();
        _burnIn = (ds has :requiresBurnInProtection) && ds.requiresBurnInProtection;

        _logo = WatchUi.loadResource(Rez.Drawables.MchiLogo);
        _elephant = WatchUi.loadResource(Rez.Drawables.Elephant);
        _sloganTop = WatchUi.loadResource(Rez.Strings.SloganTop);
        _sloganBottom = WatchUi.loadResource(Rez.Strings.SloganBottom);
        _chipPlan = WatchUi.loadResource(Rez.Strings.ChipPlan);
        _rest = WatchUi.loadResource(Rez.Strings.RestDay);
        _days = split(WatchUi.loadResource(Rez.Strings.DayNames), ",");
        _months = split(WatchUi.loadResource(Rez.Strings.MonthNames), ",");
        _captions = [
            "",
            WatchUi.loadResource(Rez.Strings.CapHr),
            WatchUi.loadResource(Rez.Strings.CapSteps),
            WatchUi.loadResource(Rez.Strings.CapCalories),
            WatchUi.loadResource(Rez.Strings.CapBodyBattery),
            WatchUi.loadResource(Rez.Strings.CapStress),
            WatchUi.loadResource(Rez.Strings.CapBattery),
            WatchUi.loadResource(Rez.Strings.CapDistance),
            WatchUi.loadResource(Rez.Strings.CapFloors),
            WatchUi.loadResource(Rez.Strings.CapActiveMin),
            WatchUi.loadResource(Rez.Strings.CapRecovery),
            WatchUi.loadResource(Rez.Strings.CapTemperature),
            WatchUi.loadResource(Rez.Strings.CapNotifications),
            WatchUi.loadResource(Rez.Strings.CapMchi),
            WatchUi.loadResource(Rez.Strings.CapSeconds),
            WatchUi.loadResource(Rez.Strings.CapWeekKm),
            WatchUi.loadResource(Rez.Strings.CapRaceDays),
            WatchUi.loadResource(Rez.Strings.CapLastScore)
        ];

        // Текст по кругу умеют только векторные шрифты (Connect IQ 4.2+).
        if (Graphics has :getVectorFont) {
            _sloganFont = Graphics.getVectorFont({
                :face => ["RobotoCondensedBold", "RobotoCondensedRegular", "BionicBold"],
                :size => (_w * MchiTheme.SLOGAN_SIZE).toNumber()
            });
        }
    }

    // ------------------------------------------------------------------
    // Настройки
    // ------------------------------------------------------------------

    function loadSettings() as Void {
        _accent = pick(MchiTheme.ACCENTS, readNumber("AccentColor", 0));
        _second = pick(MchiTheme.ACCENTS, readNumber("SecondColor", 4));
        _bg = pick(MchiTheme.BACKGROUNDS, readNumber("BgStyle", 0));
        _fields = [
            readNumber("Field1", F_HR),
            readNumber("Field2", F_BODY_BATTERY),
            readNumber("Field3", F_STEPS),
            readNumber("Field4", F_SECONDS)
        ];
        _ringLeft = readNumber("LeftRing", R_STEPS);
        _ringRight = readNumber("RightRing", R_BODY_BATTERY);
        _top = readNumber("TopStyle", TOP_CHIPS);
        _showSlogan = readBool("ShowSlogan", true);
        _showElephant = readBool("ShowElephant", true);
        _showToday = readBool("ShowToday", true);
        _showTicks = readBool("ShowTicks", true);
        _demo = readBool("DemoData", false);

        // Шрифт: 0 — фирменный Unbounded (как на mchi.site), 1 — системный Garmin.
        if (readNumber("TimeFontStyle", 0) == 0) {
            _timeFont = WatchUi.loadResource(Rez.Fonts.TimeFont);
        } else {
            _timeFont = Graphics.FONT_NUMBER_HOT;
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
        if (idx < 0 || idx >= list.size()) {
            idx = 0;
        }
        return list[idx];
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

        dc.setColor(Graphics.COLOR_TRANSPARENT, _bg);
        dc.clear();

        if (_showSlogan && _sloganFont != null) {
            drawSlogan(dc);
        } else if (_showTicks) {
            drawTicks(dc);
        }
        drawRing(dc, true, ringValue(_ringLeft, feed), _accent);
        drawRing(dc, false, ringValue(_ringRight, feed), _second);

        if (_top == TOP_CHIPS && feed != null) {
            drawChips(dc, feed);
        } else if (_top != TOP_NONE && _logo != null) {
            dc.drawBitmap(_cx - _logo.getWidth() / 2,
                _h * MchiTheme.Y_CHIPS - _logo.getHeight() / 2, _logo);
        }

        drawDate(dc);

        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(MchiTheme.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h * MchiTheme.Y_HOURS, _timeFont, hm[0], center);
        dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h * MchiTheme.Y_MINUTES, _timeFont, hm[1], center);

        // Четыре поля по бокам от времени.
        var xl = _cx - _w * MchiTheme.X_SIDE;
        var xr = _cx + _w * MchiTheme.X_SIDE;
        drawField(dc, xl, _h * MchiTheme.Y_HOURS, _fields[0], clock, feed);
        drawField(dc, xl, _h * MchiTheme.Y_MINUTES, _fields[1], clock, feed);
        drawField(dc, xr, _h * MchiTheme.Y_HOURS, _fields[2], clock, feed);
        drawField(dc, xr, _h * MchiTheme.Y_MINUTES, _fields[3], clock, feed);

        if (_showToday) {
            drawToday(dc, feed);
        }
        if (_showElephant) {
            drawTrack(dc, feed);
        }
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

    // Слоган по кругу: сверху «медленный», снизу «упрямый».
    private function drawSlogan(dc) {
        var r = _w * MchiTheme.SLOGAN_RADIUS;
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(MchiTheme.VIOLET, Graphics.COLOR_TRANSPARENT);
        dc.drawRadialText(_cx, _cy, _sloganFont, _sloganTop, just, 90, r,
            Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE);
        dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
        dc.drawRadialText(_cx, _cy, _sloganFont, _sloganBottom, just, 270, r,
            Graphics.RADIAL_TEXT_DIRECTION_COUNTER_CLOCKWISE);
    }

    // 60 рисок по краю (когда слоган выключен).
    private function drawTicks(dc) {
        var r1 = _w / 2 - 3;
        for (var i = 0; i < 60; i++) {
            var major = (i % 5 == 0);
            var len = major ? _w * 0.04 : _w * 0.018;
            dc.setPenWidth(major ? 3 : 1);
            dc.setColor(major ? MchiTheme.TEXT_2 : MchiTheme.INK_500, Graphics.COLOR_TRANSPARENT);
            var a = i * Math.PI / 30.0;
            var s = Math.sin(a);
            var c = Math.cos(a);
            dc.drawLine(_cx + r1 * s, _cy - r1 * c, _cx + (r1 - len) * s, _cy - (r1 - len) * c);
        }
    }

    // Кольцо прогресса по бокам, снизу вверх.
    // Углы Garmin: 0° = 3 часа, против часовой стрелки положительные.
    private function drawRing(dc, left, frac, color) {
        var span = MchiTheme.RING_SPAN;
        var r = _w / 2 - _w * MchiTheme.RING_INSET;
        var pen = _w * MchiTheme.RING_PEN;
        if (pen < 4) {
            pen = 4;
        }
        var start = left ? 180 + span / 2 : 360 - span / 2;
        var dir = left ? Graphics.ARC_CLOCKWISE : Graphics.ARC_COUNTER_CLOCKWISE;
        var stop = left ? start - span : (start + span) % 360;

        dc.setPenWidth(pen);
        dc.setColor(MchiTheme.INK_700, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(_cx, _cy, r, dir, start, stop);

        if (frac == null) {
            return;
        }
        if (frac < 0.0) {
            frac = 0.0;
        } else if (frac > 1.0) {
            frac = 1.0;
        }

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var sweep = (span * frac).toNumber();
        if (sweep > 0) {
            var end = left ? start - sweep : (start + sweep) % 360;
            dc.drawArc(_cx, _cy, r, dir, start, end);
        }

        // Скруглённые концы: точка в начале и «бусина» на текущем значении.
        dotAt(dc, r, start, pen / 2);
        var endDeg = left ? start - span * frac : start + span * frac;
        dotAt(dc, r, endDeg, pen * 0.85);
        dc.setColor(_bg, Graphics.COLOR_TRANSPARENT);
        dotAt(dc, r, endDeg, pen * 0.3);
    }

    private function dotAt(dc, r, deg, radius) {
        var rad = Math.toRadians(deg);
        dc.fillCircle(_cx + r * Math.cos(rad), _cy - r * Math.sin(rad), radius);
    }

    // «ПН 15 ДЕК». Названия берём из своих строк: системный toUpper() портит кириллицу.
    private function drawDate(dc) {
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var text = _days[(info.day_of_week - 1) % 7] + "  " + info.day + "  " + _months[(info.month - 1) % 12];
        dc.setColor(MchiTheme.TEXT_2, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h * MchiTheme.Y_DATE, Graphics.FONT_XTINY, text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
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

    // ------------------------------------------------------------------
    // Индикаторы МЧИ: Intervals, Garmin, план на следующую неделю, оценка
    // ------------------------------------------------------------------

    private function drawChips(dc, feed) {
        var score = feed["score"];
        var chips = [
            ["I", stateColor(feed["iv"])],
            ["G", stateColor(feed["gm"])],
            [_chipPlan, stateColor(feed["next"])],
            [score != null ? score.toNumber() + "/10" : "-/10", scoreColor(score)]
        ];

        var font = Graphics.FONT_XTINY;
        var h = dc.getFontHeight(font) * 0.9;
        var gap = _w * 0.015;
        var pad = _w * 0.018;
        var total = -gap;
        var widths = new [chips.size()];
        for (var i = 0; i < chips.size(); i++) {
            widths[i] = dc.getTextWidthInPixels(chips[i][0], font) + pad * 2;
            total += widths[i] + gap;
        }

        var x = _cx - total / 2;
        var y = _h * MchiTheme.Y_CHIPS;
        dc.setPenWidth(2);
        for (var i = 0; i < chips.size(); i++) {
            dc.setColor(chips[i][1], Graphics.COLOR_TRANSPARENT);
            dc.drawRoundedRectangle(x, y - h / 2, widths[i], h, h / 2);
            dc.drawText(x + widths[i] / 2, y, font, chips[i][0],
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            x += widths[i] + gap;
        }
    }

    // ok/published — зелёный, ready/partial — оранжевый, error — красный, нет — тусклый.
    private function stateColor(state) {
        if (state == null) {
            return MchiTheme.INK_500;
        }
        if (state.equals("ok") || state.equals("published")) {
            return MchiTheme.GRASS;
        }
        if (state.equals("ready") || state.equals("partial") || state.equals("stale")) {
            return MchiTheme.ORANGE;
        }
        if (state.equals("error")) {
            return MchiTheme.SIGNAL;
        }
        return MchiTheme.INK_500;
    }

    private function scoreColor(score) {
        if (score == null) {
            return MchiTheme.INK_500;
        }
        if (score >= 8) {
            return MchiTheme.GRASS;
        }
        if (score >= 5) {
            return MchiTheme.LIME;
        }
        if (score >= 3) {
            return MchiTheme.ORANGE;
        }
        return MchiTheme.SIGNAL;
    }

    // ------------------------------------------------------------------
    // Тренировка дня и дорожка недели со слоником
    // ------------------------------------------------------------------

    private function drawToday(dc, feed) {
        var font = Graphics.FONT_XTINY;
        var y = _h * MchiTheme.Y_TODAY;
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        if (feed == null || (feed["title"] == null && feed["rest"] != true)) {
            dc.setColor(MchiTheme.MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_cx, y, font, "mchi.site", just);
            return;
        }

        var text;
        var color = _accent;
        if (feed["rest"] == true) {
            text = feed["title"] != null ? feed["title"] : _rest;
            color = MchiTheme.CYAN;
        } else {
            text = feed["title"];
            var sub = feed["subtitle"];
            if (sub != null) {
                var both = text + " · " + sub;
                if (dc.getTextWidthInPixels(both, font) <= _w * 0.62) {
                    text = both;
                }
            }
        }
        if (feed["done"] == true) {
            color = MchiTheme.GRASS;
        }

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, y, font, text, just);

        // Галочка, если тренировка уже выполнена.
        if (feed["done"] == true) {
            var x = _cx - dc.getTextWidthInPixels(text, font) / 2 - _w * 0.045;
            var s = _w * 0.012;
            dc.setPenWidth(3);
            dc.drawLine(x - s, y, x, y + s);
            dc.drawLine(x, y + s, x + s * 2, y - s * 1.5);
        }
    }

    // Дорожка недели: слоник бежит от понедельника к воскресенью по выполненным км.
    // Без данных mchi.site дорожка показывает шаги за день.
    private function drawTrack(dc, feed) {
        var frac = null;
        var left = "";
        var right = "";

        if (feed != null && feed["wkPlan"] != null && feed["wkPlan"] > 0) {
            var done = feed["wkDone"] != null ? feed["wkDone"] : 0.0;
            frac = done / feed["wkPlan"];
            if (feed["wkIdx"] != null && feed["wkTotal"] != null) {
                left = feed["wkIdx"].toNumber() + "/" + feed["wkTotal"].toNumber();
            }
            right = done.format("%.0f") + "/" + feed["wkPlan"].format("%.0f") + " " + _captions[F_DISTANCE];
        } else {
            var info = ActivityMonitor.getInfo();
            frac = MchiData.ratio(info.steps, info.stepGoal);
            left = _captions[F_STEPS];
            right = frac != null ? (frac * 100).format("%d") + "%" : "--";
        }
        if (frac == null) {
            frac = 0.0;
        } else if (frac > 1.0) {
            frac = 1.0;
        }

        var x0 = _cx - _w * MchiTheme.TRACK_HALF;
        var x1 = _cx + _w * MchiTheme.TRACK_HALF;
        var y = _h * MchiTheme.Y_TRACK;
        var xp = x0 + (x1 - x0) * frac;
        var pen = (_w * 0.012).toNumber();

        dc.setPenWidth(pen);
        dc.setColor(MchiTheme.INK_700, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x0, y, x1, y);
        if (xp > x0) {
            dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
            dc.drawLine(x0, y, xp, y);
        }
        // Финишный флажок
        dc.setColor(frac >= 1.0 ? _accent : MchiTheme.MUTED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(x1, y, x1, y - _h * 0.05);
        dc.fillRectangle(x1, y - _h * 0.05, _w * 0.03, _h * 0.022);

        if (_elephant != null) {
            var ew = _elephant.getWidth();
            var ex = xp - ew / 2;
            if (ex < x0 - ew / 3) {
                ex = x0 - ew / 3;
            }
            if (ex > x1 - ew * 0.8) {
                ex = x1 - ew * 0.8;
            }
            dc.drawBitmap(ex, y - _elephant.getHeight() + pen, _elephant);
        }

        var ly = y + _h * 0.042;
        dc.setColor(MchiTheme.MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x0, ly, Graphics.FONT_XTINY, left,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(x1, ly, Graphics.FONT_XTINY, right,
            Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ------------------------------------------------------------------
    // Поля у времени
    // ------------------------------------------------------------------

    private function drawField(dc, x, y, type, clock, feed) {
        if (type == F_SECONDS && _lowPower) {
            return;
        }
        var f = fieldData(type, clock, feed);
        if (f == null) {
            return;
        }
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(MchiTheme.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y - _h * 0.022, Graphics.FONT_TINY, f[0], just);
        dc.setColor(f[2], Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + _h * 0.036, Graphics.FONT_XTINY, f[1], just);
    }

    // Режим Always On на AMOLED: только время, тусклым цветом, и каждую минуту
    // сдвигается на несколько пикселей, чтобы экран не выгорал (<10% пикселей).
    private function drawAlwaysOn(dc, clock, hm) {
        dc.setColor(Graphics.COLOR_TRANSPARENT, Graphics.COLOR_BLACK);
        dc.clear();
        var dx = ((clock.min % 5) - 2) * 6;
        var dy = (((clock.min / 5) % 5) - 2) * 6;
        dc.setColor(MchiTheme.MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx + dx, _cy + dy, Graphics.FONT_NUMBER_MEDIUM, hm[0] + ":" + hm[1],
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        // Маленький слоник под временем: он тоже сдвигается вместе с временем.
        if (_elephant != null && _showElephant) {
            dc.drawBitmap(_cx + dx - _elephant.getWidth() / 2, _cy + dy + _h * 0.08, _elephant);
        } else {
            dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(_cx + dx, _cy + dy + _h * 0.13, 3);
        }
    }

    // ------------------------------------------------------------------
    // Данные
    // ------------------------------------------------------------------

    // Возвращает [значение, подпись, цвет подписи] или null.
    private function fieldData(type, clock, feed) {
        if (type <= F_OFF || type >= _captions.size()) {
            return null;
        }
        var cap = _captions[type];
        var info = ActivityMonitor.getInfo();
        var v = null;
        var color = _accent;

        switch (type) {
            case F_HR:
                v = MchiData.heartRate();
                color = MchiTheme.MAGENTA;
                break;
            case F_STEPS:
                v = MchiData.compact(info.steps);
                color = MchiTheme.LIME;
                break;
            case F_CALORIES:
                v = MchiData.compact(info.calories);
                color = MchiTheme.ORANGE;
                break;
            case F_BODY_BATTERY:
                v = MchiData.bodyBattery();
                color = MchiTheme.CYAN;
                break;
            case F_STRESS:
                v = MchiData.stress();
                color = MchiTheme.VIOLET;
                break;
            case F_BATTERY:
                v = System.getSystemStats().battery.format("%d") + "%";
                color = MchiTheme.GRASS;
                break;
            case F_DISTANCE:
                v = MchiData.distance();
                if (System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE) {
                    cap = "MI";
                }
                color = MchiTheme.CYAN;
                break;
            case F_FLOORS:
                v = (info has :floorsClimbed) ? info.floorsClimbed : null;
                color = MchiTheme.ORANGE;
                break;
            case F_ACTIVE_MIN:
                v = ((info has :activeMinutesWeek) && info.activeMinutesWeek != null)
                    ? info.activeMinutesWeek.total : null;
                color = MchiTheme.LIME;
                break;
            case F_RECOVERY:
                v = (info has :timeToRecovery) ? info.timeToRecovery : null;
                color = MchiTheme.VIOLET;
                break;
            case F_TEMPERATURE:
                v = MchiData.temperature();
                color = MchiTheme.ORANGE;
                break;
            case F_NOTIFICATIONS:
                v = System.getDeviceSettings().notificationCount;
                color = MchiTheme.MAGENTA;
                break;
            case F_MCHI_READINESS:
                v = feedNumber(feed, "readiness");
                break;
            case F_SECONDS:
                v = clock.sec.format("%02d");
                color = MchiTheme.MUTED;
                break;
            case F_WEEK_KM:
                v = feedNumber(feed, "wkDone");
                color = MchiTheme.LIME;
                break;
            case F_RACE_DAYS:
                v = feedNumber(feed, "race");
                color = MchiTheme.MAGENTA;
                break;
            case F_LAST_SCORE:
                v = feedNumber(feed, "score");
                color = scoreColor(v);
                break;
        }

        if (v == null) {
            v = "--";
        }
        return [v.toString(), cap, color];
    }

    private function feedNumber(feed, key) {
        if (feed == null || feed[key] == null) {
            return null;
        }
        return feed[key].toNumber();
    }

    // Доля 0..1 для колец или null, если данных нет.
    private function ringValue(type, feed) {
        var info = ActivityMonitor.getInfo();
        switch (type) {
            case R_STEPS:
                return MchiData.ratio(info.steps, info.stepGoal);
            case R_BODY_BATTERY:
                return MchiData.ratio(MchiData.bodyBattery(), 100);
            case R_BATTERY:
                return System.getSystemStats().battery / 100.0;
            case R_ACTIVE_MIN:
                if ((info has :activeMinutesWeek) && info.activeMinutesWeek != null) {
                    return MchiData.ratio(info.activeMinutesWeek.total, info.activeMinutesWeekGoal);
                }
                return null;
            case R_FLOORS:
                if (info has :floorsClimbed) {
                    return MchiData.ratio(info.floorsClimbed, info.floorsClimbedGoal);
                }
                return null;
            case R_STRESS:
                return MchiData.ratio(MchiData.stress(), 100);
            case R_MCHI_READINESS:
                return (feed != null) ? MchiData.ratio(feed["readiness"], 100) : null;
            case R_WEEK_KM:
                return (feed != null) ? MchiData.ratio(feed["wkDone"], feed["wkPlan"]) : null;
        }
        return null;
    }

    // Данные mchi.site, если они не старше суток.
    // В режиме «Демо-данные» показывает пример, чтобы оценить вид без сервера.
    private function freshFeed() {
        if (_demo) {
            return {
                "code" => 200, "ts" => Time.now().value(),
                "title" => "ИНТЕРВАЛЫ 6×800", "subtitle" => "Z4 · 52'",
                "done" => false, "rest" => false,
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
