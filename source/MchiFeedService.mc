import Toybox.Application;
import Toybox.Background;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;

// Общие помощники подключения к mchi.site (в модулях Monkey C нельзя писать private).
(:background)
module MchiPair {

    const DEFAULT_FEED_URL = "https://mchi.site/api/watch/today";
    const DEFAULT_PAIR_URL = "https://mchi.site/api/watch/pair";
    const ALPHABET = "23456789ABCDEFGHJKMNPQRSTUVWXYZ";
    const RETRY_SEC = 3600;   // после 404 или 429 ждём час

    // Убирает пробелы и дефисы и переводит код в верхний регистр.
    function cleanCode(raw) {
        if (!(raw instanceof String) || raw.length() == 0) {
            return "";
        }
        var s = raw.toUpper();
        var out = "";
        for (var i = 0; i < s.length(); i++) {
            var ch = s.substring(i, i + 1);
            if (!ch.equals(" ") && !ch.equals("-") && !ch.equals("\t") && !ch.equals("\r") && !ch.equals("\n")) {
                out += ch;
            }
        }
        return out;
    }

    function isValidCode(code) {
        if (!(code instanceof String) || code.length() != 8) {
            return false;
        }
        for (var i = 0; i < 8; i++) {
            if (ALPHABET.find(code.substring(i, i + 1)) == null) {
                return false;
            }
        }
        return true;
    }

    function feedUrl() {
        var raw = Application.Properties.getValue("MchiFeedUrl");
        return (raw instanceof String && raw.length() > 0) ? raw : DEFAULT_FEED_URL;
    }

    function pairUrl(feed) {
        var n = feed.length();
        if (n > 6 && feed.substring(n - 6, n).equals("/today")) {
            return feed.substring(0, n - 6) + "/pair";
        }
        return DEFAULT_PAIR_URL;
    }

    function legacyToken() {
        var raw = Application.Properties.getValue("MchiToken");
        return (raw instanceof String && raw.length() > 0) ? raw : null;
    }

    function hasLegacy() {
        var rawUrl = Application.Properties.getValue("MchiFeedUrl");
        return (rawUrl instanceof String && rawUrl.length() > 0) || legacyToken() != null;
    }
}

// Фоновый сервис: меняет одноразовый код на токен часов через POST /pair,
// затем раз в 15 минут забирает JSON с mchi.site и передаёт его в onBackgroundData.
(:background)
class MchiFeedService extends System.ServiceDelegate {

    private var _pairCode = null;
    private var _pairedToken = null;
    private var _feedUrl = null;

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        var code = MchiPair.cleanCode(Application.Properties.getValue("MchiCode"));
        _feedUrl = MchiPair.feedUrl();

        if (code.length() > 0) {
            if (!MchiPair.isValidCode(code)) {
                Background.exit(null);
                return;
            }
            _pairCode = code;
            var auth = Application.Storage.getValue("mchiAuth");
            if (auth instanceof Dictionary && code.equals(auth["code"])) {
                if (auth["revoked"] == true) {
                    Background.exit(null);
                    return;
                }
                var tok = auth["token"];
                if (tok instanceof String && tok.length() > 0) {
                    requestFeed(_feedUrl, tok);
                    return;
                }
                var err = auth["err"];
                var errTs = auth["errTs"];
                if ((err == 404 || err == 429) && errTs != null && Time.now().value() - errTs < MchiPair.RETRY_SEC) {
                    Background.exit(null);
                    return;
                }
            }
            requestPair(MchiPair.pairUrl(_feedUrl), code);
            return;
        }

        if (MchiPair.hasLegacy()) {
            requestFeed(_feedUrl, MchiPair.legacyToken());
            return;
        }
        Background.exit(null);
    }

    private function requestPair(url, code) {
        Communications.makeWebRequest(
            url,
            { "code" => code },
            {
                :method => Communications.HTTP_REQUEST_METHOD_POST,
                :headers => {
                    "Content-Type" => Communications.REQUEST_CONTENT_TYPE_JSON,
                    "Accept" => "application/json"
                },
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
            },
            method(:onPairResponse)
        );
    }

    function onPairResponse(code, data) {
        if (code == 200 && data instanceof Dictionary) {
            var tok = data["token"];
            if (tok instanceof String && tok.length() > 0) {
                _pairedToken = tok;
                requestFeed(_feedUrl, tok);
                return;
            }
        }
        Background.exit({
            "pairCode" => _pairCode,
            "pairErr" => code == 200 ? -1 : code,
            "ts" => Time.now().value()
        });
    }

    private function requestFeed(url, token) {
        var headers = { "Accept" => "application/json" };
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
    // который приложение сохраняет в Application.Storage в onBackgroundData.
    function onResponse(code, data) {
        var out = { "code" => code, "ts" => Time.now().value() };
        if (_pairCode != null) {
            out["pairCode"] = _pairCode;
        }
        if (_pairedToken != null) {
            out["pairToken"] = _pairedToken;
        }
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
