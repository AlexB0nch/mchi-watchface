"""
Генерирует строки (англ./рус.) и меню настроек циферблата:
  resources/strings/strings.xml, resources-rus/strings/strings.xml,
  resources/settings/settings.xml
Правьте списки ниже и запускайте:  python tools/make_settings.py
Порядок пунктов в списках = номера в коде (enum в source/MchiFaceView.mc).
"""
from xml.sax.saxutils import escape

S = [
    # id, english, русский
    ("AppName", "MCHI Pulse", "МЧИ Pulse"),
    ("SloganTop", "TOO SLOW TO WIN", "СЛИШКОМ МЕДЛЕННЫЙ, ЧТОБЫ ПОБЕДИТЬ"),
    ("SloganBottom", "TOO STUBBORN TO QUIT", "СЛИШКОМ УПРЯМЫЙ, ЧТОБЫ БРОСИТЬ"),
    ("ChipPlan", "PLAN", "ПЛАН"),
    ("RestDay", "REST DAY", "ОТДЫХ"),
    ("DayNames", "SUN,MON,TUE,WED,THU,FRI,SAT", "ВС,ПН,ВТ,СР,ЧТ,ПТ,СБ"),
    ("MonthNames", "JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC",
     "ЯНВ,ФЕВ,МАР,АПР,МАЙ,ИЮН,ИЮЛ,АВГ,СЕН,ОКТ,НОЯ,ДЕК"),
    # подписи полей на циферблате (коротко: место у времени узкое)
    ("CapHr", "HR", "ЧСС"), ("CapSteps", "STEPS", "ШАГИ"), ("CapCalories", "KCAL", "ККАЛ"),
    ("CapBodyBattery", "BB", "BB"), ("CapStress", "STRESS", "СТРЕС"), ("CapBattery", "BATT", "БАТ"),
    ("CapDistance", "KM", "КМ"), ("CapFloors", "FLOORS", "ЭТАЖ"), ("CapActiveMin", "ACT", "АКТ"),
    ("CapRecovery", "RECOV", "ВОССТ"), ("CapTemperature", "TEMP", "ТЕМП"), ("CapNotifications", "NOTIF", "УВЕД"),
    ("CapMchi", "READY", "ГОТОВ"), ("CapSeconds", "SEC", "СЕК"), ("CapWeekKm", "WK KM", "НЕД КМ"),
    ("CapRaceDays", "RACE", "СТАРТ"), ("CapLastScore", "SCORE", "ОЦЕНКА"),
    # заголовки настроек
    ("SAccent", "Accent color", "Акцентный цвет"), ("SSecond", "Second color (right ring)", "Второй цвет (правое кольцо)"),
    ("SBg", "Background", "Фон"), ("SFont", "Time font", "Шрифт времени"), ("STop", "Above the date", "Над датой"),
    ("SLeftRing", "Left ring", "Левое кольцо"), ("SRightRing", "Right ring", "Правое кольцо"),
    ("SField1", "Left of hours", "Слева от часов"), ("SField2", "Left of minutes", "Слева от минут"),
    ("SField3", "Right of hours", "Справа от часов"), ("SField4", "Right of minutes", "Справа от минут"),
    ("SSlogan", "Slogan around the edge", "Слоган по кругу"), ("SElephant", "Elephant week track", "Слоник на дорожке недели"),
    ("SToday", "Today's workout", "Тренировка дня"), ("STicks", "Minute ticks (without slogan)", "Риски (без слогана)"),
    ("SDemo", "Demo MCHI data", "Демо-данные МЧИ"),
    ("SFeedUrl", "mchi.site feed URL", "Адрес фида mchi.site"), ("SFeedUrlPrompt", "https://mchi.site/api/watch/today", "https://mchi.site/api/watch/today"),
    ("SToken", "mchi.site watch token", "Токен часов mchi.site"), ("STokenPrompt", "From mchi.site settings", "Из настроек на mchi.site"),
]

