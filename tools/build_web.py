#!/usr/bin/env python3
"""Genera la versión web jugable (web/index.html) a partir de los datos del juego.

Mete dentro del HTML los guiones (game/data/dialogue/*.json), los personajes y,
si existen, los retratos de game/assets/portraits/*.png|webp, y el código de web/src/*.js. Así la versión web y
la de Godot usan siempre los mismos textos.

Uso:  python tools/build_web.py
"""
import base64
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAME = ROOT / "game"
WEB = ROOT / "web"

data = {
    "characters": json.loads((GAME / "data" / "characters.json").read_text(encoding="utf-8")),
    "dialogue": {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in sorted((GAME / "data" / "dialogue").glob("*.json"))},
    "portraits": {
        p.stem: f"data:image/{p.suffix[1:]};base64," + base64.b64encode(p.read_bytes()).decode()
        for p in sorted((GAME / "assets" / "portraits").iterdir()) if p.suffix in (".png", ".webp")
    },
}
template = (WEB / "template.html").read_text(encoding="utf-8")
SRC_ORDER = ["portraits", "audio", "engine", "trip", "people", "stage", "salon", "street", "bakery", "finale", "main"]
src = "\n".join((WEB / "src" / f"{n}.js").read_text(encoding="utf-8") for n in SRC_ORDER)
out = template.replace("/*__DATA__*/null", json.dumps(data, ensure_ascii=False)).replace("/*__SRC__*/", src)
(WEB / "index.html").write_text(out, encoding="utf-8")
print(f"web/index.html generado ({len(out) // 1024} KB, {len(data['portraits'])} retratos)")
