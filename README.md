# МЧИ Pulse — циферблат Garmin AMOLED для mchi.site

> Слишком медленный, чтобы победить, слишком упрямый, чтобы бросить.

![МЧИ Pulse в симуляторе Epix (Gen 2): обычный режим и Always On](docs/preview.png)

Циферблат «Тропа» для круглых AMOLED-часов Garmin в стиле [mchi.site](https://mchi.site) —
AI-бегового тренера МЧИ. Экран разрезан извилистой неоновой дорогой: это ваша неделя, и по ней
к финишной ленте бежит герой. По умолчанию это ослик, потому что он слишком упрямый.

## Поддерживаемые часы

Сборка поддерживает **50 круглых AMOLED-моделей Garmin** с Connect IQ не ниже 3.4 (экраны 360×360,
390×390, 416×416, 454×454 и 466×466):

- **Epix:** Epix (Gen 2), Epix Pro (42 / 47 / 51 мм)
- **fēnix (AMOLED):** fēnix E, fēnix 8 (43 / 47 / 51 мм), fēnix 8 Pro, fēnix 9 (43 / 47 / 51 мм), fēnix 9 Pro (43 / 47 / 51 мм)
- **Forerunner (AMOLED):** 70, 165, 165 Music, 170, 170 Music, 265, 265S, 570 (42 / 47 мм), 965, 970
- **Venu и vívoactive:** Venu 2, 2 Plus, 2S, Venu 3, 3S, Venu 4 (41 / 45 мм), vívoactive 5, vívoactive 6
- **Другие линейки:** MARQ (Gen 2 / Aviator / Gen 3), Approach S50 / S70 / S72, Descent G2 / Mk3 / Mk3i, Instinct 3 AMOLED (45 / 50 мм), D2 Air X10 / Mach 1 / Mach 2 / Mach 2 Pro

**Не поддерживаются:**

- часы с трансфлективным MIP-экраном (**fēnix 7**, **Forerunner 255**, **Forerunner 955**, **Enduro 3**, **Instinct 2 / 3 Solar** и др.) — там ограниченная палитра и другой режим постоянного экрана, для них нужен отдельный макет;
- прямоугольные часы (**Venu Sq 2**, **Venu X1**);
- гибридные часы с физическими стрелками (**Instinct Crossover AMOLED**);
- ранние модели со старым Connect IQ ниже 3.4 (**первый Venu**, **D2 Air**).

## Что на экране

- **Дорога недели.** Светящаяся часть — пройденные километры из плана МЧИ, тусклая — оставшиеся.
  Без данных МЧИ дорога показывает шаги за день.
- **Слева:** день недели и дата, крупное время, две строки на выбор под ним, слоган по краю.
- **Справа три слоя**, в каждом видны два показателя из трёх:
  - верхний — тренировка дня (выполненная — с галочкой), погода, пульс с графиком за четыре часа.
    По умолчанию тренировка и погода, а когда плана на сегодня нет — пульс и погода;
  - средний — километры недели; фитнес, усталость и форма из Intervals; аэробный и лактатный пороги;
  - нижний — готовность, Body Battery, стресс.
- **Заряд и статус связи** — полоса вдоль дороги, крупное число процентов и надпись `mchi.site` по краю
  (во время привязки или при ошибке там виден статус: «подключаюсь», «код не подошёл», «токен отозван», «нет связи»).
- **Always On:** день недели, дата, тусклое время и герой, сдвигаются каждую минуту, чтобы AMOLED не выгорал (горит меньше 10 % пикселей).

![Где на циферблате данные с mchi.site](docs/where-mchi-data.png)

Пока МЧИ не подключён, вместо его данных — дистанция, шаги и калории за день.
На mchi.site часы отправляют только одноразовый код привязки и токен подключения; пульс и остальные показатели с часов никуда не уходят.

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
| Код с mchi.site | короткий 8-значный код привязки часов, см. [docs/mchi-feed.md](docs/mchi-feed.md) |

**Демо-данные МЧИ** показывают пример без сервера, чтобы посмотреть, как всё выглядит.

## Быстрый старт

### 1. Инструменты (один раз)

1. Java 17 (например, `winget install EclipseAdoptium.Temurin.17.JDK`).
2. **Connect IQ SDK Manager** с [developer.garmin.com/connect-iq/sdk](https://developer.garmin.com/connect-iq/sdk/):
   войти Garmin-аккаунтом, скачать SDK и нужные модели часов.
3. [VS Code](https://code.visualstudio.com/) с расширением **Monkey C**:
   `Ctrl+Shift+P` → **Monkey C: Generate a Developer Key** (или свой ключ через OpenSSL).
   Ключ личный, в репозиторий не кладите.

### 2. Симулятор

Откройте папку в VS Code, `F5` → выберите модель (например, `epix2`, `fr265s`, `fenix9pro51mm`). Или из терминала:

```powershell
monkeyc -f monkey.jungle -d epix2 -o bin/mchi-epix2.prg -y <путь к developer_key.der>
connectiq
monkeydo bin/mchi-epix2.prg epix2
```

В симуляторе: **Settings → Language → Russian**, **Settings → Display Mode → Always-On**,
настройки циферблата — **File → Edit Persistent Storage → Edit Application.Properties data**.

### 3. Две сборки: открытая и бета

Garmin требует разные `id` приложения для открытой публикации и для Beta App:

- **Открытая сборка для магазина:** `manifest.xml` и `monkey.jungle` (загружается без галочки **Beta App**).
- **Бета-сборка:** `manifest-beta.xml` и `beta.jungle` (тот же список часов и разрешений, загружается с галочкой **Beta App**).

Проверить, что обе конфигурации синхронны:

```powershell
python tools/make_manifests.py --check
```

Собрать пакет `.iq` для Connect IQ Store ([apps.garmin.com/developer/upload](https://apps.garmin.com/en-US/developer/upload)):

```powershell
monkeyc -e -f monkey.jungle -o bin/MchiPulse.iq -y <путь к developer_key.der>
monkeyc -e -f beta.jungle -o bin/MchiPulse-beta.iq -y <путь к developer_key.der>
```

Текст и скриншоты для страницы магазина: [store/listing.md](store/listing.md).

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
| Обмен кода и данные с mchi.site | [`source/MchiFeedService.mc`](source/MchiFeedService.mc), протокол — [docs/mchi-feed.md](docs/mchi-feed.md) |
| Список часов и синхронность открытой/бета сборок | `tools/make_manifests.py` → `python tools/make_manifests.py` |
| Слои справа и цвета градиентов | `CUTS`, `LAYER_*`, `NIGHT_*`, `ACCENTS_TO`, `LEFT_STOPS` в `source/MchiTheme.mc` |
| Слоган, подписи, пункты настроек | `tools/make_settings.py` → `python tools/make_settings.py` |
| Героя | PNG с прозрачным фоном в `tools/heroes` → `python tools/make_images.py` |
| Значки | `docs/icons.svg` → лента PNG в `tools/icons-source.png` → `python tools/make_icons.py` |
| Шрифт цифр | `python tools/make_font.py <шрифт.ttf> <высота_px> resources-<размер>/fonts/time` (время) и `.../fonts/aod` (Always On) |

Размеры экранов: `resources-360` ([360×360](docs/sizes/360-fr265s.png), Forerunner 265S, Venu 2S), `resources-390` ([390×390](docs/sizes/390-epix2pro42mm.png), Epix Pro 42 мм, Forerunner 165/170/570 42 мм, Venu 3S/4 41 мм, vívoactive 5/6, MARQ 2 и др.), `resources-416` ([416×416](docs/sizes/416-epix2.png), Epix Gen 2 / Pro 47 мм, fēnix E / 8 43 мм / 9 43 мм, Forerunner 265, Venu 2 и др.), `resources-454` ([454×454](docs/sizes/454-fr965.png), Epix Pro 51 мм, fēnix 8/9 47 мм, Forerunner 570 47 мм / 965 / 970, Venu 3 / 4 45 мм, MARQ 3 и др.), `resources-466` ([466×466](docs/sizes/466-fenix9pro51mm.png), fēnix 9 Pro 51 мм). Скриптам нужен Python и Pillow.

Где брать идеи и чужой код: [docs/inspiration.md](docs/inspiration.md).
Макеты, из которых выбирали дизайн: [первый раунд](docs/concepts/round1.png), [второй раунд](docs/concepts/round2.png), [правая часть для 1.2](docs/concepts/round3.png), [слои, дорога и герой](docs/concepts/round4.png), [герои и батарейка](docs/concepts/round5.png).

## Лицензии

- Код — MIT, см. [LICENSE](LICENSE).
- Шрифт [Saira](https://github.com/Omnibus-Type/Saira) — SIL Open Font License 1.1, см. [fonts/OFL.txt](fonts/OFL.txt).
- Шрифт Roboto Condensed (начертание Bold, выделено из вариативного файла) — Apache License 2.0, см. [fonts/APACHE-2.0.txt](fonts/APACHE-2.0.txt).
- Слоник и название «МЧИ» принадлежат mchi.site и под MIT не распространяются.
