"""
Генерирует строки (англ./рус.) и меню настроек циферблата:
  resources/strings/strings.xml, resources-rus/strings/strings.xml,
  resources/settings/settings.xml
Правьте списки ниже и запускайте:  python tools/make_settings.py
Порядок пунктов в списках = номера в коде (enum в source/MchiFaceView.mc).
"""
from xml.sax.saxutils import escape

# Тексты на самом циферблате. Язык выбирается в настройках, поэтому оба варианта
# всегда лежат на часах одной строкой. Порядок частей — loadLanguage() в MchiFaceView.mc.
FACE = [
    # english, русский
    ("TOO SLOW TO WIN", "СЛИШКОМ МЕДЛЕННЫЙ, ЧТОБЫ ПОБЕДИТЬ"),
    ("TOO STUBBORN TO QUIT", "СЛИШКОМ УПРЯМЫЙ, ЧТОБЫ БРОСИТЬ"),
    ("Rest day", "Отдых"),
    ("km", "км"),
    ("mi", "ми"),
    # подписи полей, в том же порядке, что FIELDS ниже (первая — «Выключено»)
    ("-,bpm,steps,kcal,body,stress,battery,km,floors,active,recovery h,temp,alerts,ready,sec,km / week,race,score",
     "-,пульс,шагов,ккал,body,стресс,заряд,км,этажей,актив.,ч восст.,темп.,уведом.,готов,сек,км / нед,старт,оценка"),
    ("SUNDAY,MONDAY,TUESDAY,WEDNESDAY,THURSDAY,FRIDAY,SATURDAY",
     "ВОСКРЕСЕНЬЕ,ПОНЕДЕЛЬНИК,ВТОРНИК,СРЕДА,ЧЕТВЕРГ,ПЯТНИЦА,СУББОТА"),
    ("JANUARY,FEBRUARY,MARCH,APRIL,MAY,JUNE,JULY,AUGUST,SEPTEMBER,OCTOBER,NOVEMBER,DECEMBER",
     "ЯНВАРЯ,ФЕВРАЛЯ,МАРТА,АПРЕЛЯ,МАЯ,ИЮНЯ,ИЮЛЯ,АВГУСТА,СЕНТЯБРЯ,ОКТЯБРЯ,НОЯБРЯ,ДЕКАБРЯ"),
    ("d", "дн"),
    # состояния подключения по нижнему краю (вместо mchi.site)
    ("connecting", "подключаюсь"),
    ("bad code", "код не подошёл"),
    ("no connection", "нет связи"),
    ("token revoked", "токен отозван"),
    ("too many tries", "много попыток"),
    # дни недели коротко: для часов, где шрифт шире и полное слово не помещается
    ("SUN,MON,TUE,WED,THU,FRI,SAT", "ВС,ПН,ВТ,СР,ЧТ,ПТ,СБ"),
]
FACE_EN = "|".join(f[0] for f in FACE)
FACE_RU = "|".join(f[1] for f in FACE)

S = [
    # id, english, русский
    ("AppName", "MCHI Pulse", "МЧИ Pulse"),
    ("FaceEn", FACE_EN, FACE_EN), ("FaceRu", FACE_RU, FACE_RU),
    # заголовки настроек
    ("SLanguage", "Language / Язык", "Язык / Language"), ("SGradients", "Gradients", "Градиенты"),
    ("SAccent", "Main color", "Основной цвет"), ("SRoad", "Road color", "Цвет пройденной дороги"),
    ("SBg", "Background", "Фон"), ("SFont", "Time font", "Шрифт времени"),
    ("SField1", "Under time, line 1", "Под временем, строка 1"), ("SField2", "Under time, line 2", "Под временем, строка 2"),
    ("SStyle", "Style", "Стиль"), ("SHero", "Hero on the road", "Герой на дороге"),
    ("SBlock1", "Top block", "Верхний блок"), ("SBlock2", "Middle block", "Средний блок"),
    ("SBlock3", "Lower block", "Нижний блок"),
    ("SSlogan", "Slogan around the edge", "Слоган по краю"),
    ("SDemo", "Demo MCHI data", "Демо-данные МЧИ"),
    ("SCode", "Code from mchi.site", "Код с mchi.site"),
    ("SCodePrompt", "8 characters from mchi.site", "8 символов с mchi.site"),
]

COLORS = [("ColorLime", "Lime", "Лайм"), ("ColorCyan", "Cyan", "Бирюза"), ("ColorMagenta", "Magenta", "Маджента"),
          ("ColorOrange", "Orange", "Оранжевый"), ("ColorViolet", "Violet", "Фиолетовый"), ("ColorGrass", "Grass", "Трава"),
          ("ColorWhite", "White", "Белый")]
LANG = [("LangAuto", "Same as watch / Как на часах", "Как на часах / Same as watch"),
        ("LangRu", "Русский", "Русский"), ("LangEn", "English", "English")]
