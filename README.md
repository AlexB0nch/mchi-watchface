# МЧИ Pulse — циферблат Garmin Epix для mchi.site

> Слишком медленный, чтобы победить, слишком упрямый, чтобы бросить.

![МЧИ Pulse в симуляторе Epix (Gen 2): обычный режим и Always On](docs/preview.png)

Циферблат для Garmin **Epix (Gen 2)** и **Epix Pro** в стиле [mchi.site](https://mchi.site) —
AI-бегового тренера МЧИ. Цвета из дизайн-токенов сайта, цифры шрифтом Unbounded,
по кругу — слоган, а внизу бежит фиолетовый слоник.

## Что на экране

- **Слоган по кругу:** сверху «слишком медленный, чтобы победить», снизу «слишком упрямый, чтобы бросить».
- **Индикаторы МЧИ** сверху: **I** — Intervals.icu синхронизируется, **G** — Garmin подключён,
  **ПЛАН** — план на следующую неделю готов и выгружен, **8/10** — оценка прошлой тренировки.
  Зелёный — всё хорошо, оранжевый — требует внимания, красный — ошибка, тусклый — нет данных.
- **Время** цифрами Unbounded: часы белым, минуты акцентным цветом.
- **Четыре поля** по бокам от времени: по умолчанию пульс, Body Battery, шаги, секунды.
- **Тренировка дня** из плана МЧИ, с галочкой когда выполнена.
- **Дорожка недели со слоником:** слоник бежит к флажку по мере выполнения км недели
  (слева — неделя плана 5/16, справа — 24/42 км). Без данных МЧИ — по шагам за день.
- **Кольца по бокам:** шаги и Body Battery (или готовность, км недели, стресс и др.).
- **Always On:** тусклое время и слоник, сдвигаются каждую минуту, чтобы AMOLED не выгорал.

## Настройки

| Настройка | Варианты |
|---|---|
| Акцентный и второй цвет | лайм, бирюза, маджента, оранжевый, фиолетовый, трава, белый |
| Фон | чёрный (экономит батарею) или чернильный `#0C0A22` как на сайте |
| Шрифт времени | МЧИ (Unbounded) или системный Garmin |
| Над датой | индикаторы МЧИ, логотип или ничего |
| Кольца слева / справа | шаги, Body Battery, батарея, активные минуты, этажи, стресс, готовность МЧИ, план недели МЧИ |
| 4 поля у времени | пульс, шаги, калории, Body Battery, стресс, батарея, дистанция, этажи, активные минуты, восстановление, температура, уведомления, секунды, готовность / км недели / дней до старта / оценка тренировки из МЧИ |
| Переключатели | слоган, слоник, тренировка дня, риски, **демо-данные МЧИ** |
| Фид mchi.site | адрес и токен часов, см. [docs/mchi-feed.md](docs/mchi-feed.md) |

**Демо-данные МЧИ** показывают пример индикаторов, тренировки и слоника без сервера —
удобно посмотреть, как всё будет выглядеть.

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

> Настройки в приложении Garmin Connect доступны только для приложений из Connect IQ Store.
> При установке кабелем меняйте значения по умолчанию в `resources/properties/properties.xml`
> и пересобирайте. Или загрузите сборку в Connect IQ Store как **Beta** (видна только вам) —
> тогда все настройки появятся на телефоне. Сборка для магазина: **Monkey C: Export Project**.

## Как менять дизайн самому

| Хочу поменять | Где |
|---|---|
| Цвета, положение строк, размер слогана, кольца | [`source/MchiTheme.mc`](source/MchiTheme.mc) — координаты в долях экрана |
| Что и как рисуется | [`source/MchiFaceView.mc`](source/MchiFaceView.mc), метод `onUpdate` |
| Метрики часов | [`source/MchiData.mc`](source/MchiData.mc) |
| Данные с mchi.site | [`source/MchiFeedService.mc`](source/MchiFeedService.mc), формат — [docs/mchi-feed.md](docs/mchi-feed.md) |
| Слоган, подписи, пункты настроек | `tools/make_settings.py` → `python tools/make_settings.py` |
| Слоника | `docs/elephant.svg` → PNG с прозрачным фоном в `tools/elephant-source.png` → `python tools/make_images.py` |
| Шрифт цифр | `python tools/make_font.py <шрифт.ttf> <высота_px> resources-416/fonts/time` |

Экраны: Epix Pro 42 мм — 390×390 (`resources-390`), Epix Gen 2 и Epix Pro 47 мм — 416×416
(`resources-416`), Epix Pro 51 мм — 454×454 (`resources-454`). Скриптам нужен Python и Pillow.

Где брать идеи и чужой код: [docs/inspiration.md](docs/inspiration.md).

## Лицензии

- Код — MIT, см. [LICENSE](LICENSE).
- Шрифт [Unbounded](https://github.com/googlefonts/unbounded) — SIL Open Font License 1.1, см. [fonts/OFL.txt](fonts/OFL.txt).
- Логотип, слоник и название «МЧИ» принадлежат mchi.site и под MIT не распространяются.
