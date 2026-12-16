# МЧИ Pulse — циферблат Garmin Epix для mchi.site

> Слишком медленный, чтобы победить, слишком упрямый, чтобы бросить.

![МЧИ Pulse в симуляторе Epix (Gen 2): обычный режим и Always On](docs/preview.png)

Циферблат «Тропа» для Garmin **Epix (Gen 2)** и **Epix Pro** в стиле [mchi.site](https://mchi.site) —
AI-бегового тренера МЧИ. Экран разрезан извилистой неоновой дорогой: это ваша неделя, и по ней
к финишной ленте бежит герой. По умолчанию это ослик, потому что он слишком упрямый.

## Что на экране

- **Дорога недели.** Светящаяся часть — пройденные километры из плана МЧИ, тусклая — оставшиеся.
  Без данных МЧИ дорога показывает шаги за день.
- **Слева:** день недели и дата, крупное время, две строки на выбор под ним, слоган по краю.
- **Справа три слоя**, в каждом видны два показателя из трёх:
  - верхний — пульс с графиком за четыре часа, погода, тренировка дня (выполненная — с галочкой);
  - средний — километры недели; фитнес, усталость и форма из Intervals; аэробный и лактатный пороги;
  - нижний — готовность, Body Battery, стресс.
- **Заряд** — полоса вдоль дороги и крупное число.
- **Always On:** день недели, дата, тусклое время и герой, сдвигаются каждую минуту, чтобы AMOLED не выгорал.

![Где на циферблате данные с mchi.site](docs/where-mchi-data.png)

Пока МЧИ не подключён, вместо его данных — дистанция, шаги и калории за день.

| Значок | Что это | Значок | Что это |
|---|---|---|---|
| календарь с дорожкой | км недели | бегун | готовность (Garmin) |
| столбики | фитнес | молния | Body Battery |
| капля | усталость | волны | стресс |
| весы | форма | флажок | дней до старта |
| O₂ | аэробный порог | La | лактатный порог (LTHR) |

## Настройки

| Настройка | Варианты |
|---|---|
| Язык | как на часах, русский, English |
| Стиль | «Слои: день» с зелёным слоем или «Слои: ночь» — тёмный, экономит батарею |
| Герой на дороге | ослик, черепаха, ленивец, ёж, улитка, слон или никого |
| Верхний, средний, нижний блок | какие два показателя из трёх показывать |
| Две строки под временем | дни до старта, стресс, пульс, шаги, калории, Body Battery, батарея, дистанция, этажи, активные минуты, восстановление, температура, уведомления, секунды, готовность, км недели, оценка тренировки |
| Основной цвет, цвет пройденной дороги | лайм, бирюза, маджента, оранжевый, фиолетовый, трава, белый |
| Градиенты | переливы на зелёном слое и чёрной половине; можно выключить |
| Фон, шрифт времени, слоган | чёрный или чернильный, спортивный Saira или системный, показать или скрыть |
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

> Редактор пока показывает раскладку версии 1.1. Числа новой раскладки — в `source/MchiTheme.mc`.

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
| Слои справа и цвета градиентов | `CUTS`, `LAYER_*`, `NIGHT_*`, `ACCENTS_TO`, `LEFT_STOPS` в `source/MchiTheme.mc` |
| Слоган, подписи, пункты настроек | `tools/make_settings.py` → `python tools/make_settings.py` |
| Героя | PNG с прозрачным фоном в `tools/heroes` → `python tools/make_images.py` |
| Значки | `docs/icons.svg` → лента PNG в `tools/icons-source.png` → `python tools/make_icons.py` |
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
