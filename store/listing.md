# Страница в Connect IQ Store

Загрузка: <https://apps.garmin.com/en-US/developer/upload>, файл `bin/MchiPulse.iq`, галочка **Beta App**.

## Название

- Русский: МЧИ Pulse
- English: MCHI Pulse

## Описание (русский)

Слишком медленный, чтобы победить, слишком упрямый, чтобы бросить.

Циферблат для бегунов с планом от AI-тренера МЧИ (mchi.site). Экран разрезан дорогой:
это ваша неделя, и по ней к флажку поднимается фиолетовый слоник.

- километры недели и номер недели плана;
- тренировка дня и отметка о выполнении;
- оценка прошлой тренировки и дни до старта;
- связь с Intervals.icu и Garmin, готовность плана на следующую неделю;
- пульс, Body Battery и ещё больше десятка метрик на выбор;
- 7 цветов панели и дороги, градиенты, русский и английский язык.

Без подключения к МЧИ циферблат показывает шаги, километры, калории и восстановление.

## Description (English)

Too slow to win, too stubborn to quit.

A watch face for runners following a plan from the MCHI AI coach (mchi.site). A winding road
splits the screen: it is your training week, and a purple elephant climbs it towards the flag.

- weekly distance and plan week number;
- today's workout and whether it is done;
- last workout score and days to race;
- Intervals.icu and Garmin connection status, next week's plan status;
- heart rate, Body Battery and more than ten other metrics to choose from;
- 7 colours for the panel and the road, gradients, English and Russian.

Without an MCHI connection it shows steps, distance, calories and recovery time.

## Что нового в 1.1.0 (What's New)

Крупное время и числа на панели, день недели и дата в две строки, дата в Always On,
выбор языка, градиенты, mchi.site дугой по краю.

Bigger time and panel numbers, weekday and date on two lines, date in Always On,
language choice, gradients, mchi.site along the edge.

## Картинки

- `store/screenshot.png` — обычный режим, снимок из симулятора Epix (Gen 2), демо-данные.
- `store/screenshot-always-on.png` — Always On.
- `store/cover.png` — квадратная обложка со слоником.

## Обновление

Соберите новый `.iq` (**Monkey C: Export Project**) и загрузите его на страницу того же приложения.
Подписывайте тем же ключом разработчика, иначе магазин не примет обновление.

Для публичной версии Garmin требует отдельный `id` приложения в `manifest.xml`
и загрузку без галочки **Beta App**.
