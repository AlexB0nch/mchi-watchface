import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

// Точка входа циферблата. Помечен (:background), потому что этот же класс
// запускается в фоновом процессе, который ходит за данными на mchi.site.
(:background)
class MchiFaceApp extends Application.AppBase {

    // Как часто часы спрашивают mchi.site (минимум, разрешённый Garmin, 5 минут).
    const FEED_INTERVAL_MIN = 15;

    var _view = null;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        updateBackground();
        _view = new MchiFaceView();
        return [_view];
    }

    // Вызывается, когда настройки поменяли в Garmin Connect / Connect IQ на телефоне.
    function onSettingsChanged() {
        if (_view != null) {
            _view.loadSettings();
        }
        updateBackground();
        WatchUi.requestUpdate();
    }

    function getServiceDelegate() {
        return [new MchiFeedService()];
    }

    // Сюда приходит результат фонового запроса (см. MchiFeedService).
    // Все записи в Application.Storage выполняются здесь, а не в фоновом процессе.
    function onBackgroundData(data) {
        if (data instanceof Dictionary) {
            var curCode = MchiPair.cleanCode(Application.Properties.getValue("MchiCode"));
            var pairCode = data["pairCode"];
            if (pairCode != null && !pairCode.equals(curCode)) {
                // Пока шёл запрос, пользователь сменил или стёр код.
                WatchUi.requestUpdate();
                return;
            }

            if (pairCode != null) {
                var tok = data["pairToken"];
                if (tok instanceof String && tok.length() > 0) {
                    var auth = { "code" => pairCode, "token" => tok };
                    if (data["code"] == 401) {
                        auth["revoked"] = true;
                    }
                    Application.Storage.setValue("mchiAuth", auth);
                    data.remove("pairToken");
                } else if (data["pairErr"] != null) {
                    Application.Storage.setValue("mchiAuth", {
                        "code" => pairCode,
                        "err" => data["pairErr"],
                        "errTs" => data["ts"]
                    });
                } else if (data["code"] == 401) {
                    Application.Storage.setValue("mchiAuth", {
                        "code" => pairCode,
                        "revoked" => true
                    });
                }
            }

            var status = data["code"];
            if (status != null) {
                Application.Storage.setValue("mchiStatus", { "code" => status, "ts" => data["ts"] });
                if (status == 200) {
                    Application.Storage.setValue("mchi", data);
                } else if (status == 401) {
                    Application.Storage.deleteValue("mchi");
                }
            }
        }
        ensurePeriodic();
        WatchUi.requestUpdate();
    }

    // Управляет фоновым опросом и очищает старые токены при смене или удалении кода.
    function updateBackground() {
        if (!(Toybox.System has :ServiceDelegate)) {
            return;
        }
        var code = MchiPair.cleanCode(Application.Properties.getValue("MchiCode"));
        if (code.length() > 0) {
            Application.Storage.deleteValue("mchiLegacy");
            if (!MchiPair.isValidCode(code)) {
                Background.deleteTemporalEvent();
                clearMchiStorage();
                return;
            }
            var auth = Application.Storage.getValue("mchiAuth");
            var same = (auth instanceof Dictionary) && code.equals(auth["code"]);
            if (!same) {
                clearMchiStorage();
                scheduleSoon();
                return;
            }
            ensurePeriodic();
            return;
        }

        // Код пуст: если раньше подключались кодом — забываем его и данные.
        if (Application.Storage.getValue("mchiAuth") != null) {
            clearMchiStorage();
        }

        if (MchiPair.hasLegacy()) {
            var legKey = MchiPair.feedUrl() + "|" + (MchiPair.legacyToken() != null ? MchiPair.legacyToken() : "");
            if (!legKey.equals(Application.Storage.getValue("mchiLegacy"))) {
                Application.Storage.setValue("mchiLegacy", legKey);
                Application.Storage.deleteValue("mchiStatus");
                scheduleSoon();
                return;
            }
            ensurePeriodic();
        } else {
            Application.Storage.deleteValue("mchiLegacy");
            Background.deleteTemporalEvent();
            clearMchiStorage();
        }
    }

    private function clearMchiStorage() {
        Application.Storage.deleteValue("mchi");
        Application.Storage.deleteValue("mchiAuth");
        Application.Storage.deleteValue("mchiStatus");
    }

    // При вводе нового кода запускаем обмен сразу (или через 5 минут — лимит Garmin).
    private function scheduleSoon() {
        try {
            var last = Background.getLastTemporalEventTime();
            if (last == null || Time.now().value() - last.value() >= 300) {
                Background.registerForTemporalEvent(Time.now());
            } else {
                Background.registerForTemporalEvent(last.add(new Time.Duration(305)));
            }
        } catch (ex) {
            ensurePeriodic();
        }
    }

    private function ensurePeriodic() {
        var code = MchiPair.cleanCode(Application.Properties.getValue("MchiCode"));
        if ((code.length() > 0 && MchiPair.isValidCode(code)) || (code.length() == 0 && MchiPair.hasLegacy())) {
            Background.registerForTemporalEvent(new Time.Duration(FEED_INTERVAL_MIN * 60));
        }
    }
}
