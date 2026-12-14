# Фид mchi.site для циферблата

Циферблат умеет раз в 15 минут забирать с mchi.site «тренировку дня» и показывать её
в нижней строке, а оценку готовности — в поле или кольце «Готовность МЧИ».

Пока адрес фида не задан в настройках, циферблат никуда не ходит и просто пишет `mchi.site`.

## Как это работает

```
mchi.site  ──HTTPS──▶  телефон (Garmin Connect)  ──Bluetooth──▶  часы (фоновый сервис)
```

1. В настройках циферблата указан `Адрес фида mchi.site` и, по желанию, `Токен mchi.site`.
2. Фоновый сервис часов (`source/MchiFeedService.mc`) раз в 15 минут делает `GET` на этот адрес
   через телефон. Если указан токен, он уходит в заголовке `Authorization: Bearer <токен>`.
3. Ответ сохраняется на часах. Данные старше 24 часов не показываются.

## Что должен вернуть сервер

`GET https://mchi.site/api/watch/today` (адрес любой, его задаёт пользователь) →
`200 OK`, `Content-Type: application/json`:

```json
{
  "title": "Интервалы 6×800",
  "subtitle": "Z4 · 52 мин",
  "readiness": 81
}
```

| Поле        | Тип          | Где видно                                   | Ограничение               |
|-------------|--------------|---------------------------------------------|---------------------------|
| `title`     | строка       | нижняя строка, акцентным цветом            | обрезается до 28 символов |
| `subtitle`  | строка       | строка под ней, серым                       | обрезается до 32 символов |
| `readiness` | число 0–100  | поле/кольцо «Готовность МЧИ»                | необязательно             |

Любые другие поля игнорируются. День отдыха можно вернуть так: `{"title": "Отдых", "subtitle": "восстановление"}`.

## Требования Garmin к серверу

- Только **HTTPS** с нормальным сертификатом (Let's Encrypt подходит).
- Ответ маленький: часы принимают несколько килобайт, держите JSON в пределах 1 КБ.
- Телефон должен быть рядом и подключён к часам, иначе запрос не уйдёт (это нормально:
  на часах останутся последние данные).

## Пример эндпоинта (FastAPI)

```python
from fastapi import FastAPI, Header, HTTPException

app = FastAPI()

@app.get("/api/watch/today")
def watch_today(authorization: str = Header(default="")):
    user = find_user_by_token(authorization.removeprefix("Bearer ").strip())
    if user is None:
        raise HTTPException(status_code=401)
    w = todays_workout(user)          # из плана МЧИ
    return {
        "title": w.title if w else "Отдых",
        "subtitle": f"{w.zone} · {w.minutes} мин" if w else "восстановление",
        "readiness": readiness_score(user),   # HRV, сон, Body Battery
    }
```

## Как проверить без сервера

В симуляторе Connect IQ откройте редактор настроек приложения (**File → Edit Persistent Storage →
Application.Properties**), поставьте `MchiFeedUrl` на любой публичный HTTPS-адрес с JSON того же
формата и запустите фоновое событие вручную из меню симулятора (пункт **Background Events**).
