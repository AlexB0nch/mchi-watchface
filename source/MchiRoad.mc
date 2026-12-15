import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Дорога недели: она же граница между чёрной половиной и цветной панелью.
// Форма задаётся опорными точками MchiTheme.ROAD.
class MchiRoad {

    // Панель рисуется одним многоугольником, а Garmin разрешает в нём 64 точки:
    // 60 точек дороги и 2 угла экрана.
    private const COUNT = 60;

    private var _w;
    private var _pts = [];
    private var _first = 0;   // видимый участок: низ экрана (старт) и верх (финиш)
    private var _last = 0;

    function initialize(width) {
        _w = width;
        build();
    }

    // Плавная кривая через опорные точки (Катмулл — Ром), затем точки на равном расстоянии.
    private function build() {
        var c = MchiTheme.ROAD;
        var raw = [];
        for (var i = 0; i < c.size() - 1; i++) {
            var a = c[i > 0 ? i - 1 : 0];
            var b = c[i];
            var d = c[i + 1];
            var e = c[i + 2 < c.size() ? i + 2 : i + 1];
            for (var k = 0; k < 12; k++) {
                var t = k / 12.0;
                raw.add([curve(a[0], b[0], d[0], e[0], t) * _w, curve(a[1], b[1], d[1], e[1], t) * _w]);
            }
        }
        var end = c[c.size() - 1];
        raw.add([end[0] * _w, end[1] * _w]);

        var total = 0.0;
        for (var i = 1; i < raw.size(); i++) {
            total += dist(raw[i - 1], raw[i]);
        }
        var step = total / (COUNT - 1);

        _pts = [raw[0]];
        var walked = 0.0;
        var next = step;
        for (var i = 1; i < raw.size(); i++) {
            var len = dist(raw[i - 1], raw[i]);
            while (next <= walked + len && _pts.size() < COUNT - 1) {
                _pts.add(between(raw[i - 1], raw[i], (next - walked) / len));
                next += step;
            }
            walked += len;
        }
        _pts.add(raw[raw.size() - 1]);

        var center = [_w / 2.0, _w / 2.0];
        _first = 0;
        while (_first < COUNT - 2 && dist(_pts[_first], center) > _w * 0.46) {
            _first++;
        }
        _last = COUNT - 1;
        while (_last > _first + 1 && dist(_pts[_last], center) > _w * 0.40) {
            _last--;
        }
    }

