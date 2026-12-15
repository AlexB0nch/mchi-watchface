import Toybox.Lang;

// Палитра и раскладка циферблата. Это главный файл для своих правок:
// цвета взяты из дизайн-токенов mchi.site, координаты даны долями ширины/высоты
// экрана, поэтому одинаково работают на 390, 416 и 454 пикселях.
module MchiTheme {

    // --- Цвета mchi.site (docs/design/tokens/colors.css) ---
    const INK_900 = 0x0C0A22;   // фон сайта
    const INK_700 = 0x1C2452;   // дорожки колец и недели
    const INK_500 = 0x3C468F;   // «выключено»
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

    // --- Слоган по краю циферблата ---
    const SLOGAN_SIZE   = 0.040;  // высота шрифта, доля ширины
    const SLOGAN_RADIUS = 0.468;  // радиус строки, доля ширины

    // --- Раскладка (доли высоты экрана, центр строки) ---
    const Y_CHIPS   = 0.162;  // индикаторы МЧИ (или логотип)
    const Y_DATE    = 0.230;
    const Y_HOURS   = 0.352;
    const Y_MINUTES = 0.540;
    const Y_TODAY   = 0.664;  // тренировка дня
    const Y_TRACK   = 0.800;  // дорожка недели со слоником

    const X_SIDE     = 0.330; // боковые поля у времени, смещение от центра
    const TRACK_HALF = 0.200; // полудлина дорожки недели

    // --- Кольца прогресса по бокам ---
    const RING_SPAN  = 66;     // градусов на каждое кольцо
    const RING_INSET = 0.040;  // отступ от края (доля ширины)
    const RING_PEN   = 0.022;  // толщина (доля ширины)
}
