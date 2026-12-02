"""Descarga recursos CC0 de Poly Haven (modelos glTF y texturas) a 1k.
    python polyhaven.py <carpeta> model Sofa_01 CoffeeTable_01 ...
    python polyhaven.py <carpeta> tex wood_floor_deck plastered_wall ...
Licencia: CC0 (https://polyhaven.com/license)
"""
import json, os, sys, urllib.request

UA = {"User-Agent": "ViernesMcKenna-asset-fetch/1.0"}


def get(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=120) as r:
        return r.read()


def save(url, path):
    if os.path.exists(path) and os.path.getsize(path) > 0:
        return
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = get(url)
    with open(path, "wb") as f:
        f.write(data)


def model(dest, name, res="1k"):
    files = json.loads(get(f"https://api.polyhaven.com/files/{name}"))
    g = files["gltf"][res]["gltf"]
    d = os.path.join(dest, name)
    save(g["url"], os.path.join(d, os.path.basename(g["url"])))
    for rel, info in g.get("include", {}).items():
        save(info["url"], os.path.join(d, rel))
    print("model", name)


def tex(dest, name, res="1k"):
    files = json.loads(get(f"https://api.polyhaven.com/files/{name}"))
    d = os.path.join(dest, name)
    for kind, key in [("Diffuse", "diff"), ("nor_gl", "nor"), ("Rough", "rough"), ("AO", "ao")]:
        if kind in files and res in files[kind]:
            info = files[kind][res].get("jpg") or files[kind][res].get("png")
            ext = "jpg" if "jpg" in files[kind][res] else "png"
            save(info["url"], os.path.join(d, f"{name}_{key}.{ext}"))
    print("tex", name)


if __name__ == "__main__":
    dest, kind = sys.argv[1], sys.argv[2]
    for n in sys.argv[3:]:
        try:
            (model if kind == "model" else tex)(dest, n)
        except Exception as e:
            print("FAIL", n, e)
