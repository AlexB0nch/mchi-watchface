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
    F_MCHI_READINESS = 13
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
    R_MCHI_READINESS = 7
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
    private var _logo = null;
    private var _captions = [];

    // Настройки
    private var _accent = MchiTheme.LIME;
    private var _second = MchiTheme.CYAN;
    private var _bg = 0x000000;
    private var _fields = [F_HR, F_STEPS, F_BODY_BATTERY];
    private var _ringLeft = R_STEPS;
    private var _ringRight = R_BODY_BATTERY;
    private var _showSeconds = true;
    private var _showLogo = true;
    private var _showTicks = true;
    private var _showFeed = true;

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
            WatchUi.loadResource(Rez.Strings.CapMchi)
        ];
    }

    // ------------------------------------------------------------------
    // Настройки
    // ------------------------------------------------------------------

    function loadSettings() as Void {
        _accent = pick(MchiTheme.ACCENTS, readNumber("AccentColor", 0));
        _second = pick(MchiTheme.ACCENTS, readNumber("SecondColor", 1));
        _bg = pick(MchiTheme.BACKGROUNDS, readNumber("BgStyle", 0));
        _fields = [
            readNumber("Field1", F_HR),
            readNumber("Field2", F_STEPS),
            readNumber("Field3", F_BODY_BATTERY)
        ];
        _ringLeft = readNumber("LeftRing", R_STEPS);
        _ringRight = readNumber("RightRing", R_BODY_BATTERY);
        _showSeconds = readBool("ShowSeconds", true);
        _showLogo = readBool("ShowLogo", true);
        _showTicks = readBool("ShowTicks", true);
        _showFeed = readBool("ShowFeed", true);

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

        dc.setColor(Graphics.COLOR_TRANSPARENT, _bg);
        dc.clear();

        if (_showTicks) {
            drawTicks(dc);
        }
        drawRing(dc, true, ringValue(_ringLeft), _accent);
        drawRing(dc, false, ringValue(_ringRight), _second);

        if (_showLogo && _logo != null) {
            dc.drawBitmap(_cx - _logo.getWidth() / 2, _h * MchiTheme.Y_LOGO, _logo);
        }

        drawDate(dc);

        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(MchiTheme.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h * MchiTheme.Y_HOURS, _timeFont, hm[0], center);
        dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h * MchiTheme.Y_MINUTES, _timeFont, hm[1], center);

        if (_showSeconds && !_lowPower) {
            dc.setColor(MchiTheme.MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_cx + _w * MchiTheme.X_SECONDS, _h * MchiTheme.Y_MINUTES,
                Graphics.FONT_TINY, clock.sec.format("%02d"), center);
        }

        drawFields(dc);

        if (_showFeed) {
            drawFeed(dc);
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

    // 60 рисок по краю, каждая пятая длиннее и светлее.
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

    // Кольцо прогресса: левое идёт от 7:30 вверх к 10:30, правое — от 4:30 к 1:30.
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

    // «ПН 14 ДЕК» — названия дня и месяца берутся на языке часов.
    private function drawDate(dc) {
        var info = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var text = Lang.format("$1$  $2$  $3$", [info.day_of_week, info.day, info.month]);
        dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h * MchiTheme.Y_DATE, Graphics.FONT_TINY, text.toUpper(),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawFields(dc) {
        var xs = [_cx - _w * MchiTheme.X_FIELD, _cx, _cx + _w * MchiTheme.X_FIELD];
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        for (var i = 0; i < 3; i++) {
            var f = fieldData(_fields[i]);
            if (f == null) {
                continue;
            }
            dc.setColor(MchiTheme.WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(xs[i], _h * MchiTheme.Y_VALUE, Graphics.FONT_TINY, f[0], center);
            dc.setColor(f[2], Graphics.COLOR_TRANSPARENT);
            dc.drawText(xs[i], _h * MchiTheme.Y_CAPTION, Graphics.FONT_XTINY, f[1], center);
        }
    }

    // Нижняя строка: тренировка дня из mchi.site, иначе просто адрес сайта.
    private function drawFeed(dc) {
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        var feed = freshFeed();
        if (feed != null && feed["title"] != null) {
            dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_cx, _h * MchiTheme.Y_FEED, Graphics.FONT_XTINY, feed["title"], center);
            if (feed["subtitle"] != null) {
                dc.setColor(MchiTheme.TEXT_2, Graphics.COLOR_TRANSPARENT);
                dc.drawText(_cx, _h * MchiTheme.Y_FEED2, Graphics.FONT_XTINY, feed["subtitle"], center);
            }
        } else {
            dc.setColor(MchiTheme.MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_cx, _h * MchiTheme.Y_FEED, Graphics.FONT_XTINY, "mchi.site", center);
        }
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
        dc.setColor(_accent, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_cx + dx, _cy + dy + _h * 0.13, 3);
    }

    // ------------------------------------------------------------------
    // Данные
    // ------------------------------------------------------------------

    // Возвращает [значение, подпись, цвет подписи] или null.
    private function fieldData(type) {
        if (type <= F_OFF || type >= _captions.size()) {
            return null;
        }
        var cap = _captions[type];
        var info = ActivityMonitor.getInfo();
        var feed = freshFeed();
        var v = null;
        var color = _accent;

        switch (type) {
            case F_HR:
                v = MchiData.heartRate();
                color = MchiTheme.MAGENTA;
                break;
            case F_STEPS:
                v = info.steps;
                color = MchiTheme.LIME;
                break;
            case F_CALORIES:
                v = info.calories;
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
                v = (feed != null) ? feed["readiness"] : null;
                color = _accent;
                break;
        }

        if (v == null) {
            v = "--";
        }
        return [v.toString(), cap, color];
    }

    // Доля 0..1 для колец или null, если данных нет.
    private function ringValue(type) {
        var info = ActivityMonitor.getInfo();
        var feed = freshFeed();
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
        }
        return null;
    }

    // Данные mchi.site, если они не старше суток.
    private function freshFeed() {
        var feed = Application.Storage.getValue("mchi");
        if (!(feed instanceof Dictionary)) {
            return null;
        }
        var ts = feed["ts"];
        if (ts == null || Time.now().value() - ts > 24 * 3600) {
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
