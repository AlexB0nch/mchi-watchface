"""
Собирает и проверяет манифесты и jungle-файлы для двух сборок из одного кода:
  открытая версия (Connect IQ Store):  manifest.xml      + monkey.jungle
  бета-версия (для проверки на часах): manifest-beta.xml + beta.jungle

У обеих сборок одинаковые версия, разрешения, языки и список часов, отличается
только id приложения (требование Garmin для Beta Apps).

Запуск из корня репозитория:
  python tools/make_manifests.py          # пересобрать файлы
  python tools/make_manifests.py --check  # проверить, что сборки не разошлись
"""
import argparse
import json
import os
import sys
import xml.etree.ElementTree as ET

VERSION = "1.3.1"
MIN_API = "3.4.0"

OPEN_ID = "0c184ef1bb434de79e70764b8538bc2f"
BETA_ID = "d5b1eafa583c4ed7973ec5c90f998e24"

PERMISSIONS = [
    ("Background", "Фоновая загрузка тренировки дня с mchi.site"),
    ("Communications", None),
    ("SensorHistory", "Body Battery и стресс"),
]
LANGUAGES = ["rus", "eng"]

# Все круглые AMOLED-часы Garmin (360, 390, 416, 454, 466 px) с Connect IQ >= 3.4
# без физических стрелок. Порядок: линейка -> id модели, размер экрана.
GROUPS = [
    ("Epix (Gen 2) и Epix Pro", [
        ("epix2", 416),
        ("epix2pro42mm", 390),
        ("epix2pro47mm", 416),
        ("epix2pro51mm", 454),
    ]),
    ("fēnix E / 8 / 9 (AMOLED)", [
        ("fenixe", 416),
        ("fenix843mm", 416),
        ("fenix847mm", 454),
        ("fenix8pro47mm", 454),
        ("fenix943mm", 416),
        ("fenix947mm", 454),
        ("fenix9pro43mm", 416),
        ("fenix9pro47mm", 454),
        ("fenix9pro51mm", 466),
    ]),
    ("Forerunner (AMOLED)", [
        ("fr70", 390),
        ("fr165", 390),
        ("fr165m", 390),
        ("fr170", 390),
        ("fr170m", 390),
        ("fr265", 416),
        ("fr265s", 360),
        ("fr57042mm", 390),
        ("fr57047mm", 454),
        ("fr965", 454),
        ("fr970", 454),
    ]),
    ("Venu и vívoactive (круглые AMOLED, Connect IQ >= 3.4)", [
        ("venu2", 416),
        ("venu2plus", 416),
        ("venu2s", 360),
        ("venu3", 454),
        ("venu3s", 390),
        ("venu441mm", 390),
        ("venu445mm", 454),
        ("vivoactive5", 390),
        ("vivoactive6", 390),
    ]),
    ("MARQ, Approach, Descent, Instinct AMOLED, D2", [
        ("marq2", 390),
        ("marq2aviator", 390),
        ("marq3", 454),
        ("approachs50", 390),
        ("approachs7042mm", 390),
        ("approachs7047mm", 454),
        ("approachs7243mm", 416),
        ("approachs7247mm", 454),
        ("descentg2", 390),
        ("descentmk343mm", 390),
        ("descentmk351mm", 454),
        ("instinct3amoled45mm", 390),
        ("instinct3amoled50mm", 416),
        ("d2airx10", 416),
        ("d2mach1", 416),
        ("d2mach2", 454),
        ("d2mach2pro", 454),
    ]),
]

DEVICES = [(dev, screen) for _, items in GROUPS for dev, screen in items]
EXCLUDED_SDK = {
    "d2air", "venu", "venud",                  # Connect IQ < 3.4
    "venusq2", "venusq2m", "venux1",           # прямоугольные
    "instinctcrossoveramoled",                 # физические стрелки
}


def render_manifest(app_id: str) -> str:
    prod_lines = []
    for title, items in GROUPS:
        prod_lines.append(f"            <!-- {title} -->")
        for dev, _ in items:
            prod_lines.append(f'            <iq:product id="{dev}"/>')
    perm_lines = []
    for perm, comment in PERMISSIONS:
        if comment:
            perm_lines.append(f"            <!-- {comment} -->")
        perm_lines.append(f'            <iq:uses-permission id="{perm}"/>')
    lang_lines = [f"            <iq:language>{lang}</iq:language>" for lang in LANGUAGES]
    return (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<iq:manifest version="3" xmlns:iq="http://www.garmin.com/xml/connectiq">\n'
        f'    <iq:application id="{app_id}" type="watchface" name="@Strings.AppName" '
        f'entry="MchiFaceApp" launcherIcon="@Drawables.LauncherIcon" '
        f'minApiLevel="{MIN_API}" version="{VERSION}">\n'
        "        <iq:products>\n"
        + "\n".join(prod_lines)
        + "\n        </iq:products>\n"
        "        <iq:permissions>\n"
        + "\n".join(perm_lines)
        + "\n        </iq:permissions>\n"
        "        <iq:languages>\n"
        + "\n".join(lang_lines)
        + "\n        </iq:languages>\n"
        "        <iq:barrels/>\n"
        "    </iq:application>\n"
        "</iq:manifest>\n"
    )


