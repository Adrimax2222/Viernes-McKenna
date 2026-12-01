# Viernes Mckenna: proyecto de Godot 4

Este es el proyecto real del juego. Contiene toda la demo de la versión web (v0.5), pasada a Godot 4:

1. El viaje con el Ente.
2. El salón de Aleix, que es jugable.
3. La calle, también jugable, con Dalmau, Joan Botella, el coche y el gato.
4. La panadería Valero.
5. El epílogo de la luna.
6. La pantalla de «Misión cumplida» y el avance de la misión 2.

## Cómo abrirlo

1. Instala **Godot 4.3** o una versión más nueva (la normal, no hace falta la .NET).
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

## Estructura

```
project.godot            Configuración, autoloads y controles (Proyecto > Ajustes > Mapa de entrada)
scenes/main.tscn         Escena principal (solo carga scripts/main.gd)
scripts/
  main.gd                Gestor de escenas, título, «Misión cumplida» y avance
  core/
    game_state.gd        Estado de la partida: stats, relaciones, flags, reloj (autoload GameState)
    dialogue_runner.gd   Lee los guiones JSON nodo a nodo
    sound.gd             Efectos y música con fundidos (autoload Sound)
  ui/game_ui.gd          Toda la interfaz: diálogo, retratos, opciones, HUD, móvil, pausa...
  world/
    person.gd            Personajes 3D: poses, andar/correr, gestos, mirar, caras animadas
    explorer.gd          Control del jugador: movimiento, colisiones, objetos, marcador
    smooth_cam.gd        Cámara con suavizado
    shadows.gd           Materiales compartidos (sombras, brillos) y luces de los niveles
    street_fx.gd         Calle: árboles 3D con viento, farolas reales, niebla volumétrica y lo que se vuelve translúcido si tapa a Adri
  scenes/
    base_scene.gd        Base de las escenas 3D (cámara, entorno, post-proceso, diálogo)
    ente_trip.gd         Escena 1: túnel, hiperespacio y el Ente
    salon.gd             Escena 2: el salón (jugable)
    street.gd            Escenas 3 y 5: la calle (jugable) y el epílogo
    bakery.gd            Escena 4: la panadería Valero
shaders/                 Hojas de los árboles, fondo del viaje, piel de obsidiana, ojos, plumas, halo, nubes, luna, post-proceso
data/
  dialogue/*.json        Los guiones (aquí se cambian los textos)
  characters.json        Nombres y colores de cada personaje
  levels/*.json          Luces y colisiones de cada nivel
assets/
  models/                Escenarios, el Ente y los 7 personajes (.glb)
  faces/                 Caras por expresión, boca y parpadeo
  portraits/             Ilustraciones del equipo para los diálogos
  audio/                 Efectos y músicas (.wav)
  ui/                    Imágenes de la interfaz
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

En el editor, esto se pone en **Proyecto > Ajustes > Depuración > Argumentos de línea de comandos**.

## Ideas para seguir

- Los modelos están exportados desde la versión web. Se pueden ir sustituyendo por modelos hechos en Blender **con los mismos nombres de articulaciones** (hips, torso, neck, head, thigh_R/L, knee_R/L, shoulder_R/L, elbow_R/L, hand_R/L), y todo seguirá funcionando.
- Dalmau, Joan y Valero todavía usan siluetas como retrato. Cuando el equipo tenga sus ilustraciones, basta con dejarlas en `assets/portraits/<id>_neutral.png`.
- La versión web sigue siendo la que se comparte para probar. Este proyecto es la base para crecer: más misiones, guardado y menús.
