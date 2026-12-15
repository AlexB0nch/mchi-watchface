import Toybox.Lang;

// Палитра и раскладка циферблата «Тропа». Это главный файл для своих правок.
// Цвета взяты с mchi.site. Все координаты и размеры — доли ширины экрана,
// поэтому циферблат одинаково выглядит на 390, 416 и 454 пикселях.
module MchiTheme {

    // --- Цвета ---
    const INK_900 = 0x0C0A22;   // фон сайта и текст на цветной панели
    const INK_700 = 0x1C2452;   // непройденная часть дороги
    const TEXT_2  = 0xA9AECD;   // вторичный текст
    const MUTED   = 0x7B80A2;   // приглушённый текст
    const PAPER   = 0xD8D8E6;   // разметка дороги
    const SLOGAN  = 0x9670FF;   // верхняя половина слогана

    const LIME    = 0xC6F32B;
    const CYAN    = 0x22E5D6;
    const MAGENTA = 0xFF2D8A;
    const ORANGE  = 0xFF6B1A;
    const VIOLET  = 0x7B4DFF;
    const GRASS   = 0x5FE03C;
    const SIGNAL  = 0xFF404A;
    const WHITE   = 0xFFFFFF;

    // Порядок совпадает со списком цветов в tools/make_settings.py.
    const ACCENTS = [LIME, CYAN, MAGENTA, ORANGE, VIOLET, GRASS, WHITE];
    const BACKGROUNDS = [0x000000, INK_900];

    // --- Градиенты (настройка «Градиенты») ---
    // Панель: цвет, в который перетекает каждый из ACCENTS по диагонали сверху вниз.
    const ACCENTS_TO = [0x2FE3A0, 0x6C8CFF, 0xFF8A3D, 0xFFC93D, 0xE04DFF, 0xC6F32B, 0xA9C4FF];
    // Чёрная половина сверху вниз: [доля высоты, цвет]. Середина чёрная, чтобы время читалось.
    const LEFT_STOPS = [[0.0, 0x2A1470], [0.34, 0x05030F], [0.66, 0x02060A], [1.0, 0x06404A]];

    // --- Дорога: опорные точки снизу вверх [x, y]. Двигайте их, чтобы изогнуть разрез ---
    const ROAD = [
        [0.228, 1.080], [0.366, 0.911], [0.522, 0.750], [0.513, 0.549],
        [0.522, 0.375], [0.607, 0.196], [0.643, -0.058]
    ];
    const ROAD_WIDTH = 0.062;   // ширина полотна
    const ROAD_EDGE  = 0.012;   // чёрная кромка с каждой стороны

    // --- Левая половина ---
    const X_DATE    = 0.414;    // день недели и под ним дата
    const Y_WEEKDAY = 0.128;
    const Y_DATE    = 0.190;
    const DATE_WIDTH = 0.290;   // длинные дни недели печатаются шрифтом поменьше
    const X_TIME    = 0.505;    // правый край цифр: он чуть заходит под дорогу
    const Y_HOURS   = 0.368;
    const Y_MINUTES = 0.612;
    const X_FIELD_1 = 0.226;    // поля под временем
    const X_FIELD_2 = 0.371;
    const Y_FIELDS  = 0.782;

    // --- Правая панель ---
    const X_PANEL     = 0.778;  // центр текста
    const PANEL_WIDTH = 0.370;  // самая длинная строка

    // Подпись mchi.site дугой по верхнему краю: радиус и угол центра
    const SITE_RADIUS = 0.452;
    const SITE_ANGLE  = 50;

    // Когда МЧИ подключён
    const X_CHIPS      = 0.765;
    const Y_CHIPS      = 0.272;
    const Y_TITLE      = 0.352;
    const Y_SUBTITLE   = 0.416;
    const Y_LINE_1     = 0.458;
    const Y_WEEK       = 0.518;
    const Y_WEEK_LABEL = 0.584;
    const Y_LINE_2     = 0.622;
    const Y_ROW_1      = 0.680;
    const X_ROW_2      = 0.743;
    const Y_ROW_2      = 0.772;

    // Пока МЧИ не подключён: пять крупных метрик столбиком [правый край числа, y]
    const METRICS = [[0.812, 0.268], [0.812, 0.384], [0.812, 0.500], [0.806, 0.616], [0.794, 0.732]];

    const X_BATTERY = 0.664;
    const Y_BATTERY = 0.860;

    // --- Слоган по левому краю: радиус и углы центра строк (0° = 3 часа, против часовой) ---
    const SLOGAN_RADIUS = 0.472;
    const SLOGAN_TOP    = 139;
    const SLOGAN_BOTTOM = 210;

    // --- Размеры шрифтов ---
    const SIZE_SLOGAN = 0.037;
    const SIZE_SMALL  = 0.048;  // подписи
    const SIZE_MEDIUM = 0.058;  // дата, вторая строка тренировки, заряд
    const SIZE_LARGE  = 0.072;  // день недели, название тренировки, пульс
    const SIZE_XL     = 0.098;  // числа на панели
}
