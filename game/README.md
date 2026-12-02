# Viernes Mckenna: proyecto de Godot 4

Este es el proyecto real del juego. Contiene toda la demo de la versión web, pasada a Godot 4 y montada con escenas que se ven y se editan en el editor:

1. El viaje con el Ente.
2. El salón de Aleix, que es jugable.
3. La calle, también jugable, con Dalmau, Joan Botella, el coche y el gato.
4. La panadería Valero.
5. El epílogo de la luna.
6. La pantalla de «Misión cumplida» y el avance de la misión 2.

## Cómo abrirlo

1. Instala **Godot 4.3** o una versión más nueva (la normal, no hace falta la .NET). Está probado con la 4.7.
2. En el gestor de proyectos, pulsa **Importar** y elige el archivo `project.godot` de esta carpeta.
3. La primera vez tarda un poco: Godot importa los modelos, los sonidos y las texturas.
4. Pulsa **F5** (o el botón ▶) para jugar.

## Gráficos

En el menú de pausa (Esc) está **Gráficos: altos / bajos**. Se guarda para la próxima vez.

- **Altos**: niebla volumétrica en la calle, farolas con luz y sombras reales, oclusión ambiental (SSAO) y antialiasing MSAA. En un portátil con gráfica integrada AMD va a unos 85 fps.
- **Bajos**: sin todo eso, con los conos de luz falsos de la versión web. Unos 125 fps en el mismo PC.

También se puede arrancar en bajos con `godot --path . -- --baja`.

## Controles

| Acción | Teclado | Mando |
|---|---|---|
| Andar | WASD o flechas | Stick izquierdo |
| Correr | Shift | X / Cuadrado |
| Interactuar / avanzar texto | E, Espacio o Enter | A / Cruz |
| Elegir opción | 1, 2, 3, 4 o ratón | — |
| Saltar el túnel del viaje | Espacio o clic | A |
| Pausa (velocidad de texto, auto, reiniciar...) | Esc | Start |
| Historial de diálogo | H | — |

## Todo está en escenas (se ve y se edita en el editor)

Desde la versión 0.6 el juego está montado como un proyecto normal de Godot: cada personaje, objeto, zona y pantalla es una escena `.tscn` que puedes abrir con doble clic en el panel **Sistema de archivos** (abajo a la izquierda).

| Carpeta | Qué hay |
|---|---|
| `scenes/main.tscn` | La escena principal: interfaz (UI), post-proceso (PostFX), pantallas y el hueco donde se carga cada zona (Level) |
| `scenes/levels/` | Las zonas: `ente_trip` (el viaje), `salon`, `street` (la calle y el epílogo) y `bakery` (la panadería) |
| `scenes/characters/` | Los 7 personajes. Cada uno es un CharacterBody3D con su modelo, su cápsula de colisión y su sombra |
| `scenes/props/` | Objetos: coche, gato, libro de Dalmau, carpeta de Joan, bolsa del pan, móvil, luna, paquete, panecillo y el Ente |
| `scenes/ui/` | La interfaz del juego (`game_ui`), el título y «Misión cumplida» |

Cada zona tiene siempre los mismos nodos:

- **WorldEnvironment**: niebla, luz ambiente, brillo. Lo que cambies aquí es lo que sale en el juego.
- **Camera3D**: la cámara (con una luz de relleno, **Fill**). Durante el juego la mueve el script.
- **Lights**: las luces de la zona. Muévelas, cambia su color o añade más.
- **Set**: el escenario (`assets/models/*.glb`).
- **Characters**: los personajes que hay en la zona. Se pueden mover y girar; en el Inspector, **Start Pose** es la postura inicial (de pie, sentado, tumbado...).
- **Props**: objetos sueltos (el coche, el gato, la luna...).
- **Interactables**: los puntos con los que Adri puede interactuar. Cada uno dibuja un aro dorado en el editor con su radio. En el Inspector: `Label` (el aviso), `Entry` (la entrada del guion en `data/dialogue`), `Kind` (hablar, mirar o salir), `Npc` (a quién se mira), `Radius` y `Once`. Para añadir uno nuevo, duplica uno (Ctrl+D), muévelo y cambia el texto y la entrada.
- **Colliders**: las paredes y obstáculos invisibles (formas azules). Mueve o añade CollisionShape3D para cambiar por dónde se puede andar.

