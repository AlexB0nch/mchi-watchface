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

    // --- Дорога: опорные точки снизу вверх [x, y]. Двигайте их, чтобы изогнуть разрез ---
    const ROAD = [
        [0.228, 1.080], [0.366, 0.911], [0.522, 0.750], [0.513, 0.549],
        [0.522, 0.375], [0.607, 0.196], [0.643, -0.058]
    ];
    const ROAD_WIDTH = 0.062;   // ширина полотна
    const ROAD_EDGE  = 0.012;   // чёрная кромка с каждой стороны

    // --- Левая половина ---
    const X_TIME    = 0.268;
    const Y_DATE    = 0.228;
    const Y_HOURS   = 0.402;
    const Y_MINUTES = 0.603;
    const X_FIELD_1 = 0.212;    // поля под временем
    const X_FIELD_2 = 0.352;
    const Y_FIELDS  = 0.746;

    // --- Правая панель, центр текста ---
    const X_PANEL      = 0.768;
    const PANEL_WIDTH  = 0.360; // самая длинная строка
    const X_CHIPS      = 0.785;
    const Y_CHIPS      = 0.250;
    const Y_TODAY      = 0.316;
    const Y_TITLE      = 0.366;
    const Y_SUBTITLE   = 0.420;
    const Y_WEEK_LABEL = 0.493;
    const Y_WEEK       = 0.563;
    const Y_ROW_1      = 0.672;
    const X_ROW_2      = 0.728;
    const Y_ROW_2      = 0.780;
    const X_BATTERY    = 0.640;
    const Y_BATTERY    = 0.868;
    // Разделители: [x0, x1, y]
    const LINES = [[0.625, 0.930, 0.458], [0.612, 0.924, 0.625], [0.600, 0.885, 0.724]];

    // --- Слоган по левому краю: радиус и углы центра строк (0° = 3 часа, против часовой) ---
    const SLOGAN_RADIUS = 0.470;
    const SLOGAN_TOP    = 130;
    const SLOGAN_BOTTOM = 205;

    // --- Размеры шрифтов ---
    const SIZE_SLOGAN = 0.036;
    const SIZE_SMALL  = 0.040;
    const SIZE_MEDIUM = 0.048;
    const SIZE_LARGE  = 0.060;
}
