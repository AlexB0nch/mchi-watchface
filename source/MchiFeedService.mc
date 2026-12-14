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

    function onResponse(code, data) {
        var out = { "code" => code, "ts" => Time.now().value() };
        if (code == 200 && data instanceof Dictionary) {
            out["title"] = clip(data["title"], 28);
            out["subtitle"] = clip(data["subtitle"], 32);
            var r = data["readiness"];
            if (r instanceof Number || r instanceof Float) {
                out["readiness"] = r.toNumber();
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
}
