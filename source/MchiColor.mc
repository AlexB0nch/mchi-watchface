import Toybox.Lang;

// Смешивание цветов для подписей и градиентов.
module MchiColor {

    // t = 0 — первый цвет, t = 1 — второй.
    function mix(a, b, t) {
        var r = ((a >> 16) & 0xFF) * (1 - t) + ((b >> 16) & 0xFF) * t;
        var g = ((a >> 8) & 0xFF) * (1 - t) + ((b >> 8) & 0xFF) * t;
        var c = (a & 0xFF) * (1 - t) + (b & 0xFF) * t;
        return (r.toNumber() << 16) | (g.toNumber() << 8) | c.toNumber();
    }

    // Цвет в точке t по списку [[доля, цвет], ...].
    function stops(list, t) {
        for (var i = 1; i < list.size(); i++) {
            if (t <= list[i][0]) {
                var from = list[i - 1];
                return mix(from[1], list[i][1], (t - from[0]) / (list[i][0] - from[0]));
            }
        }
        return list[list.size() - 1][1];
    }
}
