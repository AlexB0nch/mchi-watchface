# Страница в Connect IQ Store

Загрузка: <https://apps.garmin.com/en-US/developer/upload>, файл `bin/MchiPulse.iq`, галочка **Beta App**.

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

## Картинки

- `store/screenshot.png` — обычный режим, снимок из симулятора Epix (Gen 2), демо-данные.
- `store/screenshot-night.png` — стиль «Ночь» с тренировкой и порогами.
- `store/screenshot-always-on.png` — Always On.
- `store/cover.png` — квадратная обложка с осликом.

## Обновление

Соберите новый `.iq` (**Monkey C: Export Project**) и загрузите его на страницу того же приложения.
Подписывайте тем же ключом разработчика, иначе магазин не примет обновление.

Для публичной версии Garmin требует отдельный `id` приложения в `manifest.xml`
и загрузку без галочки **Beta App**.
