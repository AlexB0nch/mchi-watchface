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
    function onBackgroundData(data) {
        if (data instanceof Dictionary) {
            Application.Storage.setValue("mchi", data);
        }
        WatchUi.requestUpdate();
    }

    // Включает фоновую загрузку только если в настройках указан адрес фида.
    function updateBackground() {
        if (!(Toybox.System has :ServiceDelegate)) {
            return;
        }
        var url = Application.Properties.getValue("MchiFeedUrl");
        if (url instanceof String && url.length() > 0) {
            Background.registerForTemporalEvent(new Time.Duration(FEED_INTERVAL_MIN * 60));
        } else {
            Background.deleteTemporalEvent();
            Application.Storage.deleteValue("mchi");
        }
    }
}
