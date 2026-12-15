import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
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

    // Температура из прогноза Garmin (приходит с телефона).
    function temperature() {
        if (!(Toybox has :Weather)) {
            return null;
        }
        var cond = Weather.getCurrentConditions();
        if (cond == null || cond.temperature == null) {
            return null;
        }
        var t = cond.temperature;
        if (System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE) {
            t = t * 9.0 / 5.0 + 32;
        }
        return t.format("%d") + "°";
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
