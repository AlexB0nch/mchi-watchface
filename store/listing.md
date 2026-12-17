# Страница в Connect IQ Store

Загрузка: <https://apps.garmin.com/en-US/developer/upload>

- **Открытая версия для магазина:** собирается из `monkey.jungle` (`manifest.xml`, отдельный UUID),
  загружается **без** галочки **Beta App**.
- **Бета-версия для проверки на своих часах:** собирается из `beta.jungle` (`manifest-beta.xml`),
  загружается на страницу беты **с** галочкой **Beta App**.

## Название

- Русский: МЧИ Pulse
- English: MCHI Pulse

## Описание (русский)

Слишком медленный, чтобы победить, слишком упрямый, чтобы бросить.

Циферблат для бегунов с планом от AI-тренера МЧИ (mchi.site). Экран разрезан неоновой дорогой:
это ваша неделя, и по ней к финишу бежит герой.

- шесть героев: ослик, черепаха, ленивец, ёж, улитка, слон;
- два стиля: «День» с ярким слоем и тёмная «Ночь», которая бережёт батарею;
- пульс с графиком за четыре часа, погода, тренировка дня;
- километры недели, фитнес, усталость и форма, аэробный и лактатный пороги;
- готовность, Body Battery, стресс;
- в каждом блоке вы сами выбираете, что показывать; русский и английский язык.

Без подключения к МЧИ циферблат показывает пульс, погоду, дистанцию, шаги, калории, Body Battery и стресс.

Как подключить к mchi.site:
1. На сайте mchi.site откройте подключение часов и получите короткий 8-значный код (действует 24 часа).
2. В приложении Garmin Connect или Connect IQ откройте настройки циферблата «МЧИ Pulse» и вставьте код в поле «Код с mchi.site».
3. По краю экрана появится статус «подключаюсь», а после синхронизации — тренировка дня, километры недели и подпись mchi.site.

Что собираем:
На mchi.site часы отправляют только одноразовый код привязки и токен подключения, чтобы загрузить ваш план тренировок. Пульс и остальные показатели с часов никуда не уходят.

Поддерживаемые часы (круглые AMOLED, Connect IQ 3.4+):
- Epix (Gen 2), Epix Pro (42 / 47 / 51 мм)
- fēnix E, fēnix 8 (43 / 47 / 51 мм), fēnix 8 Pro, fēnix 9 (43 / 47 / 51 мм), fēnix 9 Pro (43 / 47 / 51 мм)
- Forerunner 70, 165, 165 Music, 170, 170 Music, 265, 265S, 570 (42 / 47 мм), 965, 970
- Venu 2, 2 Plus, 2S, Venu 3, 3S, Venu 4 (41 / 45 мм), vívoactive 5, vívoactive 6
- MARQ (Gen 2), MARQ (Gen 2) Aviator, MARQ (Gen 3)
- Approach S50, S70 (42 / 47 мм), S72 (43 / 47 мм)
- Descent G2, Descent Mk3 / Mk3i (43 / 51 мм)
- Instinct 3 AMOLED (45 / 50 мм)
- D2 Air X10, D2 Mach 1, D2 Mach 2, D2 Mach 2 Pro

## Description (English)

Too slow to win, too stubborn to quit.

A watch face for runners following a plan from the MCHI AI coach (mchi.site). A neon road
splits the screen: it is your training week, and a hero runs along it towards the finish.

- six heroes: donkey, turtle, sloth, hedgehog, snail, elephant;
- two styles: bright Day and dark Night, which saves battery;
- heart rate with a four-hour graph, weather, today's workout;
- weekly distance, fitness, fatigue and form, aerobic and lactate thresholds;
- readiness, Body Battery, stress;
- you choose what each block shows; English and Russian.

Without an MCHI connection it shows heart rate, weather, distance, steps, calories, Body Battery and stress.

How to connect to mchi.site:
1. Open watch pairing on mchi.site and get your 8-character code (valid for 24 hours).
2. In Garmin Connect or Connect IQ, open MCHI Pulse settings and enter it into "Code from mchi.site".
3. The watch edge shows "connecting" and switches to your workout plan and "mchi.site" once synced.

