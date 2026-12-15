import Toybox.Application;
import Toybox.Background;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

// Фоновый сервис: раз в 15 минут через телефон забирает JSON с mchi.site
// и передаёт его циферблату. Формат ответа описан в docs/mchi-feed.md.
(:background)
class MchiFeedService extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        var url = Application.Properties.getValue("MchiFeedUrl");
        if (!(url instanceof String) || url.length() == 0) {
            Background.exit(null);
            return;
        }

        var headers = { "Accept" => "application/json" };
        var token = Application.Properties.getValue("MchiToken");
        if (token instanceof String && token.length() > 0) {
            headers["Authorization"] = "Bearer " + token;
        }

        Communications.makeWebRequest(
            url,
            null,
            {
                :method => Communications.HTTP_REQUEST_METHOD_GET,
                :headers => headers,
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
            },
            method(:onResponse)
        );
    }

    // Ответ сервера раскладывается в плоский словарь с короткими ключами,
    // который циферблат читает из Application.Storage["mchi"].
    function onResponse(code, data) {
        var out = { "code" => code, "ts" => Time.now().value() };
        if (code == 200 && data instanceof Dictionary) {
            // Тренировка дня: {"today": {...}} или по-старому title/subtitle в корне.
            var today = data["today"];
            if (!(today instanceof Dictionary)) {
                today = data;
            }
            out["title"] = clip(today["title"], 28);
            out["subtitle"] = clip(today["subtitle"], 32);
            out["done"] = today["done"] == true;
            out["rest"] = today["rest"] == true;

            var week = data["week"];
            if (week instanceof Dictionary) {
                out["wkDone"] = num(week["done_km"]);
                out["wkPlan"] = num(week["plan_km"]);
                out["wkIdx"] = num(week["index"]);
                out["wkTotal"] = num(week["total"]);
            }

            out["next"] = clip(data["next_week"], 12);
            out["iv"] = clip(data["intervals"], 8);
            out["gm"] = clip(data["garmin"], 8);
            out["score"] = num(data["last_score"]);
            out["race"] = num(data["race_days"]);
            out["readiness"] = num(data["readiness"]);

            // Нагрузка из Intervals и пороги пульса
            var load = data["load"];
            if (load instanceof Dictionary) {
                out["fit"] = num(load["fitness"]);
                out["fat"] = num(load["fatigue"]);
                out["form"] = num(load["form"]);
            }
            var thr = data["thresholds"];
            if (thr instanceof Dictionary) {
                out["aet"] = num(thr["aet"]);
                out["lthr"] = num(thr["lthr"]);
            }
        }
        Background.exit(out);
    }

    // Фоновым данным разрешено не больше ~8 КБ, поэтому строки обрезаем.
    function clip(v, max) {
        if (!(v instanceof String)) {
            return null;
        }
        return v.length() > max ? v.substring(0, max) : v;
    }

    function num(v) {
        if (v instanceof Number || v instanceof Float || v instanceof Double || v instanceof Long) {
            return v.toFloat();
        }
        return null;
    }
}
