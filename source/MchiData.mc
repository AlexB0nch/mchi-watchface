import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Weather;

// Чтение метрик с часов. Каждая функция возвращает null, если данных нет,
// и тогда на циферблате будет «--».
module MchiData {

    // Пульс: текущий, а если датчик молчит — последний из истории.
    function heartRate() {
        var ai = Activity.getActivityInfo();
        if (ai != null && ai.currentHeartRate != null) {
            return ai.currentHeartRate;
        }
        if (ActivityMonitor has :getHeartRateHistory) {
            var s = ActivityMonitor.getHeartRateHistory(1, true).next();
            if (s != null && s.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                return s.heartRate;
            }
        }
        return null;
    }

    function bodyBattery() {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getBodyBatteryHistory)) {
            return lastSample(SensorHistory.getBodyBatteryHistory({ :period => 1 }));
        }
        return null;
    }

    function stress() {
        if ((Toybox has :SensorHistory) && (SensorHistory has :getStressHistory)) {
            return lastSample(SensorHistory.getStressHistory({ :period => 1 }));
        }
        return null;
    }

    function lastSample(it) {
        if (it == null) {
            return null;
        }
        var s = it.next();
        if (s != null && s.data != null) {
            return s.data.toNumber();
        }
        return null;
    }

    // Дистанция за день в км (или милях, если так настроены часы).
    function distance() {
        var cm = ActivityMonitor.getInfo().distance;
        if (cm == null) {
            return null;
        }
        var divisor = (System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE)
            ? 160934.4 : 100000.0;
        return (cm / divisor).format("%.1f");
    }

    // Пульс за последние четыре часа: 32 точки от старых к новым, null — если данных мало.
    function heartHistory() {
        if (!(Toybox has :SensorHistory) || !(SensorHistory has :getHeartRateHistory)) {
            return null;
        }
        var span = 4 * 3600;
        var it = SensorHistory.getHeartRateHistory({
            :period => new Time.Duration(span), :order => SensorHistory.ORDER_OLDEST_FIRST });
        if (it == null) {
            return null;
        }
        var start = Time.now().value() - span;
        var sum = new [32];
        var n = new [32];
        var s = it.next();
        while (s != null) {
            if (s.data != null && s.when != null) {
                var k = ((s.when.value() - start) * 32 / span).toNumber();
                if (k >= 0 && k < 32) {
                    sum[k] = (sum[k] != null ? sum[k] : 0) + s.data;
                    n[k] = (n[k] != null ? n[k] : 0) + 1;
                }
            }
            s = it.next();
        }
        // Пропуски (часы сняты) заполняются соседним значением.
        var out = [];
        var prev = null;
        for (var k = 0; k < 32; k++) {
            if (n[k] != null) {
                prev = sum[k].toFloat() / n[k];
            }
            if (prev != null) {
                out.add(prev);
            }
        }
        return out.size() >= 4 ? out : null;
    }

    // Погода из прогноза Garmin (приходит с телефона): [значок, "–3°"] или null.
    function weather() {
        if (!(Toybox has :Weather)) {
            return null;
        }
        var cond = Weather.getCurrentConditions();
        if (cond == null || cond.temperature == null) {
            return null;
        }
        return [MchiIcon.weather(cond.condition), degrees(cond.temperature)];
    }

    function temperature() {
        var now = weather();
        return now != null ? now[1] : null;
    }

    function degrees(t) {
        if (System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE) {
            t = t * 9.0 / 5.0 + 32;
        }
        return signed(Math.round(t).toNumber()) + "°";
    }

    // Минус — короткое тире: он той же ширины, что и цифры.
    function signed(n) {
        return n < 0 ? "–" + (-n) : n.toString();
    }

    // 12345 -> "12.3k", чтобы число помещалось сбоку от времени.
    function compact(n) {
        if (n == null) {
            return null;
        }
        if (n >= 10000) {
            return (n / 1000.0).format("%.1f") + "k";
        }
        return n.toString();
    }

    // Доля выполнения цели 0..1.
    function ratio(value, goal) {
        if (value == null || goal == null || goal <= 0) {
            return null;
        }
        return value.toFloat() / goal;
    }
}
