# МЧИ Pulse — циферблат Garmin Epix для mchi.site

![МЧИ Pulse](docs/preview.png)

Циферблат для Garmin **Epix (Gen 2)** и **Epix Pro** в стиле [mchi.site](https://mchi.site) —
AI-бегового тренера МЧИ. Палитра, шрифт Unbounded и логотип взяты с сайта, а нижняя строка
показывает тренировку дня из МЧИ.

Слева направо: стандартный вид, маджента на чернильном фоне, бирюзовый вариант и режим Always On.

## Что на экране

- **Время** крупными цифрами Unbounded: часы белым, минуты акцентным цветом, секунды сбоку.
- **Дата** на языке часов: `ПН 14 ДЕК`.
- **Два кольца** по краям: по умолчанию шаги к цели (слева) и Body Battery (справа).
- **Три поля** внизу: пульс, шаги, Body Battery (можно выбрать из 13 метрик).
- **Строка mchi.site**: тренировка дня и готовность из МЧИ (если подключить фид), иначе `mchi.site`.
- **Always On** для AMOLED: тусклое время, которое сдвигается каждую минуту, чтобы экран не выгорал.

## Настройки

| Настройка              | Варианты |
|------------------------|----------|
| Акцентный и второй цвет | лайм, бирюза, маджента, оранжевый, фиолетовый, трава, белый |
| Фон                    | чёрный (экономит батарею на AMOLED) или чернильный `#0C0A22` как на сайте |
| Шрифт времени          | МЧИ (Unbounded) или системный Garmin |
| Левое / правое кольцо  | шаги, Body Battery, батарея, активные минуты, этажи, стресс, готовность МЧИ |
| Поля 1–3               | пульс, шаги, калории, Body Battery, стресс, батарея, дистанция, этажи, активные минуты, восстановление, температура, уведомления, готовность МЧИ |
| Переключатели          | секунды, риски, логотип, строка mchi.site |
| Фид mchi.site          | адрес и токен, см. [docs/mchi-feed.md](docs/mchi-feed.md) |

Поиграть с настройками без часов можно в [docs/designer.html](docs/designer.html): откройте файл
в браузере, это живое превью с той же раскладкой, что и на часах.

## Быстрый старт

### 1. Инструменты (один раз)

1. Установите [VS Code](https://code.visualstudio.com/) и расширение **Monkey C** от Garmin.
2. Скачайте **Connect IQ SDK Manager** с [developer.garmin.com/connect-iq/sdk](https://developer.garmin.com/connect-iq/sdk/),
   войдите своим Garmin-аккаунтом, установите последний SDK и устройства
   **Epix (Gen 2)** и **Epix Pro** (вкладка Devices).
3. В VS Code: `Ctrl+Shift+P` → **Monkey C: Verify Installation**, затем
   **Monkey C: Generate a Developer Key**. Ключ личный, в репозиторий его не кладите
   (`.gitignore` это уже учитывает).

### 2. Запуск в симуляторе

```powershell
git clone https://github.com/AlexB0nch/mchi-watchface.git
```

Откройте папку в VS Code, нажмите `F5` (или **Monkey C: Run**) и выберите `epix2`.
Откроется симулятор с циферблатом. Настройки в симуляторе: **File → Edit Persistent Storage**.

### 3. На часы

1. `Ctrl+Shift+P` → **Monkey C: Build for Device** → `epix2` (или ваша модель Epix Pro).
2. Подключите часы кабелем: они появятся в Проводнике как диск/устройство **GARMIN**.
3. Скопируйте получившийся `.prg` в папку `GARMIN/APPS` и отключите часы.
4. На часах: долгое нажатие на циферблате → выберите **МЧИ Pulse**.

> Настройки циферблата в приложении Garmin Connect доступны только для приложений из
> Connect IQ Store. При установке кабелем меняйте значения по умолчанию в
> `resources/properties/properties.xml` и пересобирайте. Второй путь — загрузить сборку в
> Connect IQ Store как **Beta**: её видите только вы, и все настройки появятся на телефоне.
> Сборка для магазина: **Monkey C: Export Project** → файл `.iq`.

## Как менять дизайн самому

| Хочу поменять                          | Где |
|----------------------------------------|-----|
| Цвета, отступы, положение строк, кольца | [`source/MchiTheme.mc`](source/MchiTheme.mc) — все координаты в долях экрана |
| Что и как рисуется                     | [`source/MchiFaceView.mc`](source/MchiFaceView.mc), метод `onUpdate` |
| Откуда берутся метрики                 | [`source/MchiData.mc`](source/MchiData.mc) |
| Список настроек и их названия          | `resources/settings/settings.xml`, `resources*/strings/strings.xml` |
| Шрифт цифр времени                     | `python tools/make_font.py <шрифт.ttf> <высота_px> resources-416/fonts/time` |
| Логотип и иконку                       | замените `tools/logo-source.png`, запустите `python tools/make_images.py` |

Порядок работы: правите превью в `docs/designer.html` (константы `T` там те же, что в
`MchiTheme.mc`), когда нравится — переносите числа в `MchiTheme.mc` и проверяете в симуляторе.

Высота цифр сейчас: 67 px для Epix Pro 42 мм (390×390), 71 px для Epix Gen 2 (416×416),
76 px для Epix Pro 47/51 мм (454×454). Скрипты в `tools/` требуют Python и Pillow
(`pip install pillow`).

## Структура

```
manifest.xml            модели часов, разрешения, языки
monkey.jungle           сборка; шрифты под размер экрана каждой модели
source/
  MchiFaceApp.mc        точка входа, настройки, фоновые данные
  MchiFaceView.mc       отрисовка циферблата
  MchiData.mc           пульс, Body Battery, стресс, дистанция, погода
  MchiFeedService.mc    фоновый запрос к mchi.site
  MchiTheme.mc          палитра и раскладка
resources/              строки (англ.), настройки, логотип, иконка
resources-rus/          русские строки
resources-390|416|454/  bitmap-шрифт Unbounded под каждый экран
tools/                  генераторы шрифта и картинок
docs/                   превью, дизайнер, описание фида mchi.site
```

## Лицензии

- Код — MIT, см. [LICENSE](LICENSE).
- Шрифт [Unbounded](https://github.com/googlefonts/unbounded) — SIL Open Font License 1.1, см. [fonts/OFL.txt](fonts/OFL.txt).
- Логотип и название «МЧИ» принадлежат mchi.site и под MIT не распространяются.
