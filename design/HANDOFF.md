# Bocado — Paquete de diseño para desarrollo

App móvil de nutrición: escaneas tu comida con la cámara y te dice gramos, calorías y macros. Estilo **neumórfico** (relieves suaves, sin bordes), en español.

Este paquete contiene el diseño completo (43 pantallas) para implementarlo. Cada pantalla está en `pantallas/*.dc.html`: es HTML con **estilos en línea exactos** (medidas, colores, sombras, radios) y un bloque `<script type="text/x-dc">` al final con la lógica de ejemplo (estado, cálculos, datos de muestra). Úsalos como especificación visual y de comportamiento: no son código de producción.

Cómo leer un `.dc.html`:
- `{{variable}}` = valor calculado en `renderVals()` del script al final del archivo.
- `<sc-for list="{{items}}" as="x">` = repetir para cada elemento. `<sc-if value="{{cond}}">` = mostrar si se cumple.
- `onClick="{{fn}}"` = acción. `<a href="Otra.dc.html">` = navegar a esa pantalla.
- Tamaño de diseño: **390 × 844 px** (iPhone 14/15). Zonas con scroll: el contenedor con `overflow-y: auto`.

---

## 1. Sistema de diseño (tokens)

### Colores — modo claro
| Token | Valor | Uso |
|---|---|---|
| `bg` | `#E7EDE8` | Fondo de todo y de las superficies neumórficas |
| `shadowDark` | `#C3CDC5` | Sombra oscura (abajo‑derecha) |
| `shadowLight` | `#FFFFFF` | Sombra clara (arriba‑izquierda) |
| `shadowDarkStrong` | `#B7C2BA` | Sombra de botones de color |
| `text` | `#1D2A22` | Texto principal |
| `textMuted` | `#56645B` | Texto secundario |
| `textSoft` | `#3F4C44` | Texto de apoyo |
| `divider` / `track` | `#D5DDD7` | Separadores y pistas de anillos/barras |
| `accent` | `#2F7D4F` | Verde principal (botones, anillos, activos) |
| `accentHover` | `#24613D` | Enlaces al pulsar |
| `protein` | `#D9674A` | Proteína |
| `carbs` | `#E4A53A` | Carbohidratos (texto: `#B7862A` / `#946A12`) |
| `fat` | `#4F7FC4` | Grasas |
| `water` | `#3E6FB0` / `#6E9BD6` | Agua |
| `danger` | `#B4432A` | Por encima de meta, cerrar sesión |
| `today` | `#8DC39F` | Día actual en gráficas |

### Colores — modo oscuro (pantallas 31–33)
| Token | Valor |
|---|---|
| `bg` | `#1E2521` |
| `shadowDark` | `#131815` |
| `shadowLight` | `#2A342E` |
| `text` | `#E6EEE8` |
| `textMuted` | `#9FB0A5` |
| `divider` | `#2E3832` |
| `accent` | `#57B97B` (texto sobre acento: `#0E1811`) |

### Sombras neumórficas
- **Relieve (elevado):** `box-shadow: Npx Npx 2Npx shadowDark, -Npx -Npx 2Npx shadowLight` con N = 3 (chips), 4–5 (botones), 6 (tarjetas), 8–9 (tarjetas grandes), 10–14 (elementos héroe).
- **Hundido (inset):** igual con `inset`. Se usa para: estado *seleccionado/activo*, campos de texto, pistas de barras/anillos, contenedores de segmentos.
- Regla: **seleccionado = hundido; no seleccionado = elevado**.

### Tipografía (Google Fonts)
- Títulos y números: **Outfit** 500/600/700.
- Texto: **DM Sans** 400/500/600.
- Tamaños frecuentes: 12, 13, 14, 15, 17 (títulos de sección), 19 (título de pantalla), 24–28 (títulos grandes), 32–42 (cifras destacadas).

### Radios y espaciado
- Radios: 10–14 (chips y botones pequeños), 16–18 (botones, campos), 20–24 (tarjetas), 26–30 (tarjetas héroe), 50% (botones redondos).
- Margen lateral de pantalla: 24 px. Separación entre bloques: 14–22 px.
- Botones táctiles ≥ 44 px. Botón principal: 56–58 px de alto.

### Componentes que se repiten
Botón redondo 48 px (volver/acción), barra inferior de navegación flotante (76 px, radio 28, botón central de escanear de 66 px elevado), segmented control (contenedor hundido + opción elevada), stepper − / +, anillo de progreso SVG (stroke-dasharray), barra de macros, interruptor (switch) neumórfico, chips seleccionables, tarjeta de fila con icono hundido + textos + chevron, barra inferior fija con sombra superior.

---

## 2. Pantallas y flujos