STYLE = [("StyleCut", "Layers: day", "Слои: день"), ("StyleNight", "Layers: night (saves battery)", "Слои: ночь (экономит батарею)")]
HERO = [("HeroDonkey", "Donkey", "Ослик"), ("HeroTurtle", "Turtle", "Черепаха"), ("HeroSloth", "Sloth", "Ленивец"),
        ("HeroHedgehog", "Hedgehog", "Ёж"), ("HeroSnail", "Snail", "Улитка"), ("HeroElephant", "Elephant", "Слон"),
        ("HeroNone", "Nobody", "Никого")]
BLOCK1 = [("B1HrWeather", "Heart rate and weather", "Пульс и погода"),
          ("B1WorkoutWeather", "Workout and weather", "Тренировка и погода"),
          ("B1WorkoutHr", "Workout and heart rate", "Тренировка и пульс")]
BLOCK2 = [("B2KmLoad", "Week km; fitness, fatigue, form", "Км недели; фитнес, усталость, форма"),
          ("B2KmThresholds", "Week km; heart rate thresholds", "Км недели; пороги пульса"),
          ("B2LoadThresholds", "Fitness, fatigue, form; thresholds", "Фитнес, усталость, форма; пороги")]
BLOCK3 = [("B3ReadyBody", "Readiness and Body Battery", "Готовность и Body Battery"),
          ("B3BodyStress", "Body Battery and stress", "Body Battery и стресс"),
          ("B3ReadyStress", "Readiness and stress", "Готовность и стресс")]
BG = [("BgBlack", "Black (saves battery)", "Чёрный (экономит батарею)"), ("BgInk", "Ink (mchi.site)", "Чернильный (mchi.site)")]
FONT = [("FontMchi", "Sport (Saira)", "Спортивный (Saira)"), ("FontSystem", "Garmin system", "Системный Garmin")]
FIELDS = [("FOff", "Off", "Выключено"), ("FHr", "Heart rate", "Пульс"), ("FSteps", "Steps", "Шаги"),
          ("FCalories", "Calories", "Калории"), ("FBodyBattery", "Body Battery", "Body Battery"), ("FStress", "Stress", "Стресс"),
          ("FBattery", "Watch battery", "Батарея часов"), ("FDistance", "Distance today", "Дистанция за день"),
          ("FFloors", "Floors", "Этажи"), ("FActiveMin", "Active minutes (week)", "Активные минуты (неделя)"),
          ("FRecovery", "Recovery time", "Время восстановления"), ("FTemperature", "Temperature", "Температура"),
          ("FNotifications", "Notifications", "Уведомления"), ("FMchi", "MCHI readiness", "Готовность МЧИ"),
          ("FSeconds", "Seconds", "Секунды"), ("FWeekKm", "MCHI week km", "Км за неделю (МЧИ)"),
          ("FRaceDays", "Days to race (MCHI)", "Дней до старта (МЧИ)"), ("FLastScore", "Last workout score (MCHI)", "Оценка прошлой тренировки (МЧИ)")]

ALL = S + LANG + STYLE + HERO + BLOCK1 + BLOCK2 + BLOCK3 + COLORS + BG + FONT + FIELDS


def lst(prop, title, items):
    e = "\n".join(f'            <listEntry value="{i}">@Strings.{n[0]}</listEntry>' for i, n in enumerate(items))
    return (f'    <setting propertyKey="@Properties.{prop}" title="@Strings.{title}">\n'
            f'        <settingConfig type="list">\n{e}\n        </settingConfig>\n    </setting>')


def boolean(prop, title):
    return (f'    <setting propertyKey="@Properties.{prop}" title="@Strings.{title}">\n'
            f'        <settingConfig type="boolean"/>\n    </setting>')


def text(prop, title, prompt):
    return (f'    <setting propertyKey="@Properties.{prop}" title="@Strings.{title}" prompt="@Strings.{prompt}">\n'
            f'        <settingConfig type="alphaNumeric"/>\n    </setting>')


def main():
    for idx, path in ((1, "resources/strings/strings.xml"), (2, "resources-rus/strings/strings.xml")):
        lines = "\n".join(f'    <string id="{s[0]}">{escape(s[idx])}</string>' for s in ALL)
        open(path, "w", encoding="utf-8", newline="\n").write(f"<strings>\n{lines}\n</strings>\n")

    parts = [
        lst("Language", "SLanguage", LANG),
        lst("Style", "SStyle", STYLE), lst("Hero", "SHero", HERO),
        lst("Block1", "SBlock1", BLOCK1), lst("Block2", "SBlock2", BLOCK2), lst("Block3", "SBlock3", BLOCK3),
        lst("Field1", "SField1", FIELDS), lst("Field2", "SField2", FIELDS),
        lst("AccentColor", "SAccent", COLORS), lst("RoadColor", "SRoad", COLORS), boolean("Gradients", "SGradients"),
        lst("BgStyle", "SBg", BG), lst("TimeFontStyle", "SFont", FONT),
        boolean("ShowSlogan", "SSlogan"), boolean("DemoData", "SDemo"),
        text("MchiCode", "SCode", "SCodePrompt"),
    ]
    open("resources/settings/settings.xml", "w", encoding="utf-8", newline="\n").write(
        "<settings>\n" + "\n".join(parts) + "\n</settings>\n")
    print(len(ALL), "strings")


if __name__ == "__main__":
    main()
