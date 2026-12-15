# МЧИ Pulse — циферблат Garmin Epix для mchi.site

> Слишком медленный, чтобы победить, слишком упрямый, чтобы бросить.

![МЧИ Pulse в симуляторе Epix (Gen 2): обычный режим и Always On](docs/preview.png)

Циферблат «Тропа» для Garmin **Epix (Gen 2)** и **Epix Pro** в стиле [mchi.site](https://mchi.site) —
AI-бегового тренера МЧИ. Экран разрезан извилистой дорогой: это ваша неделя, и по ней
вверх, к флажку, лезет фиолетовый слоник.

## Что на экране

- **Дорога недели.** Оранжевая часть — пройденные километры из плана МЧИ, тёмная — оставшиеся.
  Без данных МЧИ дорога показывает шаги за день.
- **Слева:** день недели и дата, крупное время, которое чуть заходит под дорогу, пульс и Body Battery
  (оба поля можно заменить).
- **Справа, панель МЧИ:**
  - метки **I** (Intervals.icu), **G** (Garmin) и **ПЛАН** (план на следующую неделю).
    Контур — всё в порядке, бледная — нет данных, оранжевая — требует внимания, красная — ошибка;
  - тренировка дня, а когда она выполнена — с галочкой;
  - номер недели плана и километры;
  - две строки на выбор: по умолчанию оценка прошлой тренировки и дни до старта;
  - заряд часов.
- **Слоган по левому краю** целиком.
- **Always On:** день недели, дата, тусклое время и слоник, сдвигаются каждую минуту, чтобы AMOLED не выгорал.

Пока МЧИ не подключён, на панели крупным столбиком шаги, километры и калории за день,
время восстановления и активные минуты.

## Настройки

| Настройка | Варианты |
|---|---|
| Язык | как на часах, русский, English |
| Градиенты | переливы на панели, чёрной половине и дороге; можно выключить |
| Цвет панели, цвет пройденной дороги | лайм, бирюза, маджента, оранжевый, фиолетовый, трава, белый |
| Фон | чёрный (экономит батарею) или чернильный `#0C0A22` как на сайте |
| Шрифт времени | спортивный Saira или системный Garmin |
| Два поля под временем, две строки панели | пульс, шаги, калории, Body Battery, стресс, батарея, дистанция, этажи, активные минуты, восстановление, температура, уведомления, секунды, а из МЧИ — готовность, км недели, дни до старта, оценка тренировки |
| Переключатели | слоган, слоник, **демо-данные МЧИ** |
| Фид mchi.site | адрес и токен часов, см. [docs/mchi-feed.md](docs/mchi-feed.md) |

**Демо-данные МЧИ** показывают пример без сервера, чтобы посмотреть, как всё выглядит.

## Быстрый старт

### 1. Инструменты (один раз)

1. Java 17 (например, `winget install EclipseAdoptium.Temurin.17.JDK`).
2. **Connect IQ SDK Manager** с [developer.garmin.com/connect-iq/sdk](https://developer.garmin.com/connect-iq/sdk/):
   войти Garmin-аккаунтом, скачать SDK и устройства **Epix (Gen 2)** и **Epix Pro**.
3. [VS Code](https://code.visualstudio.com/) с расширением **Monkey C**:
   `Ctrl+Shift+P` → **Monkey C: Generate a Developer Key** (или свой ключ через OpenSSL).
   Ключ личный, в репозиторий не кладите.

### 2. Симулятор

Откройте папку в VS Code, `F5` → `epix2`. Или из терминала:

```powershell
monkeyc -f monkey.jungle -d epix2 -o bin/mchi-epix2.prg -y <путь к developer_key.der>
```

```powershell
connectiq
```

```powershell
monkeydo bin/mchi-epix2.prg epix2
```

В симуляторе: **Settings → Language → Russian**, **Settings → Display Mode → Always-On**,
настройки циферблата — **File → Edit Persistent Storage**.

### 3. На часы

1. Соберите `.prg` под свою модель: `epix2`, `epix2pro42mm`, `epix2pro47mm` или `epix2pro51mm`.
2. Подключите часы кабелем, скопируйте `.prg` в `GARMIN/APPS`, отключите.
3. На часах: долгое нажатие на циферблате → **МЧИ Pulse**.

> У циферблата, поставленного по кабелю, нет настроек в телефоне: значения по умолчанию меняются
> в `resources/properties/properties.xml`, потом нужна пересборка.

### 4. Через Connect IQ, с настройками в телефоне

1. Соберите пакет: **Monkey C: Export Project** → файл `.iq`.
2. Загрузите его на [apps.garmin.com/developer/upload](https://apps.garmin.com/en-US/developer/upload)
   с галочкой **Beta App**: такая страница видна только вашему аккаунту.
3. Установите циферблат на часы со страницы приложения. Настройки появятся в телефоне.

Текст и картинки для страницы: [store/listing.md](store/listing.md).

## Как менять дизайн самому

### Мышкой, без кода

Откройте [`editor/editor.html`](editor/editor.html) двойным щелчком: элементы двигаются мышкой, размер меняется
колёсиком, рядом виден циферблат в размер часов. Кнопка «Скопировать правки» даёт список чисел в долях экрана,
их остаётся перенести в `source/MchiTheme.mc`.

Для CorelDRAW, Inkscape и Figma есть SVG с живым текстом и названными группами: [`editor/tropa-1.1.svg`](editor/tropa-1.1.svg)
(раскладка версии 1.1) и [`editor/tropa-krupno.svg`](editor/tropa-krupno.svg) (крупная правая часть, проба).
Цифры времени в них сохранены кривыми, остальной текст живой: для него нужен шрифт Roboto Condensed Bold,
он лежит в `fonts/RobotoCondensed-Bold.ttf`.

Редактор собирается из `tools/editor.src.html` командой `python tools/make_editor.py`.

### В коде

| Хочу поменять | Где |
|---|---|
| Цвета, положение строк, размеры шрифтов | [`source/MchiTheme.mc`](source/MchiTheme.mc) — координаты в долях экрана |
| Изгиб дороги | список точек `ROAD` там же; рисует её [`source/MchiRoad.mc`](source/MchiRoad.mc) |
| Что и как рисуется | [`source/MchiFaceView.mc`](source/MchiFaceView.mc), метод `onUpdate` |
| Метрики часов | [`source/MchiData.mc`](source/MchiData.mc) |
| Данные с mchi.site | [`source/MchiFeedService.mc`](source/MchiFeedService.mc), формат — [docs/mchi-feed.md](docs/mchi-feed.md) |
| Цвета градиентов | `ACCENTS_TO` и `LEFT_STOPS` в `source/MchiTheme.mc` |
| Слоган, подписи, пункты настроек | `tools/make_settings.py` → `python tools/make_settings.py` |
| Слоника | `docs/elephant.svg` → PNG с прозрачным фоном в `tools/elephant-source.png` → `python tools/make_images.py` |
| Шрифт цифр | `python tools/make_font.py <шрифт.ttf> <высота_px> resources-416/fonts/time` (время) и `.../fonts/aod` (Always On) |

Экраны: Epix Pro 42 мм — 390×390 (`resources-390`), Epix Gen 2 и Epix Pro 47 мм — 416×416
(`resources-416`), Epix Pro 51 мм — 454×454 (`resources-454`). Скриптам нужен Python и Pillow.

Где брать идеи и чужой код: [docs/inspiration.md](docs/inspiration.md).
Макеты, из которых выбирали дизайн: [первый раунд](docs/concepts/round1.png), [второй раунд](docs/concepts/round2.png), [правая часть для 1.2](docs/concepts/round3.png), [слои, дорога и герой](docs/concepts/round4.png), [герои и батарейка](docs/concepts/round5.png).

## Лицензии

- Код — MIT, см. [LICENSE](LICENSE).
- Шрифт [Saira](https://github.com/Omnibus-Type/Saira) — SIL Open Font License 1.1, см. [fonts/OFL.txt](fonts/OFL.txt).
- Шрифт Roboto Condensed (начертание Bold, выделено из вариативного файла) — Apache License 2.0, см. [fonts/APACHE-2.0.txt](fonts/APACHE-2.0.txt).
- Слоник и название «МЧИ» принадлежат mchi.site и под MIT не распространяются.