def render_jungle(manifest_name: str) -> str:
    lines = [
        f"project.manifest = {manifest_name}",
        "",
        "# Проверка типов: 0 = выкл, 1 = мягкая. Код написан без строгих аннотаций.",
        "project.typecheck = 0",
        "",
        "# Ресурсы (шрифт Saira, значки, герои) нарезаны под размер экрана каждой модели.",
    ]
    for dev, screen in DEVICES:
        lines.append(f"{dev}.resourcePath = $({dev}.resourcePath);resources-{screen}")
    return "\n".join(lines) + "\n"


def parse_manifest(path: str) -> dict:
    ns = {"iq": "http://www.garmin.com/xml/connectiq"}
    root = ET.parse(path).getroot()
    app = root.find("iq:application", ns)
    assert app is not None, f"{path}: нет iq:application"
    attrs = dict(app.attrib)
    app_id = attrs.pop("id")
    return {
        "id": app_id,
        "attrs": attrs,
        "products": [e.attrib["id"] for e in app.findall("iq:products/iq:product", ns)],
        "permissions": [e.attrib["id"] for e in app.findall("iq:permissions/iq:uses-permission", ns)],
        "languages": [e.text for e in app.findall("iq:languages/iq:language", ns)],
    }


def parse_jungle(path: str) -> tuple[str, dict[str, str]]:
    manifest = ""
    mapping: dict[str, str] = {}
    with open(path, encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            k, _, v = [x.strip() for x in line.partition("=")]
            if k == "project.manifest":
                manifest = v
            else:
                mapping[k] = v
    return manifest, mapping


def check_sdk_devices() -> list[str]:
    """Если установлен Connect IQ SDK, проверяет полноту списка круглых AMOLED-часов."""
    appdata = os.environ.get("APPDATA", "")
    dev_root = os.path.join(appdata, "Garmin", "ConnectIQ", "Devices")
    if not os.path.isdir(dev_root):
        return []
    errors = []
    expected = dict(DEVICES)
    for dev in sorted(os.listdir(dev_root)):
        cpath = os.path.join(dev_root, dev, "compiler.json")
        spath = os.path.join(dev_root, dev, "simulator.json")
        if not os.path.isfile(cpath):
            continue
        with open(cpath, encoding="utf-8") as f:
            comp = json.load(f)
        if str(comp.get("displayType", "")).lower() != "amoled":
            continue
        if dev in EXCLUDED_SDK:
            if dev in expected:
                errors.append(f"{dev}: исключённая модель попала в манифест")
            continue
        sim = {}
        if os.path.isfile(spath):
            with open(spath, encoding="utf-8") as f:
                sim = json.load(f)
        shape = sim.get("display", {}).get("shape")
        res = comp.get("resolution", {})
        w, h = res.get("width"), res.get("height")
        if shape == "round" and w == h and w in (360, 390, 416, 454, 466):
            if dev not in expected:
                errors.append(f"{dev} ({w}x{h}): круглая AMOLED-модель отсутствует в манифесте")
            elif expected[dev] != w:
                errors.append(f"{dev}: в jungle указан resources-{expected[dev]}, а экран {w}")
    return errors


def check() -> int:
    errors = []
    m_open = parse_manifest("manifest.xml")
    m_beta = parse_manifest("manifest-beta.xml")

    if m_open["id"] == m_beta["id"]:
        errors.append("id в manifest.xml и manifest-beta.xml совпадают (Garmin требует разные)")
    if m_open["id"] != OPEN_ID:
        errors.append(f"manifest.xml id={m_open['id']} != {OPEN_ID}")
    if m_beta["id"] != BETA_ID:
        errors.append(f"manifest-beta.xml id={m_beta['id']} != {BETA_ID}")

    for field in ("attrs", "products", "permissions", "languages"):
        if m_open[field] != m_beta[field]:
            errors.append(f"manifest.xml и manifest-beta.xml расходятся в поле {field}")

    j_open_m, j_open = parse_jungle("monkey.jungle")
    j_beta_m, j_beta = parse_jungle("beta.jungle")
    if j_open_m != "manifest.xml":
        errors.append(f"monkey.jungle указывает на {j_open_m} вместо manifest.xml")
    if j_beta_m != "manifest-beta.xml":
        errors.append(f"beta.jungle указывает на {j_beta_m} вместо manifest-beta.xml")
    if j_open != j_beta:
        errors.append("monkey.jungle и beta.jungle расходятся в настройках устройств")

    for prod in m_open["products"]:
        key = f"{prod}.resourcePath"
        if key not in j_open:
            errors.append(f"{prod}: есть в manifest.xml, но нет resourcePath в monkey.jungle")

    try:
        errors.extend(check_sdk_devices())
    except PermissionError:
        pass

    if errors:
        for e in errors:
            print("ОШИБКА:", e, file=sys.stderr)
        return 1
    print(f"OK: {len(m_open['products'])} моделей, открытая ({m_open['id'][:8]}…) и бета ({m_beta['id'][:8]}…) синхронны")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="проверить синхронность без перезаписи")
    args = ap.parse_args()

    if args.check:
        return check()

    for path, content in (
        ("manifest.xml", render_manifest(OPEN_ID)),
        ("manifest-beta.xml", render_manifest(BETA_ID)),
        ("monkey.jungle", render_jungle("manifest.xml")),
        ("beta.jungle", render_jungle("manifest-beta.xml")),
    ):
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(content)
    return check()


if __name__ == "__main__":
    raise SystemExit(main())