| # | Archivo | Pantalla | Se llega desde |
|---|---|---|---|
| **Primer uso** ||||
| 1 | Bienvenida | Bienvenida | Inicio de la app / Cerrar sesión |
| 2 | Datos | Tus datos (1/4) | 1 «Empezar» |
| 3 | Objetivo | Objetivo y actividad (2/4) | 2 |
| 4 | Plan | Tu plan (3/4) — Mifflin‑St Jeor | 3 |
| 5 | CrearCuenta | Crear cuenta (4/4) | 4 «Guardar mi plan» |
| 6 | IniciarSesion | Iniciar sesión | 1 «Ya tengo una cuenta» |
| 7 | Recuperar | Recuperar contraseña | 6 |
| **Menú inferior** ||||
| 8 | Main | Inicio (kcal, macros, agua, ayuno, comidas) | Tab |
| 9 | Diario | Diario del día | Tab |
| 10 | Progreso | Progreso semanal, peso, coach | Tab |
| 11 | Perfil | Perfil y preferencias | Tab |
| **Registrar con cámara** ||||
| 12 | Scanner | Escáner (modos Comida/Código/Etiqueta/Voz) | Botón central |
| 13 | Plato | Plato con varios ingredientes + calidad | 12 (varios alimentos) |
| 14 | Ingrediente | Detalle de un ingrediente | 13 |
| 15 | Detalle | Resultado de un solo alimento | 12 (1 alimento / código) |
| 16 | Historial | Escaneos recientes | 12 |
| **Registrar a mano** ||||
| 17 | Buscar | Buscar alimentos | 9 «Añadir comida» |
| 18 | CrearAlimento | Crear alimento | 17, 12 (Etiqueta) |
| **Seguimiento** ||||
| 19 | Calendario | Calendario mensual | 9 |
| 20 | Peso | Registrar peso | 10 |
| 21 | Notificaciones | Notificaciones | 8 (campana) |
| **Perfil y ajustes** ||||
| 22 | EditarPerfil | Editar perfil | 11 |
| 23 | Metas | Metas diarias | 11 |
| 24 | Unidades | Unidades | 11 |
| **Funciones destacadas** ||||
| 25 | Porcion3D | Medir porción en 3D (LiDAR) | 12 «Medir en 3D» |
| 26 | QueCeno | ¿Qué ceno? (sugerencias) | 8, 21 |
| 27 | Racha | Racha flexible con comodines | 10, 21 |
| 28 | Voz | Registrar por voz | 12 «Voz» |
| 29 | Bloqueo | Widgets pantalla de bloqueo + Live Activity | Sistema |
| 30 | WidgetsInicio | Widgets pantalla de inicio | Sistema |
| **Modo oscuro** ||||
| 31–33 | MainOscuro, ScannerOscuro, PlatoOscuro | Inicio / Escáner / Plato en oscuro | Perfil › Modo oscuro |
| **Escaneo inteligente** ||||
| 34 | AntesDespues | Antes y después (descuenta sobras) | 13 |
| 35 | Carta | Escanear carta de restaurante | 26, 17 |
| 36 | Receta | Receta casera por raciones | 17 |
| **Asistente** ||||
| 37 | Coach | Coach semanal | 10, 21 |
| 38 | AjusteMetas | Ajuste automático de metas | 37 |
| 39 | ListaCompra | Lista de la compra | 37, 36 |
| **Hábitos** ||||
| 40 | Retos | Retos e insignias | 27 |
| 41 | Recordatorios | Recordatorios inteligentes | 11 |
| **Salud integral** ||||
| 42 | Animo | Ánimo y hambre | 13 |
| 43 | Ayuno | Ayuno intermitente | 8 |

`canvas.json` contiene el orden, los títulos y las notas de flujo tal como están en el lienzo de diseño.

---

## 3. Datos de ejemplo coherentes
Usuario: Rolando, 30 años, 175 cm, 78.4 kg → meta 74 kg, actividad ligera, perder grasa (déficit 400 kcal).
Metas: **2,000 kcal · P 140 g · C 220 g · G 65 g** · Agua 2.5 L.
Hoy: 1,240 kcal consumidas (P 82 · C 150 · G 38), 974 g de comida, 760 kcal restantes, agua 1.25 L.
Valores nutricionales: referencias típicas por 100 g (ver arrays `DB`, `ING`, `base` en los scripts).
**Todos estos datos son de muestra**: en la app real vendrán del backend y de una base de datos de alimentos.

## 4. Imágenes
En `imagenes/`. Referenciadas en los `.dc.html` como `../imagenes/<nombre>.jpg`.
Atención: `manzana.jpg` y `avena.jpg` tienen marca de agua y `yogur.jpg` muestra una marca comercial → **sustituir por imágenes propias o con licencia** antes de publicar. `avatar.jpg` es la foto personal del autor.

## 5. Accesibilidad
Contraste de texto ≥ 4.5:1 respetado en la paleta. Todos los botones de icono llevan `aria-label`. Switches con `role="switch"`, opciones con `role="radio"`/`aria-pressed`. Mantenerlo en la implementación (accessibilityLabel / Semantics).

## 6. Pendiente / fuera del diseño
Lógica real de IA (reconocimiento de alimentos, voz, LiDAR, coach), autenticación, base de datos de alimentos, notificaciones push, widgets nativos (WidgetKit / Glance), sincronización con Apple Salud / Health Connect, pantallas legales (términos y privacidad).
