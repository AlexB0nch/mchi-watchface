import Toybox.Lang;

// Палитра и раскладка циферблата «Тропа». Это главный файл для своих правок.
// Цвета взяты с mchi.site. Все координаты и размеры — доли ширины экрана,
// поэтому циферблат одинаково выглядит на 360, 390, 416, 454 и 466 пикселях.
module MchiTheme {

    // --- Цвета ---
    const INK_900 = 0x0C0A22;   // фон сайта и текст на цветном слое
    const TEXT_2  = 0xA9AECD;   // вторичный текст
    const MUTED   = 0x7B80A2;   // приглушённый текст
    const SLOGAN  = 0x9670FF;   // верхняя половина слогана

    const LIME    = 0xC6F32B;
    const CYAN    = 0x22E5D6;
    const MAGENTA = 0xFF2D8A;
    const ORANGE  = 0xFF6B1A;
    const VIOLET  = 0x7B4DFF;
    const GRASS   = 0x5FE03C;
    const SIGNAL  = 0xFF404A;
    const WHITE   = 0xFFFFFF;
    const YELLOW  = 0xFFC93D;
    const PULSE   = 0xFF4D94;   // график и число пульса на тёмном слое
    const SKY     = 0x9BD8FF;   // значок погоды

    // Порядок совпадает со списком цветов в tools/make_settings.py.
    const ACCENTS = [LIME, CYAN, MAGENTA, ORANGE, VIOLET, GRASS, WHITE];
    const BACKGROUNDS = [0x000000, INK_900];

    // --- Слои справа ---
    const CUTS = [0.339, 0.584, 0.719];     // границы слоёв по высоте
    const CUT_SLOPE = 0.012;                // наклон разреза
    const LAYER_TOP = INK_900;
    const LAYER_LOW = 0x0A3B45;
    const NIGHT_MID = 0x1A1645;             // стиль «Ночь»
    const NIGHT_LOW = 0x0A323C;

    // --- Градиенты (настройка «Градиенты») ---
    // Зелёный слой: цвет, в который перетекает каждый из ACCENTS по диагонали сверху вниз.
    const ACCENTS_TO = [0x2FE3A0, 0x6C8CFF, 0xFF8A3D, YELLOW, 0xE04DFF, 0xC6F32B, 0xA9C4FF];
    // Чёрная половина сверху вниз: [доля высоты, цвет]. Середина чёрная, чтобы время читалось.
    const LEFT_STOPS = [[0.0, 0x2A1470], [0.34, 0x05030F], [0.66, 0x02060A], [1.0, 0x06404A]];

    // --- Дорога: опорные точки снизу вверх [x, y]. Двигайте их, чтобы изогнуть разрез ---
    const ROAD = [
        [0.228, 1.080], [0.366, 0.911], [0.522, 0.750], [0.513, 0.549],
        [0.516, 0.375], [0.581, 0.196], [0.613, -0.058]
    ];
    const ROAD_HALF  = 0.0433;      // половина ширины полотна вместе с кромкой
    const NEON_AT    = 0.0300;      // неоновые линии: расстояние от середины дороги
    const NEON_GLOW  = 0.0240;
    const NEON_CORE  = 0.0087;
    const ROAD_DIM   = 0x4A4F86;    // ещё не пройдено
    const ROAD_DOTS  = 0xFFE9A8;    // разметка пройденного
    const NEON       = [[0.0, MAGENTA], [0.5, ORANGE], [1.0, 0xFFE14D]];   // «Оранжевый» цвет дороги

    // --- Левая половина ---
    const X_DATE    = 0.394;    // день недели и под ним дата
    const Y_WEEKDAY = 0.128;
    const Y_DATE    = 0.190;
    const DATE_WIDTH = 0.290;   // длинные дни недели печатаются шрифтом поменьше
    const X_TIME    = 0.505;    // правый край цифр: он чуть заходит под дорогу
    const Y_HOURS   = 0.368;
    const Y_MINUTES = 0.612;
    const Y_FIELDS  = [0.765, 0.826];   // две строки под временем, одна под другой

    // --- Правая половина: высота строк и самый крупный размер каждой ---
    const X_SPARK    = 0.022;   // отступ графика пульса от дороги
    const Y_SPARK_0  = 0.118;   // верх и низ графика пульса
    const Y_SPARK_1  = 0.228;
    const Y_PULSE    = 0.286;
    const Y_WEATHER  = 0.152;   // когда вверху тренировка
    const Y_TITLE    = 0.214;
    const Y_WORKOUT  = 0.284;
    const Y_ROW_1    = 0.411;
    const Y_ROW_2    = 0.520;
    const Y_ROW_3    = 0.652;
    const Y_BATTERY  = 0.803;

    // Заряд: полоса вдоль дороги, снизу вверх
    const LANE_FROM  = 0.942;
    const LANE_TO    = 0.752;
    const LANE_AT    = 0.072;   // расстояние от середины дороги
    const LANE_WIDTH = 0.019;

    // mchi.site дугой по нижнему краю: радиус и угол центра
    const SITE_RADIUS = 0.467;
    const SITE_ANGLE  = 289;

    // --- Слоган по левому краю: радиус и углы центра строк (0° = 3 часа, против часовой) ---
    const SLOGAN_RADIUS = 0.472;
    const SLOGAN_TOP    = 139;
    const SLOGAN_BOTTOM = 210;

    // --- Размеры шрифтов ---
    const SIZE_SLOGAN = 0.037;
    const SIZE_SITE   = 0.052;
    const SIZE_TITLE_MIN = 0.048;   // мельче название тренировки не печатается
    const SIZE_MEDIUM = 0.058;  // дата
    const SIZE_LARGE  = 0.072;  // день недели
}
