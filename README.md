# Perfiles de JOSM de AC3

Perfiles listos de [JOSM](https://josm.openstreetmap.de/) para las tareas de mapeo de AC3 (capítulo de OpenStreetMap en Colombia). Cada perfil abre JOSM con sus propias preferencias, plugins, estilos y reglas del validador, sin tocar tu JOSM de siempre.

| Perfil | Para qué | Trae |
|---|---|---|
| `indoor` | Mapeo de interiores (por ejemplo los edificios de la UNAL para el SotM 2027) | Estilo de interiores por piso, reglas de interiores y ruteo indoor, PicLayer (planos), utilsplugin2, capas de AC3 |
| `aceras` | Mapatones de aceras/andenes, bordillos y cruces | Estilo de bordillos por tipo, reglas de aceras, bordillos y cruces, utilsplugin2, capas de AC3 |
| `rios` | Mapeo de ríos y quebradas | Estilo de ríos por tipo (río, quebrada, canal, zanja; intermitentes punteados; alcantarillas), reglas de ríos (cauce cerrado, área con waterway, intermittent, nombre «Quebrada» como river y «Río» como stream, abreviados, mayúsculas, alcantarillas, source), FastDraw (dibujo a mano alzada), continuosDownload (descarga automática de datos al moverse), utilsplugin2, y en el menú Imágenes las capas del IGAC: Ríos y quebradas, Drenaje sencillo 2016 y 2022, Drenaje doble 2022 |

## Cómo se usa

1. Necesitas Java 17 o más nuevo. No hace falta el `josm.jnlp` ni bajar JOSM a mano: si no hay `josm-tested.jar` en tu carpeta personal (o en la ruta de la variable `JOSM_JAR`), el script lo baja de josm.openstreetmap.de, y si esa página falla, de la copia en [Releases](https://github.com/ac3colombia/josm-perfiles/releases) de este repositorio. El script también pone las opciones de Java que JOSM necesita (van antes de `-jar`).
2. Descarga este repositorio (botón **Code > Download ZIP**).
3. Abre el perfil (`indoor`, `aceras` o `rios`):
   - Linux o Mac: `./josm-perfil.sh indoor`
   - Windows: `josm-perfil.bat indoor`
4. La primera vez, JOSM carga la configuración del perfil desde este repositorio. Si los plugins no quedan activos, actívalos en Preferencias > Plugins y reinicia JOSM.

Cada perfil guarda todo en `~/.josm-perfiles/<perfil>`. Para empezar de cero, borra esa carpeta.

## Cómo funciona

JOSM guarda sus preferencias en una carpeta. Con `-Djosm.home=<carpeta>` se le dice qué carpeta usar, así que cada perfil es una carpeta distinta. La primera vez se usa `--load-preferences` con el `config.xml` del perfil, que **agrega** (no reemplaza) los estilos, reglas, plugins y la lista de capas a lo que JOSM trae por defecto.

## Contenido

- `perfiles/<perfil>/config.xml`: lo que se agrega a JOSM en cada perfil.
- `estilos/`: estilos MapCSS de AC3.
- `validaciones/`: reglas del validador de AC3.
- Las capas vienen de [ac3colombia/capas-josm](https://github.com/ac3colombia/capas-josm).

Preguntas: contacto@ac3.org.co

## Consejos del perfil `rios`

- Activa las capas del IGAC en el menú **Imágenes** (salen arriba con el prefijo «AC3 ·»). Son superposiciones: ponlas sobre una ortofoto o imagen satelital.
- **FastDraw**: escoge su herramienta en la barra de la izquierda (o su atajo de teclado) y arrastra siguiendo el río; `Enter` termina. La simplificación de la línea se ajusta en sus preferencias.
- **continuosDownload**: baja los datos de OSM solo al moverte; se enciende y apaga con su opción «Descarga continua / Download continuously» [!] (verificar dónde la pone tu versión de JOSM). No lo uses a zoom muy alejado.
- **Sentido del agua:** la línea se dibuja de arriba (nacimiento) hacia abajo (desembocadura). Para ver las flechas: Preferencias > Vista > dibujar la dirección de las vías.
- **Si ya abriste el perfil antes:** borra la carpeta `~/.josm-perfiles/rios` para que cargue el estilo y las reglas nuevas.
- Las capas del IGAC sirven de guía: verifica con la imagen antes de trazar, y la licencia de algunas capas está por verificar [!].

## Copia de JOSM en Releases

En [Releases](https://github.com/ac3colombia/josm-perfiles/releases) hay una copia del `josm-tested.jar` probado, con su número de versión, por si la página de JOSM no responde. JOSM es software libre (GPL v2 o posterior); la copia es idéntica a la oficial de https://josm.openstreetmap.de, de donde sale su código fuente.
