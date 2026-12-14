import Toybox.Lang;

// Палитра и раскладка циферблата. Это главный файл для своих правок:
// цвета взяты из CSS mchi.site, координаты даны долями ширины/высоты экрана,
// поэтому одинаково работают на 390, 416 и 454 пикселях.
module MchiTheme {

    // --- Цвета mchi.site ---
    const INK_900 = 0x0C0A22;   // фон сайта
    const INK_700 = 0x1C2452;   // дорожка колец
    const INK_500 = 0x3C468F;   // мелкие риски
    const TEXT_2  = 0xA9AECD;   // вторичный текст
    const MUTED   = 0x7B80A2;   // приглушённый текст

    const LIME    = 0xC6F32B;
    const CYAN    = 0x22E5D6;
    const MAGENTA = 0xFF2D8A;
    const ORANGE  = 0xFF6B1A;
    const VIOLET  = 0x7B4DFF;
    const GRASS   = 0x5FE03C;
    const SIGNAL  = 0xFF404A;
    const WHITE   = 0xFFFFFF;

    // Порядок совпадает со списком цветов в resources/settings/settings.xml.
    const ACCENTS = [LIME, CYAN, MAGENTA, ORANGE, VIOLET, GRASS, WHITE];
    const BACKGROUNDS = [0x000000, INK_900];

    // --- Раскладка (доли высоты экрана, центр строки) ---
    const Y_LOGO    = 0.080;  // верх логотипа
    const Y_DATE    = 0.225;
    const Y_HOURS   = 0.360;
    const Y_MINUTES = 0.558;
    const Y_VALUE   = 0.722;  // значения трёх полей
    const Y_CAPTION = 0.776;  // подписи полей
    const Y_FEED    = 0.856;  // строка mchi.site
    const Y_FEED2   = 0.906;

    const X_FIELD   = 0.20;   // смещение боковых полей от центра (доля ширины)
    const X_SECONDS = 0.27;

    // --- Кольца прогресса ---
    const RING_SPAN  = 80;     // градусов на каждое кольцо
    const RING_INSET = 0.075;  // отступ от края (доля ширины)
    const RING_PEN   = 0.022;  // толщина (доля ширины)
}
