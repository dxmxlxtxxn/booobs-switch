# BOOOOOOOOOOBS en Nintendo Switch: port nativo no oficial

<p align="center"><img src="images/banner.jpg" alt="BOOOOOOOOOOBS, juego de combinar gemas hecho con Unity" width="640"></p>

Port de [BOOOOOOOOOOBS](https://store.steampowered.com/app/2087450/) para jugarlo **de forma nativa en una Nintendo Switch con Atmosphère**, a partir de **tu propia copia de Steam**.
Sin streaming, sin Linux y sin emulador: corre como un programa homebrew (`.nro`), con pantalla táctil o con un cursor que se mueve con el stick.

*[English summary below](#english)*

> **Juego para adultos (+18).** Este repositorio no muestra contenido explícito.
>
> **Acá no está el juego ni el motor, y no hay enlaces para bajarlos.** Necesitás comprar el juego.
> Es un proyecto de fans, sin relación con CutePenGames, Unity ni Nintendo. El juego y sus imágenes pertenecen a su autor; las que se ven acá son solo ilustrativas y no están bajo la licencia MIT.

<p align="center"><img src="images/board.jpg" alt="Tablero de gemas de BOOOOOOOOOOBS corriendo con el port de Nintendo Switch" width="560"></p>

<p align="center"><img src="images/icon.jpg" alt="Ícono de BOOOOOOOOOOBS para el menú de homebrew de Nintendo Switch" width="200"></p>

<sub>El tablero, recortado de una captura tomada con el mismo programa en un emulador durante las pruebas en la PC.</sub>

## Estado

| | |
|---|---|
| En una consola real | funciona, según quien lo jugó; sin mediciones de velocidad |
| Menú, diálogos con opciones y tablero | probados también en emulador, a 30 FPS |
| Victoria y premio con imagen | probados en emulador |
| Premios con video | **sin comprobar** |
| Juego completo | **sin comprobar** |

Los logros y demás funciones de Steam no están. Probado con la versión 1.2.0.2.

## Cómo se juega

Abrí el menú de homebrew **manteniendo R al iniciar un juego**, así el programa tiene toda la memoria, y elegí BOOOOOOOOOOBS.

| | |
|---|---|
| Pantalla | tocá para elegir; arrastrá las gemas por su fila o su columna |
| Stick izquierdo | mueve el cursor |
| A | clic; mantenelo apretado para arrastrar |
| X | clic derecho |
| + y − juntos | cerrar |

Si algo falla, el detalle queda en `/booobs/log.txt` de la SD.

## Qué necesitás

- Una Switch con Atmosphère y el menú de homebrew, y 1 GB libre en la SD.
- El juego comprado en Steam, en su versión de Linux.
- Una PC con Windows, Git Bash, Python 3 y [devkitPro](https://devkitpro.org/) en `C:\devkitPro` (devkitA64, libnx, switch-mesa, switch-zlib).
- Unity **2021.3.5f1** con soporte de Android (SDK, NDK y JDK), instalado desde Unity.
- El archivo `2021.3.5f1.dump` del proyecto [TypeTreeDumps](https://github.com/AssetRipper/TypeTreeDumps).

## Cómo se arma

1. **Bajá la versión de Linux de tu copia.** En la consola de Steam (`steam://open/console`):

       download_depot 2087450 2087453

   Queda en `steamapps/content/app_2087450/depot_2087453`. `JUEGO` es su carpeta `BOOOOOOOOOOBS_Data`.
2. Opcional, el ícono. Usa el logo que Steam ya guardó en tu PC:

       powershell -ExecutionPolicy Bypass -File icon.ps1 "C:\Program Files (x86)\Steam\appcache\librarycache\2087450\logo.png" "C:\ruta\icon.jpg"

3. **Armá todo.** `EDITOR` es la carpeta de Unity que contiene `Data`, y `TRABAJO` una carpeta nueva, de ruta corta y sin espacios. Baja las dos herramientas, les aplica los cambios de `patches` y deja el resultado en `TRABAJO/sd`. Tarda unos minutos:

       bash build.sh EDITOR JUEGO 2021.3.5f1.dump TRABAJO icon.jpg

4. Copiá el contenido de `TRABAJO/sd` a la raíz de la SD.

No compartas la carpeta armada: contiene el juego y partes de Unity.

## Cómo funciona

Los scripts del juego se compilan para ARM64 con las herramientas de Unity, y la biblioteca de Unity para Android corre sobre una capa que contesta lo que le pediría a Android. Eso lo hacen [unity-gles-convert](https://github.com/dxmxlxtxxn/unity-gles-convert) y [nx-unity](https://github.com/dxmxlxtxxn/nx-unity), hechas para el port de [Nunholy](https://github.com/dxmxlxtxxn/nunholy-switch).

Lo que este juego necesitó de más, útil si estás portando otro de **Unity 2021**:

| | |
|---|---|
| Mouse | `mouse.c` responde las funciones de `UnityEngine.Input` con la pantalla táctil o el cursor. Sirve para juegos hechos para mouse sin tocar su código |
| Steam | sin su biblioteca, Steamworks.NET cierra el juego. Se le contesta que Steam no está abierto, y sigue sin logros |
| Tipos genéricos | Odin y Yarn Spinner crean tipos que IL2CPP no compila. `extra_types.txt` los lista; el error "missing AOT support" dice cuáles faltan |
| Sonido | Unity 2021 busca OpenSL ES. La opción `-disableOpenSL` lo lleva a la salida que sí está |
| Swappy | el regulador de cuadros de Android hacía caer el programa. Se apaga en los ajustes del juego |
| Memoria | el recolector de Unity 2021 devuelve páginas con `mmap(PROT_NONE)` sobre la misma dirección |
| Metadatos | Unity los copia una sola vez por `unity_app_guid`. Si no cambia con cada compilación, usa los viejos y falla de formas raras |

| Archivo | Para qué |
|---|---|
| `build.sh` | arma todo, de la copia de Steam a la carpeta para la SD |
| `patches/` | los cambios a las dos herramientas |
| `extra_types.txt` | los tipos genéricos de este juego |
| `app-booobs.mk`, `icon.ps1` | nombre, carpeta e ícono del programa |

## English

Unofficial native port of **BOOOOOOOOOOBS** (Unity 2021 match-3 game, Steam, **adults only**) to a **Nintendo Switch** running Atmosphère. It is homebrew: no streaming, no Linux, no emulation on the console.
**No game or engine files are included or linked**; you need your own Steam copy (Linux depot 2087453), Unity 2021.3.5f1 with Android support, devkitPro, Python 3 and Git Bash on Windows.

    bash build.sh UNITY_EDITOR GAME_DATA 2021.3.5f1.dump WORK [icon.jpg]

Then copy the contents of `WORK/sd` to the root of the SD card and open it from the homebrew menu, holding R while starting a game.

Play by touch, or move a cursor with the left stick and click with A (hold it to drag). It works on a real console according to the person who played it; menu, dialogues, board and an image reward were also tested in an emulator at 30 FPS. **Video rewards and the whole game have not been checked.** There are no Steam achievements.

Useful for other **Unity 2021** ports: mouse input answered by touch or a stick cursor, extra AOT generic types for Odin and Yarn Spinner, Steamworks.NET without Steam, and the sound, frame pacing and memory differences from Unity 2022. See `patches/` and the table above.

## Licencia

MIT para los textos, scripts y parches de este repositorio. Las imágenes del juego quedan fuera: son de su autor.
