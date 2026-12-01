# Viernes Mckenna

Novela visual con partes jugables (estilo RPG). Esta es la demo del **Capítulo 0 · La noche del viernes**, versión 0.5:

1. Un viaje psicodélico hasta el Ente, una entidad colosal que te pide tu nombre y te manda a por pan.
2. Despiertas en el salón de Aleix y sales de casa.
3. Recorres a pie el Carrer Major hasta la panadería Valero, antes de que cierre a las 21:00.

![El Ente](docs/capturas/godot_ente.png)
![El salón](docs/capturas/godot_salon.png)
![La calle](docs/capturas/godot_calle.png)
![La panadería](docs/capturas/godot_panaderia.png)

## Qué hay en el repositorio

| Carpeta | Qué es |
| --- | --- |
| `game/` | **El juego de verdad, en Godot 4.** Lee `game/README.md` para abrirlo, ver los controles y saber dónde está cada cosa. |
| `web/` | La versión web de la demo, para que la prueben los amigos desde el navegador o el móvil. `web/index.html` es un único archivo que se genera con `python tools/build_web.py`. |
| `tools/` | Scripts que generan la web y los sonidos (`make_audio.py`). |
| `docs/` | Capturas. |
| `backups/` | Copias del código antiguo. |

## Abrir el juego en Godot (Windows)

1. Descarga **Godot 4.3** o más nuevo (versión estándar): https://godotengine.org/download/windows/
2. Abre Godot, pulsa **Importar** y elige `game/project.godot`.
3. Pulsa **F5** para jugar.

Controles: **WASD/flechas** para andar, **Shift** para correr, **E/Espacio** para interactuar y avanzar, **1-4** para elegir y **Esc** para la pausa.

Poco truco con el druco.
