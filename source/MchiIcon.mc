import Toybox.Lang;

// Значки лежат в шрифтах IconsS/M/L: буква — значок. Порядок из tools/make_icons.py.
module MchiIcon {
    const HEART = "A";
    const BOLT = "B";
    const WEEK = "C";
    const FITNESS = "D";
    const FATIGUE = "E";
    const FORM = "F";
    const RUNNER = "G";
    const STRESS = "H";
    const FLAG = "I";
    const AEROBIC = "J";
    const LACTATE = "K";
    const CHECK = "L";
    const SUN = "M";
    const PARTLY = "N";
    const CLOUD = "O";
    const RAIN = "P";
    const SNOW = "Q";
    const STORM = "R";
    const FOG = "S";
    const STEPS = "T";
    const ROUTE = "U";
    const FLAME = "V";

    // Код погоды Garmin (Weather.CONDITION_*, 0–53) -> значок.
    const WEATHER = [
        SUN, PARTLY, CLOUD, RAIN, SNOW, FOG, STORM, SNOW, FOG, FOG,
        RAIN, RAIN, STORM, RAIN, RAIN, RAIN, SNOW, SNOW, SNOW, SNOW,
        CLOUD, SNOW, PARTLY, SUN, RAIN, RAIN, RAIN, RAIN, STORM, FOG,
        FOG, RAIN, STORM, FOG, SNOW, FOG, STORM, FOG, FOG, FOG,
        SUN, STORM, STORM, SNOW, SNOW, RAIN, SNOW, SNOW, SNOW, RAIN,
        SNOW, SNOW, PARTLY, CLOUD
    ];

    function weather(code) {
        return (code == null || code < 0 || code >= WEATHER.size()) ? CLOUD : WEATHER[code];
    }
}
