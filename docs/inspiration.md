# Где смотреть классные циферблаты и учиться

Ссылки проверены 14.12.2026.

## Вдохновение
- [Dribbble — watch face](https://dribbble.com/tags/watch-face) — концепты круглых циферблатов.
- [Pinterest — garmin watch face](https://www.pinterest.com/search/pins/?q=garmin%20watch%20face) — мудборд по раскладкам.
- [Facer](https://www.facer.io/) — огромная галерея (Wear OS / Apple Watch): композиция, цвет, комплики.
- [Connect IQ Store — циферблаты](https://apps.garmin.com/apps/watchfaces) — что реально работает на Garmin.
- [the5krunner — топ-10 месяца](https://the5krunner.com/connect-iq/watch-faces/) — тренды среди платных и бесплатных.
- [Tom's Guide — любимые циферблаты Garmin](https://www.tomsguide.com/wellness/smartwatches/i-review-garmin-for-a-living-and-these-are-my-5-favorite-watch-faces)
- [Wareable — лучшие циферблаты Garmin](https://www.wareable.com/features/best-garmin-watch-faces-to-download-7227)

## Open-source циферблаты (код на Monkey C)
- [awesome-garmin](https://github.com/bombsimon/awesome-garmin) — каталог, ~230 циферблатов с исходниками.
- [Segment34 MkII](https://github.com/ludw/Segment34mkII) (MIT) — сегментный шрифт, много полей, поправки цвета для AMOLED.
- [Crystal Face](https://github.com/warmsound/crystal-face) (GPL-3) — образцовая система настроек и тем.
- [Infocal](https://github.com/RyanDam/Infocal) (MIT) — данные по кругу, радиальная раскладка.
- [SnapshotWatch](https://github.com/darrencroton/SnapshotWatch) — графики (пульс за 4 часа).
- [Seaside](https://github.com/bombsimon/garmin-seaside) — путь от шота с Dribbble к коду.
- [garmin/connectiq-apps](https://github.com/garmin/connectiq-apps) — официальные примеры Garmin.

## Документация
- [UX Guidelines: Watch Faces](https://developer.garmin.com/connect-iq/articles/user-experience-guidelines/Watch_Faces.html) — правила Always On: ≤10% горящих пикселей, сдвиг раз в минуту.
- [Low/High Power modes](https://forums.garmin.com/developer/connect-iq/b/news-announcements/posts/changes-to-watch-face-low--and-high-power-modes)
- [Циферблат для AMOLED (FAQ)](https://developer.garmin.com/connect-iq/connect-iq-faq/how-do-i-make-a-watch-face-for-amoled-products/)
- [Complications](https://developer.garmin.com/connect-iq/articles/core-topics/Complications.html) и [API Toybox.Complications](https://developer.garmin.com/connect-iq/api-docs/Toybox/Complications.html) — нажатие на элемент открывает приложение.
- [Resources → Fonts](https://developer.garmin.com/connect-iq/articles/core-topics/Resources.html) и [BMFont](https://www.angelcode.com/products/bmfont/) — свои шрифты (у нас вместо BMFont `tools/make_font.py`).
