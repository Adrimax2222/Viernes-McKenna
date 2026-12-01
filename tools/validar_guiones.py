#!/usr/bin/env python3
"""Valida los guiones de diálogo de Viernes Mckenna.

Uso:
    python tools/validar_guiones.py            # valida todos los guiones
    python tools/validar_guiones.py --leer     # además imprime el guion legible

Comprueba que cada nodo apunta a nodos que existen, que los personajes
existen en characters.json, que los efectos usan rutas válidas, que las
escenas de destino existen y que no hay nodos inalcanzables.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "game"
DIALOGUE_DIR = ROOT / "data" / "dialogue"
CHARACTERS = ROOT / "data" / "characters.json"
SCENES_DIR = ROOT / "scenes"

TABLES = {
    "player": {"chosen_name"},
    "stats": {"confianza", "conduccion", "cordura", "puestada", "salud"},
    "relaciones": None,  # cualquier personaje de characters.json
    "flags": None,       # cualquier nombre
}
KNOWN_FX = {"palette_shift", "ente_pulse", "geometry_collapse_slow", "silence", "white_flash"}


def check_path(path: str, chars: dict, where: str, errors: list[str]) -> None:
    table, _, key = path.partition(".")
    if table not in TABLES or not key:
        errors.append(f"{where}: ruta inválida '{path}'")
        return
    allowed = TABLES[table]
    if table == "relaciones" and key not in chars:
        errors.append(f"{where}: personaje desconocido en '{path}'")
    elif allowed is not None and key not in allowed:
        errors.append(f"{where}: clave desconocida en '{path}'")


def check_effects(effects: list, chars: dict, where: str, errors: list[str]) -> None:
    for e in effects:
        if "set" in e:
            check_path(e["set"], chars, where, errors)
        elif "add" in e:
            check_path(e["add"], chars, where, errors)
            if not isinstance(e.get("value"), (int, float)):
                errors.append(f"{where}: 'add' necesita un número")
        else:
            errors.append(f"{where}: efecto sin 'set' ni 'add': {e}")


def validate(path: Path, chars: dict) -> tuple[list[str], list[str]]:
    errors: list[str] = []
    warnings: list[str] = []
    data = json.loads(path.read_text(encoding="utf-8"))
    nodes: dict = data.get("nodes", {})
    start = data.get("start")
    if start not in nodes:
        errors.append(f"start '{start}' no existe")
    check_effects(data.get("on_enter", []), chars, "on_enter", errors)

    for nid, n in nodes.items():
        w = f"[{nid}]"
        if n.get("speaker") not in chars:
            errors.append(f"{w} personaje desconocido '{n.get('speaker')}'")
        check_effects(n.get("effects", []), chars, w, errors)
        if "fx" in n and n["fx"] not in KNOWN_FX:
            warnings.append(f"{w} fx '{n['fx']}' no lo interpreta ninguna escena todavía")
        targets = [n["next"]] if "next" in n else []
        for i, c in enumerate(n.get("choices", [])):
            check_effects(c.get("effects", []), chars, f"{w} opción {i + 1}", errors)
            if "next" in c:
                targets.append(c["next"])
        for t in targets:
            if t not in nodes:
                errors.append(f"{w} apunta a '{t}', que no existe")
        if "goto_scene" in n and not (SCENES_DIR / f"{n['goto_scene']}.tscn").exists():
            errors.append(f"{w} escena destino '{n['goto_scene']}' no existe")
        ends = "goto_scene" in n or n.get("end") or ("next" not in n and "choices" not in n)
        if not targets and not ends:
            errors.append(f"{w} no tiene salida")

    # Nodos inalcanzables
    seen, stack = set(), [start]
    while stack:
        nid = stack.pop()
        if nid in seen or nid not in nodes:
            continue
        seen.add(nid)
        n = nodes[nid]
        if "next" in n:
            stack.append(n["next"])
        stack.extend(c["next"] for c in n.get("choices", []) if "next" in c)
    for nid in nodes:
        if nid not in seen:
            warnings.append(f"[{nid}] es inalcanzable")
    return errors, warnings


def print_readable(path: Path, chars: dict) -> None:
    data = json.loads(path.read_text(encoding="utf-8"))
    print(f"\n=== {data.get('scene')} ===")
    for nid, n in data["nodes"].items():
        name = chars.get(n.get("speaker"), {}).get("name") or "Narrador"
        print(f"{nid:>5}  {name}: {n.get('text', '')}")
        for i, c in enumerate(n.get("choices", []), 1):
            print(f"         {i}. {c['text']}  -> {c.get('next')}")


def main() -> int:
    chars = json.loads(CHARACTERS.read_text(encoding="utf-8"))
    total_errors = 0
    for path in sorted(DIALOGUE_DIR.glob("*.json")):
        errors, warnings = validate(path, chars)
        status = "OK" if not errors else f"{len(errors)} errores"
        print(f"{path.name}: {status}")
        for e in errors:
            print(f"  ERROR  {e}")
        for w in warnings:
            print(f"  aviso  {w}")
        total_errors += len(errors)
        if "--leer" in sys.argv:
            print_readable(path, chars)
    return 1 if total_errors else 0


if __name__ == "__main__":
    sys.exit(main())
