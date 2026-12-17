import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Дорога недели: она же граница между чёрной половиной и цветными слоями.
// Форма задаётся опорными точками MchiTheme.ROAD.
class MchiRoad {

    // Левая половина рисуется одним многоугольником, а Garmin разрешает в нём 64 точки:
    // 60 точек дороги и 2 угла экрана.
    private const COUNT = 60;

    private var _w;
    private var _pts = [];
    private var _normals = [];   // единичный вектор вправо от дороги в каждой точке
    private var _first = 0;      // видимый участок: низ экрана (старт) и верх (финиш)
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

        for (var i = 0; i < COUNT; i++) {
            var a = _pts[i > 0 ? i - 1 : 0];
            var b = _pts[i < COUNT - 1 ? i + 1 : COUNT - 1];
            var len = dist(a, b);
            _normals.add([-(b[1] - a[1]) / len, (b[0] - a[0]) / len]);
        }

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

    // Край дороги на высоте y: side = 1 справа, -1 слева.
    function edge(y, side) {
        var i = COUNT - 1;
        while (i > 1 && _pts[i - 1][1] <= y) {
            i--;
        }
        var a = _pts[i];
        var b = _pts[i - 1];
        var x = a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]);
        return x + side * _w * MchiTheme.ROAD_HALF / _normals[i][0];
    }

    // Фон. Сначала слои на весь экран, потом левая половина поверх них до середины дороги.
    function drawBackground(dc, night, bg, panel, gradient, panelTo) {
        var cuts = MchiTheme.CUTS;
        if (night) {
            dc.setColor(MchiTheme.LAYER_TOP, MchiTheme.LAYER_TOP);
            dc.clear();
            band(dc, cuts[0], cuts[1], MchiTheme.NIGHT_MID);
            band(dc, cuts[1], cuts[2], MchiTheme.NIGHT_LOW);
            for (var i = 0; i < 3; i++) {
                band(dc, cuts[i] - 0.0024, cuts[i] + 0.0024, panel);
            }
        } else {
            if (gradient) {
                // Широкие диагональные полосы от левого верхнего угла к правому нижнему.
                var steps = 72;
                dc.setPenWidth(_w * 1.4143 / steps + 3);
                for (var k = 0; k <= steps; k++) {
                    var t = k.toFloat() / steps;
                    var d = 2.0 * _w * t;
                    dc.setColor(MchiColor.mix(panel, panelTo, t * t * (3 - 2 * t)), Graphics.COLOR_TRANSPARENT);
                    dc.drawLine(d, 0, 0, d);
                }
            } else {
                dc.setColor(panel, panel);
                dc.clear();
            }
            band(dc, -0.1, cuts[0], MchiTheme.LAYER_TOP);
            band(dc, cuts[1], cuts[2], MchiTheme.LAYER_LOW);
        }

        if (!gradient) {
            var poly = _pts.slice(0, null);
            poly.add([0, 0]);
            poly.add([0, _w]);
            dc.setColor(bg, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(poly);
            return;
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

    // Слой с косым верхом и низом. Левый край спрятан под чёрной половиной.
    private function band(dc, from, to, color) {
        var k = _w * MchiTheme.CUT_SLOPE;
        var l = _w * 0.2;
        var r = _w * 1.03;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[l, _w * from + k], [r, _w * from - k], [r, _w * to - k], [l, _w * to + k]]);
    }

    // Неоновая дорога с героем поверх фона и цифр времени.
    // frac — доля пройденного, 0..1. stops — цвета пройденного снизу вверх. hero может быть null.
    function drawRoad(dc, frac, stops, hero) {
        stroke(dc, 0, COUNT - 1, null, 0, _w * MchiTheme.ROAD_HALF * 2, Graphics.COLOR_BLACK);

        var pos = _first + (_last - _first) * frac;
        var i = Math.floor(pos).toNumber();
        if (i > COUNT - 2) {
            i = COUNT - 2;
        }
        var part = pos - i;
        var at = _w * MchiTheme.NEON_AT;
        var core = _w * MchiTheme.NEON_CORE;
        for (var side = -1; side <= 1; side += 2) {
            stroke(dc, i, COUNT - 1, null, at * side, core * 0.55, MchiTheme.ROAD_DIM);
        }
        if (frac > 0) {
            // Сначала сияние, потом яркая линия: короткими кусками, чтобы цвет перетекал.
            for (var pass = 0; pass < 2; pass++) {
                for (var k = 0; k <= i; k += 4) {
                    var end = k + 4 < i ? k + 4 : i;
                    var color = MchiColor.stops(stops, k.toFloat() / (i > 0 ? i : 1));
                    if (pass == 0) {
                        color = MchiColor.mix(0x000000, color, 0.28);
                    }
                    for (var side = -1; side <= 1; side += 2) {
                        stroke(dc, k, end, end == i ? part : null, at * side,
                            pass == 0 ? _w * MchiTheme.NEON_GLOW : core, color);
                    }
                }
            }
        }

        // Разметка точками
        var r = _w > 430 ? 2 : 1.4;
        for (var k = 0; k < COUNT; k++) {
            dc.setColor(k <= pos ? MchiTheme.ROAD_DOTS : MchiTheme.ROAD_DIM, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(_pts[k][0], _pts[k][1], r);
        }

        drawFinish(dc);
        if (hero != null) {
            var here = between(_pts[i], _pts[i + 1], part);
            // В начале недели герой ждёт внизу дороги, но целиком на экране.
            for (var k = i; here[1] > _w * 0.83 && k < COUNT - 1; k++) {
                here = _pts[k + 1];
            }
            // Он чуть левее середины дороги: справа от него цифры.
            // Вверху дорога уходит вдаль, поэтому герой там меньше и не закрывает дату.
            var far = here[1] / _w;
            var size = far >= 0.45 ? 1.0 : 0.6 + 0.4 * (far > 0.1 ? far - 0.1 : 0) / 0.35;
            if (!(dc has :drawBitmap2) || !(Graphics has :AffineTransform)) {
                size = 1.0;
            }
            var w = hero.getWidth() * size;
            var x = here[0] - w * 0.54;
            var y = here[1] - hero.getHeight() * size * 0.55;
            if (far > 0.40 && far < 0.60 && x + w > _w * 0.579) {
                x = _w * 0.579 - w;
            }
            var drawn = false;
            if (size != 1.0 && (dc has :drawBitmap2) && (Graphics has :AffineTransform)) {
                try {
                    var t = new Graphics.AffineTransform();
                    t.scale(size, size);
                    dc.drawBitmap2(x, y, hero, { :transform => t, :filterMode => Graphics.FILTER_MODE_BILINEAR });
                    drawn = true;
                } catch (ex) {
                }
            }
            if (!drawn) {
                var uw = hero.getWidth();
                var ux = here[0] - uw * 0.54;
                if (far > 0.40 && far < 0.60 && ux + uw > _w * 0.579) {
                    ux = _w * 0.579 - uw;
                }
                dc.drawBitmap(ux, here[1] - hero.getHeight() * 0.55, hero);
            }
        }
    }

    // Полоса вдоль дороги от точки start до to (и ещё на долю tail дальше).
    // offset — сдвиг вправо от середины. Рисуется многоугольниками: у толстых линий
    // Garmin края получаются зубчатыми.
    private function stroke(dc, start, to, tail, offset, width, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var a = offset + width / 2;
        var b = offset - width / 2;
        // В одном многоугольнике не больше 64 точек: по 25 с каждой стороны, с перекрытием.
        for (var from = start; from == start || from < to; from += 23) {
            var end = from + 24 < to ? from + 24 : to;
            var line = [];
            var back = [];
            for (var i = from; i <= end; i++) {
                var p = _pts[i];
                var n = _normals[i];
                line.add([p[0] + n[0] * a, p[1] + n[1] * a]);
                back.add([p[0] + n[0] * b, p[1] + n[1] * b]);
            }
            if (end == to && tail != null && tail > 0.05 && to < COUNT - 1) {
                var p = between(_pts[to], _pts[to + 1], tail);
                var n = _normals[to];
                line.add([p[0] + n[0] * a, p[1] + n[1] * a]);
                back.add([p[0] + n[0] * b, p[1] + n[1] * b]);
            }
            if (line.size() > 1) {
                for (var i = back.size() - 1; i >= 0; i--) {
                    line.add(back[i]);
                }
                dc.fillPolygon(line);
            }
        }
    }

    // Финиш недели: клетчатая лента поперёк дороги.
    private function drawFinish(dc) {
        var p = _pts[_last];
        var n = _normals[_last];
        var half = _w * 0.0265;
        var c = half / 3;
        for (var k = 0; k < 6; k++) {
            for (var j = 0; j < 2; j++) {
                var u = -half + k * c;
                var v = j * c;
                dc.setColor((k + j) % 2 == 1 ? MchiTheme.WHITE : MchiTheme.INK_900, Graphics.COLOR_TRANSPARENT);
                // вдоль дороги вверх — это вектор (n.y, -n.x)
                dc.fillPolygon([
                    [p[0] + n[0] * u + n[1] * v, p[1] + n[1] * u - n[0] * v],
                    [p[0] + n[0] * (u + c) + n[1] * v, p[1] + n[1] * (u + c) - n[0] * v],
                    [p[0] + n[0] * (u + c) + n[1] * (v + c), p[1] + n[1] * (u + c) - n[0] * (v + c)],
                    [p[0] + n[0] * u + n[1] * (v + c), p[1] + n[1] * u - n[0] * (v + c)]
                ]);
            }
        }
    }

    // Заряд часов: вторая полоса справа от дороги, заполняется снизу вверх.
    function drawLane(dc, level, on, off) {
        var from = 0;
        while (_pts[from][1] > _w * MchiTheme.LANE_FROM) {
            from++;
        }
        var to = from;
        while (_pts[to + 1][1] >= _w * MchiTheme.LANE_TO) {
            to++;
        }
        var at = _w * MchiTheme.LANE_AT;
        var width = _w * MchiTheme.LANE_WIDTH;
        stroke(dc, from, to, null, at, width, off);
        cap(dc, to, 0, at, width, off);
        var pos = from + (to - from) * level;
        var i = Math.floor(pos).toNumber();
        stroke(dc, from, i, pos - i, at, width, on);
        cap(dc, from, 0, at, width, on);
        cap(dc, i, pos - i, at, width, on);
    }

    private function cap(dc, i, tail, at, width, color) {
        var p = tail > 0 ? between(_pts[i], _pts[i + 1], tail) : _pts[i];
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(p[0] + _normals[i][0] * at, p[1] + _normals[i][1] * at, width / 2);
    }
}