    private function curve(a, b, c, d, t) {
        return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t
            + (3 * b - a - 3 * c + d) * t * t * t);
    }

    private function dist(p, q) {
        var dx = p[0] - q[0];
        var dy = p[1] - q[1];
        return Math.sqrt(dx * dx + dy * dy);
    }

    private function between(p, q, t) {
        return [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t];
    }

    // Фон. Сначала панель на весь экран, потом левая половина поверх неё до середины дороги.
    function drawBackground(dc, bg, panel, gradient, panelTo) {
        if (!gradient) {
            dc.setColor(Graphics.COLOR_TRANSPARENT, bg);
            dc.clear();
            var poly = _pts.slice(0, null);
            poly.add([_w, 0]);
            poly.add([_w, _w]);
            dc.setColor(panel, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(poly);
            return;
        }

        // Панель: широкие диагональные полосы от левого верхнего угла к правому нижнему.
        var steps = 72;
        var size = _w * 1.0;
        dc.setPenWidth(_w * 1.4143 / steps + 3);
        for (var k = 0; k <= steps; k++) {
            var t = k.toFloat() / steps;
            var d = 2 * size * t;
            dc.setColor(MchiColor.mix(panel, panelTo, t * t * (3 - 2 * t)), Graphics.COLOR_TRANSPARENT);
            dc.drawLine(d, 0, 0, d);
        }

        // Левая половина: горизонтальные полоски по 2 пикселя до середины дороги.
        var i = COUNT - 1;
        for (var y = 0; y < _w; y += 2) {
            while (i > 0 && _pts[i - 1][1] <= y) {
                i--;
            }
            var x = _pts[i][0];
            if (i > 0) {
                var a = _pts[i];
                var b = _pts[i - 1];
                x = a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]);
            }
            dc.setColor(MchiColor.stops(MchiTheme.LEFT_STOPS, y.toFloat() / _w), Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(0, y, x, 2);
        }
    }

    // Дорога со слоником поверх фона и цифр времени.
    // frac — доля пройденного, 0..1. elephant может быть null.
    function drawRoad(dc, frac, done, doneTo, elephant) {
        var width = _w * MchiTheme.ROAD_WIDTH;
        stroke(dc, 0, COUNT - 1, null, width + _w * MchiTheme.ROAD_EDGE * 2, Graphics.COLOR_BLACK);
        stroke(dc, 0, COUNT - 1, null, width, MchiTheme.INK_700);

        var pos = _first + (_last - _first) * frac;
        var i = Math.floor(pos).toNumber();
        if (i > COUNT - 2) {
            i = COUNT - 2;
        }
        var here = between(_pts[i], _pts[i + 1], pos - i);
        if (frac > 0) {
            stroke(dc, 0, i, here, width, done);
            if (doneTo != null) {
                // Перелив вдоль пройденного пути: короткие куски поверх сплошной полосы.
                for (var k = 0; k < i; k += 2) {
                    var last = k + 3 >= i;
                    stroke(dc, k, last ? i : k + 3, last ? here : null, width,
                        MchiColor.mix(done, doneTo, k.toFloat() / i));
                }
            }
        }

        // Прерывистая разметка
        dc.setPenWidth(_w > 430 ? 3 : 2);
        dc.setColor(MchiTheme.PAPER, Graphics.COLOR_TRANSPARENT);
        for (var k = 0; k < COUNT - 1; k += 2) {
            dc.drawLine(_pts[k][0], _pts[k][1], _pts[k + 1][0], _pts[k + 1][1]);
        }

        drawFlag(dc, _pts[_last]);
        if (elephant != null) {
            drawElephant(dc, elephant, i, here);
        }
    }

    // Полоса шириной width по точкам start..to и дальше до tail (если он есть).
    // Рисуется многоугольниками: у толстых линий Garmin края получаются зубчатыми.
    private function stroke(dc, start, to, tail, width, color) {
        var line = _pts.slice(start, to + 1);
        if (tail != null && dist(_pts[to], tail) > 0.5) {
            line.add(tail);
        }
        var n = line.size();
        if (n < 2) {
            return;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        // В одном многоугольнике не больше 64 точек: по 25 с каждой стороны, с перекрытием.
        for (var from = 0; from < n - 1; from += 23) {
            var end = from + 24 < n - 1 ? from + 24 : n - 1;
            var side = [];
            var back = [];
            for (var i = from; i <= end; i++) {
                var a = line[i > 0 ? i - 1 : 0];
                var b = line[i < n - 1 ? i + 1 : n - 1];
                var len = dist(a, b);
                var nx = -(b[1] - a[1]) / len * width / 2;
                var ny = (b[0] - a[0]) / len * width / 2;
                side.add([line[i][0] + nx, line[i][1] + ny]);
                back.add([line[i][0] - nx, line[i][1] - ny]);
            }
            for (var i = back.size() - 1; i >= 0; i--) {
                side.add(back[i]);
            }
            dc.fillPolygon(side);
        }
    }

    private function drawFlag(dc, p) {
        var s = _w * 0.052;
        dc.setColor(MchiTheme.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawLine(p[0], p[1], p[0], p[1] - s);
        dc.fillPolygon([[p[0], p[1] - s], [p[0] + s * 0.8, p[1] - s * 0.72], [p[0], p[1] - s * 0.44]]);
    }

    // Слоник лезет вверх по дороге, наклон повторяет её изгиб.
    private function drawElephant(dc, bitmap, i, here) {
        var a = _pts[i > 3 ? i - 3 : 0];
        var b = _pts[i + 3 < COUNT ? i + 3 : COUNT - 1];
        var angle = Math.atan2(b[1] - a[1], b[0] - a[0]);
        if (angle < -0.85) {
            angle = -0.85;   // круче 49° он выглядит стоящим на хвосте
        }
        var feet = _w * 0.038;   // ноги — у правого края полотна
        var t = new Graphics.AffineTransform();
        t.rotate(angle.toFloat());
        t.translate(-bitmap.getWidth() / 2.0, feet - bitmap.getHeight());
        dc.drawBitmap2(here[0], here[1], bitmap, {
            :transform => t,
            :filterMode => Graphics.FILTER_MODE_BILINEAR
        });
    }
}