Para probar una zona suelta, pon `--scene=calle` (o salon, panaderia, epilogo, viaje) en los argumentos (ver más abajo) y pulsa F5. Con F6 no funciona, porque las zonas necesitan la interfaz de `main.tscn`.

La lógica (qué pasa en cada momento, las cámaras de cada frase, las animaciones) sigue en los scripts de `scripts/scenes/`.

### Regenerar las escenas

`tools/generar_escenas.tscn` vuelve a crear todas las escenas a partir de los datos. **Sobrescribe tus cambios**, así que úsalo solo si quieres empezar de cero:

```
godot --headless --path . res://tools/generar_escenas.tscn
godot --headless --path . res://tools/generar_escenas.tscn -- --solo=props,characters
```

## Estructura de los scripts

```
project.godot            Configuración, autoloads y controles (Proyecto > Ajustes > Mapa de entrada)
scripts/
  main.gd                Gestor de escenas: título -> zonas -> «Misión cumplida»
  core/
    game_state.gd        Estado de la partida: stats, relaciones, flags, reloj, calidad (autoload GameState)
    dialogue_runner.gd   Lee los guiones JSON nodo a nodo
    sound.gd             Efectos y música con fundidos (autoload Sound)
  ui/
    game_ui.gd           La interfaz: diálogo, retratos, opciones, HUD, móvil, pausa...
    title_screen.gd      Pantalla de título
    mission_screen.gd    «Misión cumplida» y el avance de la misión 2
    ui_kit.gd            Fuentes, botones y fondos comunes
  world/
    person.gd            Personajes: poses, andar/correr, gestos, mirar, caras animadas
    explorer.gd          Control del jugador (física de Godot), objetos y marcador
    interactable.gd      Los puntos de interacción de las zonas
    props.gd             Cómo se construyen los objetos (para regenerarlos)
    ente_model.gd        Materiales y brillos del Ente (también en el editor)
    street_fx.gd         Árboles 3D, farolas y niebla volumétrica de la calle
    smooth_cam.gd        Cámara con suavizado
    shadows.gd           Materiales compartidos (sombras, brillos) y luces de los niveles
  scenes/
    base_scene.gd        Base de las zonas (cámara, entorno, post-proceso, diálogo)
    ente_trip.gd         El viaje: túnel, hiperespacio y el Ente
    salon.gd             El salón (jugable)
    street.gd            La calle (jugable) y el epílogo
    bakery.gd            La panadería Valero
tools/generar_escenas.*  Generador de las escenas
shaders/                 Fondo del viaje, piel de obsidiana, ojos, plumas, halo, nubes, luna, follaje, post-proceso
data/
  dialogue/*.json        Los guiones (aquí se cambian los textos)
  characters.json        Nombres y colores de cada personaje
  levels/*.json          Luces y colisiones originales de cada nivel
assets/                  Modelos (.glb), caras, retratos, audio e imágenes de la interfaz
```

## Cambiar los diálogos

Los textos están en `data/dialogue/`, un archivo por escena. Cada nodo tiene estos campos:

- `speaker`: quién habla.
- `expression`: neutral, contento, preocupado o sorprendido.
- `text`: lo que dice.
- `next`: el nodo que va después.
- `choices`: opciones, cada una con `text`, `next`, `effects` y, si hace falta, `if`.
- `effects`: cambios en las stats, las relaciones o los flags.
- `cue` y `fx`: órdenes para la escena, como abrir la puerta, sacar el móvil o el pulso del Ente.
- `time`: minutos que pasan en el reloj.

`entries` son los puntos de entrada de las interacciones jugables (por ejemplo, `"dalmau": "d01"`).

En los textos, `{chosen_name}` se cambia por el nombre que eliges con el Ente.

## Opciones de prueba

Puedes empezar directamente en una escena, ver la demo sola o sacar capturas:

```
godot --path . -- --scene=calle         # salon, calle, panaderia, epilogo, mision, viaje
godot --path . -- --autoplay            # avanza sola toda la demo
godot --path . -- --autoplay --shots=/ruta/carpeta   # y guarda una captura cada 2,5 s
```

Con `--shots`, además, se guarda la primera frase de cada personaje que habla (`habla_<zona>_<personaje>_1.png`), útil para comparar caras y retratos.

