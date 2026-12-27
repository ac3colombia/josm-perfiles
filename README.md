# Perfiles de JOSM de AC3

Perfiles listos de [JOSM](https://josm.openstreetmap.de/) para las tareas de mapeo de AC3 (capítulo de OpenStreetMap en Colombia). Cada perfil abre JOSM con sus propias preferencias, plugins, estilos y reglas del validador, sin tocar tu JOSM de siempre.

| Perfil | Para qué | Trae |
|---|---|---|
| `indoor` | Mapeo de interiores (por ejemplo los edificios de la UNAL para el SotM 2027) | Estilo de interiores por piso, reglas de interiores y ruteo indoor, PicLayer (planos), utilsplugin2, capas de AC3 |
| `aceras` | Mapatones de aceras/andenes, bordillos y cruces | Estilo de bordillos por tipo, reglas de aceras, bordillos y cruces, utilsplugin2, capas de AC3 |

## Cómo se usa

1. Descarga `josm-tested.jar` desde josm.openstreetmap.de y déjalo en tu carpeta personal (o define la variable `JOSM_JAR`).
2. Descarga este repositorio (botón **Code > Download ZIP**).
3. Abre el perfil:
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