COLORS = [("ColorLime", "Lime", "Лайм"), ("ColorCyan", "Cyan", "Бирюза"), ("ColorMagenta", "Magenta", "Маджента"),
          ("ColorOrange", "Orange", "Оранжевый"), ("ColorViolet", "Violet", "Фиолетовый"), ("ColorGrass", "Grass", "Трава"),
          ("ColorWhite", "White", "Белый")]
BG = [("BgBlack", "Black (saves battery)", "Чёрный (экономит батарею)"), ("BgInk", "Ink (mchi.site)", "Чернильный (mchi.site)")]
FONT = [("FontMchi", "MCHI (Unbounded)", "МЧИ (Unbounded)"), ("FontSystem", "Garmin system", "Системный Garmin")]
TOP = [("TopChips", "MCHI indicators", "Индикаторы МЧИ"), ("TopLogo", "MCHI logo", "Логотип МЧИ"), ("TopNone", "Nothing", "Ничего")]
FIELDS = [("FOff", "Off", "Выключено"), ("FHr", "Heart rate", "Пульс"), ("FSteps", "Steps", "Шаги"),
          ("FCalories", "Calories", "Калории"), ("FBodyBattery", "Body Battery", "Body Battery"), ("FStress", "Stress", "Стресс"),
          ("FBattery", "Watch battery", "Батарея часов"), ("FDistance", "Distance today", "Дистанция за день"),
          ("FFloors", "Floors", "Этажи"), ("FActiveMin", "Active minutes (week)", "Активные минуты (неделя)"),
          ("FRecovery", "Recovery time", "Время восстановления"), ("FTemperature", "Temperature", "Температура"),
          ("FNotifications", "Notifications", "Уведомления"), ("FMchi", "MCHI readiness", "Готовность МЧИ"),
          ("FSeconds", "Seconds", "Секунды"), ("FWeekKm", "MCHI week km", "Км за неделю (МЧИ)"),
          ("FRaceDays", "Days to race (MCHI)", "Дней до старта (МЧИ)"), ("FLastScore", "Last workout score (MCHI)", "Оценка прошлой тренировки (МЧИ)")]
RINGS = [("ROff", "Off", "Выключено"), ("RSteps", "Steps goal", "Цель по шагам"), ("RBodyBattery", "Body Battery", "Body Battery"),
         ("RBattery", "Watch battery", "Батарея часов"), ("RActiveMin", "Active minutes goal", "Цель активных минут"),
         ("RFloors", "Floors goal", "Цель по этажам"), ("RStress", "Stress", "Стресс"),
         ("RMchi", "MCHI readiness", "Готовность МЧИ"), ("RWeekKm", "MCHI week plan", "План недели МЧИ (км)")]

ALL = S + COLORS + BG + FONT + TOP + FIELDS + RINGS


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
        lst("AccentColor", "SAccent", COLORS), lst("SecondColor", "SSecond", COLORS),
        lst("BgStyle", "SBg", BG), lst("TimeFontStyle", "SFont", FONT), lst("TopStyle", "STop", TOP),
        lst("LeftRing", "SLeftRing", RINGS), lst("RightRing", "SRightRing", RINGS),
        lst("Field1", "SField1", FIELDS), lst("Field2", "SField2", FIELDS),
        lst("Field3", "SField3", FIELDS), lst("Field4", "SField4", FIELDS),
        boolean("ShowSlogan", "SSlogan"), boolean("ShowElephant", "SElephant"),
        boolean("ShowToday", "SToday"), boolean("ShowTicks", "STicks"), boolean("DemoData", "SDemo"),
        text("MchiFeedUrl", "SFeedUrl", "SFeedUrlPrompt"), text("MchiToken", "SToken", "STokenPrompt"),
    ]
    open("resources/settings/settings.xml", "w", encoding="utf-8", newline="\n").write(
        "<settings>\n" + "\n".join(parts) + "\n</settings>\n")
    print(len(ALL), "strings")


if __name__ == "__main__":
    main()