En el editor, esto se pone en **Proyecto > Ajustes > Depuración > Argumentos de línea de comandos**.

## Personajes y retratos

Los modelos 3D de los personajes se generan con el código de la versión web (`web/src/people.js`: proporciones, pelo, ropa y caras pintadas) y se exportan a Godot con:

```
node tools/personajes/exportar.mjs              # los 7 personajes
node tools/personajes/exportar.mjs dalmau joan  # solo algunos
```

Esto escribe `assets/models/characters/<id>.glb` y las caras `assets/faces/<id>_<expresión>_<boca><parpadeo>.jpg`. Necesita Node, Chrome o Edge e internet (descarga three.js r128). Después, al abrir Godot, se reimportan solos.

Para ver a todos juntos y comparar: `godot --path . res://tools/pasarela_personajes.tscn -- --out=C:/carpeta` guarda una foto de grupo y primeros planos de cada uno (o `tools/personajes/probar.sh carpeta`, que además fuerza la reimportación).

Los retratos de diálogo son `assets/portraits/<id>_neutral.webp` (o .png), de 768x768 con fondo transparente. Para preparar uno a partir de una ilustración con fondo blanco:

```
godot --headless --path . -s res://tools/preparar_retrato.gd -- C:/ruta/ilustracion.png dalmau
```

## Estilo PS2

En el menú de pausa está **Estilo PS2: sí / no** (o `--sin-ps2` al arrancar). Activado:

- Post-proceso (`shaders/post.gdshader`): halo suave en lo claro, imagen algo blanda, etalonaje (sombras frías, luces cálidas), tramado con menos colores y entrelazado muy suave.
- Render 3D al 80 % de resolución (más blando, como la consola, y más rápido).
- Luz con más contraste: menos luz ambiente plana, lámparas más fuertes y con sombras.
- Detalle fotográfico en paredes y suelos (fotos CC0 de Poly Haven, `scripts/world/set_detail.gd`) y suelo mojado con reflejos en la calle (calidad alta).

## Exportar (web y Linux)

`export_presets.cfg` tiene dos presets: **Web** (sin hilos, sirve con cualquier servidor) y **Linux**. Con las plantillas de exportación de Godot 4.7.2 instaladas:

```
godot --headless --path . --export-release "Web" ../export/web/index.html
godot --headless --path . --export-release "Linux" ../export/linux/ViernesMcKenna.x86_64
```

La versión web usa el renderizador de compatibilidad: sin niebla volumétrica, SSAO ni reflejos, y con el brillo rebajado.

## Herramientas de prueba

- `tools/menu_check.gd`: recorre los menús pulsando teclas (plan `todo`) o con el ratón (plan `raton`) y comprueba en qué pantalla queda cada paso:
  `godot --path . -s res://tools/menu_check.gd -- --plan=raton --out=C:/carpeta`
- `--shot-every=0.8` junto a `--shots=carpeta` saca capturas más seguidas (por defecto cada 2,5 s).
- `tools/vista_modelo.tscn`: fotos de un modelo suelto (`-- --glb=res://... --out=C:/carpeta`).

## Bus L2 (Volvo 7900 Hybrid)

El bus de fuera es `assets/models/vehicles/volvo7900_l2.glb`, generado con `tools/blender/make_bus.py` (Blender, por código). Sus puertas (`door_f_a`...) y ruedas (`wheel_fl`...) tienen nombre para animarlas. La cinemática de la parada está en `scripts/world/bus_stop_cine.gd`: `arrive()` (llega a Estació Nord y Adri sube) y `depart()` (Adri baja en Les Arenes y el bus se va); la usa `scripts/scenes/bus.gd`.

## Ideas para seguir

- Los modelos están exportados desde la versión web. Se pueden ir sustituyendo por modelos hechos en Blender **con los mismos nombres de articulaciones** (hips, torso, neck, head, thigh_R/L, knee_R/L, shoulder_R/L, elbow_R/L, hand_R/L), y todo seguirá funcionando.
- Los retratos de Dalmau, Joan y Valero están generados a partir de su descripción. Si el equipo dibuja los suyos, basta con sustituir `assets/portraits/<id>_neutral.webp`.
- La versión web sigue siendo la que se comparte para probar. Este proyecto es la base para crecer: más misiones, guardado y menús.