Data & Privacy:
The watch only sends your pairing code and connection token to mchi.site to fetch your training plan. Heart rate and all other watch metrics stay on the watch and are never uploaded.

Supported watches (round AMOLED, Connect IQ 3.4+):
- Epix (Gen 2), Epix Pro (42 / 47 / 51 mm)
- fēnix E, fēnix 8 (43 / 47 / 51 mm), fēnix 8 Pro, fēnix 9 (43 / 47 / 51 mm), fēnix 9 Pro (43 / 47 / 51 mm)
- Forerunner 70, 165, 165 Music, 170, 170 Music, 265, 265S, 570 (42 / 47 mm), 965, 970
- Venu 2, 2 Plus, 2S, Venu 3, 3S, Venu 4 (41 / 45 mm), vívoactive 5, vívoactive 6
- MARQ (Gen 2), MARQ (Gen 2) Aviator, MARQ (Gen 3)
- Approach S50, S70 (42 / 47 mm), S72 (43 / 47 mm)
- Descent G2, Descent Mk3 / Mk3i (43 / 51 mm)
- Instinct 3 AMOLED (45 / 50 mm)
- D2 Air X10, D2 Mach 1, D2 Mach 2, D2 Mach 2 Pro

## Что нового в 1.3.1 (What's New)

Тренировка дня теперь сразу видна в верхнем блоке. Если плана на сегодня нет, там пульс с графиком и погода.

Today's workout now shows in the top block by default. With no workout for today, it shows heart rate with a graph and weather.

## Что нового в 1.3.0 (What's New)

Поддержка 50 круглых AMOLED-моделей Garmin (Forerunner, fēnix E/8/9, Epix, Venu, vívoactive, MARQ, Approach, Descent, Instinct 3 AMOLED, D2 с экранами 360–466 пикселей), быстрое подключение к mchi.site коротким 8-значным кодом и показ статуса связи по краю экрана.

Support for 50 round AMOLED Garmin watches (Forerunner, fēnix E/8/9, Epix, Venu, vívoactive, MARQ, Approach, Descent, Instinct 3 AMOLED, D2 across 360–466 px screens), quick pairing with mchi.site using a short 8-character code, and live connection status along the watch edge.

## Что нового в 1.2.0 (What's New)

Новая правая часть слоями, два стиля («День» и «Ночь»), неоновая дорога, шесть героев на выбор,
график пульса и погода, фитнес, усталость и форма, пороги, готовность и стресс, заряд полосой вдоль дороги.

New layered right side, two styles (Day and Night), neon road, six heroes to choose from,
heart rate graph and weather, fitness, fatigue and form, thresholds, readiness and stress,
battery shown as a lane along the road.

## Что нового в 1.1.0 (What's New)

Крупное время и числа на панели, день недели и дата в две строки, дата в Always On,
выбор языка, градиенты, mchi.site дугой по краю.

Bigger time and panel numbers, weekday and date on two lines, date in Always On,
language choice, gradients, mchi.site along the edge.

## Картинки (каждая меньше 150 КБ)

- `store/screenshot.png` — стиль «День», данные плана МЧИ.
- `store/screenshot-night.png` — стиль «Ночь» с тренировкой дня и порогами.
- `store/screenshot-english.png` — английский интерфейс и режим без подключения / демо.
- `store/screenshot-always-on.png` — режим Always On.
- `store/cover.png` — квадратная обложка с осликом.

## Сборка пакета `.iq`

Подписывайте тем же личным ключом разработчика, которым приложение было опубликовано впервые:

```powershell
# Открытая версия (загружать без галочки Beta App):
monkeyc -e -f monkey.jungle -o bin/MchiPulse-1.3.1.iq -y <путь к developer_key.der>

# Бета-версия (загружать на страницу беты с галочкой Beta App):
monkeyc -e -f beta.jungle -o bin/MchiPulse-1.3.1-beta.iq -y <путь к developer_key.der>
```
