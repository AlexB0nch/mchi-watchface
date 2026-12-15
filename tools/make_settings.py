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
    ("Today", "TODAY", "СЕГОДНЯ"), ("Done", "DONE", "ГОТОВО"), ("RestDay", "Rest day", "Отдых"),
    ("Week", "WEEK", "НЕДЕЛЯ"),
    ("UnitKm", "km", "км"), ("UnitMi", "mi", "ми"), ("UnitKcal", "kcal", "ккал"),
    ("RaceWords", "day to race,days to race,days to race", "день до старта,дня до старта,дней до старта"),
    ("DayNames", "SUN,MON,TUE,WED,THU,FRI,SAT", "ВС,ПН,ВТ,СР,ЧТ,ПТ,СБ"),
    ("MonthNames", "JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC",
     "ЯНВ,ФЕВ,МАР,АПР,МАЙ,ИЮН,ИЮЛ,АВГ,СЕН,ОКТ,НОЯ,ДЕК"),
    # подписи полей через запятую, в том же порядке, что FIELDS ниже (первая — «Выключено»)
    ("Captions", "-,HR,STEPS,KCAL,BB,STRESS,BATT,KM,FLOORS,ACTIVE,RECOVERY,TEMP,NOTIF,READY,SEC,WEEK KM,RACE,SCORE",
     "-,ПУЛЬС,ШАГИ,ККАЛ,BB,СТРЕСС,БАТ,КМ,ЭТАЖИ,АКТИВН,ВОССТ,ТЕМП,УВЕД,ГОТОВ,СЕК,НЕД КМ,СТАРТ,ОЦЕНКА"),
    # заголовки настроек
    ("SAccent", "Panel color", "Цвет панели"), ("SRoad", "Road color", "Цвет пройденной дороги"),
    ("SBg", "Background", "Фон"), ("SFont", "Time font", "Шрифт времени"),
    ("SField1", "Under time, left", "Под временем, слева"), ("SField2", "Under time, right", "Под временем, справа"),
    ("SRow1", "Panel, row 1", "Панель, строка 1"), ("SRow2", "Panel, row 2", "Панель, строка 2"),
    ("SSlogan", "Slogan around the edge", "Слоган по краю"), ("SElephant", "Elephant on the road", "Слоник на дороге"),
    ("SDemo", "Demo MCHI data", "Демо-данные МЧИ"),
    ("SFeedUrl", "mchi.site feed URL", "Адрес фида mchi.site"),
    ("SFeedUrlPrompt", "https://mchi.site/api/watch/today", "https://mchi.site/api/watch/today"),
    ("SToken", "mchi.site watch token", "Токен часов mchi.site"),
    ("STokenPrompt", "From mchi.site settings", "Из настроек на mchi.site"),
]

COLORS = [("ColorLime", "Lime", "Лайм"), ("ColorCyan", "Cyan", "Бирюза"), ("ColorMagenta", "Magenta", "Маджента"),
          ("ColorOrange", "Orange", "Оранжевый"), ("ColorViolet", "Violet", "Фиолетовый"), ("ColorGrass", "Grass", "Трава"),
          ("ColorWhite", "White", "Белый")]
BG = [("BgBlack", "Black (saves battery)", "Чёрный (экономит батарею)"), ("BgInk", "Ink (mchi.site)", "Чернильный (mchi.site)")]
FONT = [("FontMchi", "MCHI (Unbounded)", "МЧИ (Unbounded)"), ("FontSystem", "Garmin system", "Системный Garmin")]
FIELDS = [("FOff", "Off", "Выключено"), ("FHr", "Heart rate", "Пульс"), ("FSteps", "Steps", "Шаги"),
          ("FCalories", "Calories", "Калории"), ("FBodyBattery", "Body Battery", "Body Battery"), ("FStress", "Stress", "Стресс"),
          ("FBattery", "Watch battery", "Батарея часов"), ("FDistance", "Distance today", "Дистанция за день"),
          ("FFloors", "Floors", "Этажи"), ("FActiveMin", "Active minutes (week)", "Активные минуты (неделя)"),
          ("FRecovery", "Recovery time", "Время восстановления"), ("FTemperature", "Temperature", "Температура"),
          ("FNotifications", "Notifications", "Уведомления"), ("FMchi", "MCHI readiness", "Готовность МЧИ"),
          ("FSeconds", "Seconds", "Секунды"), ("FWeekKm", "MCHI week km", "Км за неделю (МЧИ)"),
          ("FRaceDays", "Days to race (MCHI)", "Дней до старта (МЧИ)"), ("FLastScore", "Last workout score (MCHI)", "Оценка прошлой тренировки (МЧИ)")]

ALL = S + COLORS + BG + FONT + FIELDS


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
        lst("AccentColor", "SAccent", COLORS), lst("RoadColor", "SRoad", COLORS),
        lst("BgStyle", "SBg", BG), lst("TimeFontStyle", "SFont", FONT),
        lst("Field1", "SField1", FIELDS), lst("Field2", "SField2", FIELDS),
        lst("Row1", "SRow1", FIELDS), lst("Row2", "SRow2", FIELDS),
        boolean("ShowSlogan", "SSlogan"), boolean("ShowElephant", "SElephant"), boolean("DemoData", "SDemo"),
        text("MchiFeedUrl", "SFeedUrl", "SFeedUrlPrompt"), text("MchiToken", "SToken", "STokenPrompt"),
    ]
    open("resources/settings/settings.xml", "w", encoding="utf-8", newline="\n").write(
        "<settings>\n" + "\n".join(parts) + "\n</settings>\n")
    print(len(ALL), "strings")


if __name__ == "__main__":
    main()
