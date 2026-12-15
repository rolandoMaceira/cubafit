# Lista de pruebas en un teléfono real

Marca cada casilla con `[x]`. Si algo falla, apunta **qué pantalla, qué hiciste y qué pasó** (y si puedes, una captura). Al final hay una plantilla.

> Usa una **cuenta de prueba** (por ejemplo `tu-nombre+prueba1@gmail.com`), no tu cuenta real: la última sección borra la cuenta.

---

## 0. Preparación

- [ ] Teléfono Android con **depuración USB** activada (Ajustes › Opciones de desarrollador) y conectado por cable.
- [ ] `flutter devices` muestra el teléfono.
- [ ] Arrancar la app: `flutter run --dart-define-from-file=env.json`
- [ ] Mejor aún, probar también una versión de lanzamiento (la que usará la gente): `flutter run --release --dart-define-from-file=env.json`. **Importante:** en `release` es donde se vería un problema de permisos de internet.
- [ ] Wi‑Fi o datos activos.
- [ ] La clave de Gemini está puesta en Supabase (si no, el escáner dará error).

---

## 1. Primera vez: cuenta y plan

- [ ] El icono de la app es el plato con la hoja, y el nombre bajo el icono es «Cuba Fit».
- [ ] Al abrir, la pantalla de arranque es clara (verde sobre gris claro), sin destello blanco. Repite con el **modo oscuro del teléfono** activado: debe arrancar oscura.
- [ ] Bienvenida → «Empezar» → datos (sexo, edad, altura, peso) → objetivo → plan → crear cuenta.
- [ ] El plan muestra calorías y macros razonables para tus datos.
- [ ] En «Crear cuenta», tocar la palabra **términos** abre los Términos de uso, y **política de privacidad** abre la política. Se vuelve atrás sin perder lo escrito.
- [ ] Sin marcar la casilla de aceptación, «Crear cuenta» no avanza y avisa.
- [ ] Con una contraseña de menos de 8 caracteres avisa.
- [ ] Crear la cuenta entra a la app (o pide confirmar el correo; si lo pide, confirmar y entrar).
- [ ] Cerrar sesión y volver a **iniciar sesión** funciona. «Olvidé mi contraseña» envía el correo.

## 2. Inicio y diario

- [ ] Inicio muestra tu nombre, calorías restantes (= tu meta), macros a cero y agua a cero.
- [ ] Sumar un vaso de agua cambia el contador. Cerrar y reabrir la app: se conserva.
- [ ] Cambiar entre las pestañas Inicio, Diario, Progreso y Perfil no parpadea ni falla.
- [ ] Diario muestra las cuatro comidas: Desayuno, Almuerzo, Merienda y Cena.
- [ ] Añadir una comida a mano desde Buscar (por ejemplo «arroz») la guarda; aparece en Diario y en Inicio, y las calorías restantes bajan.
- [ ] «Crear alimento» propio y volver a encontrarlo en Buscar › «Mis alimentos».
- [ ] Marcar un alimento como favorito y verlo en el filtro «Favoritos».

## 3. Escáner con IA (lo más importante)

Hazlo con buena luz. Anota el tiempo que tarda cada análisis.

**Comida (modo «Comida»)**
- [ ] Permite el permiso de **cámara** cuando lo pida. Si lo niegas, sale un mensaje claro (no se queda en blanco).
- [ ] Foto de un plato real con varios alimentos → pantalla de plato con los alimentos reconocidos, gramos y calorías razonables.
- [ ] Los nombres salen en español y son los correctos (anota los errores).
- [ ] Quitar un ingrediente o cambiar sus gramos actualiza el total.
- [ ] «Añadir a …» lo guarda en el diario con la comida correcta según la hora.
- [ ] Foto de **un solo alimento** (una manzana, un huevo) → pantalla de detalle con calidad.
- [ ] Foto de algo que **no es comida** (una pared) → mensaje «No vimos comida…», sin cerrarse la app.
- [ ] Elegir una foto de la **galería** funciona igual.

**Código de barras (modo «Código»)** — usa un producto real de tu casa
- [ ] Foto del código (que se vean los **números** de debajo) → nombre del producto y valores.
- [ ] Prueba también con una Coca‑Cola (`5449000000996`) o una Nutella (`3017620422003`) si las tienes.
- [ ] Un producto local que no esté en Open Food Facts → mensaje claro de que no se encontró.

**Etiqueta nutricional (modo «Etiqueta»)**
- [ ] Foto de la tabla nutricional de un envase → abre «Crear alimento» con los valores rellenos.
- [ ] Comprobar a ojo que los valores por 100 g coinciden con la etiqueta.

**Historial**
- [ ] Los escaneos aparecen en el historial, y al abrirlos se ven los resultados.

## 4. Carta de restaurante

- [ ] Buscar › «Carta de restaurante» (y «¿Qué ceno?» › carta) abre la pantalla de «Fotografiar la carta».
- [ ] Foto de una carta real (o de una pantalla con un menú) → lista de platos con «Encaja / Con ajustes / Se pasa».
- [ ] «Solo lo que encaja» y «Toda la carta» cambian la lista.
- [ ] «Pedir y registrar» añade el plato elegido al diario.
- [ ] Una foto que no es una carta → mensaje claro.

## 5. Receta casera

- [ ] Buscar › «Receta casera» abre una receta **vacía**.
- [ ] «Escribir receta»: `1 libra de carne molida, 1 cebolla, 2 dientes de ajo, 1/2 taza de salsa de tomate, 2 cucharadas de aceite` → salen los ingredientes con gramos razonables (la libra ≈ 454 g).
- [ ] «Del catálogo» añade un ingrediente.
- [ ] Tocar los gramos de un ingrediente permite corregirlos; el botón rojo lo quita.
- [ ] Cambiar el peso de la «olla terminada» y las raciones cambia los gramos y calorías por ración.
- [ ] «Guardar receta» la deja en Buscar › «Mis alimentos».
- [ ] «Comer 1 ración» la añade al diario con el nombre de la receta.
- [ ] «Añadir ingredientes a la lista de la compra» los suma a la lista (Coach › Lista de la compra).

## 6. Dictar por voz

- [ ] Escáner › «Voz». Permite el permiso de **micrófono** y de reconocimiento de voz.
- [ ] Toca el micrófono y di: «dos huevos revueltos, una tostada integral y un café con leche». Se ve el texto mientras hablas.
- [ ] Al terminar (o al tocar de nuevo) salen los alimentos con cantidades («2 unidades · …»).
- [ ] Tocar un alimento permite cambiar sus gramos.
- [ ] «Añadir a …» los guarda.
- [ ] Probar con acento y comida cubana: «un plato de arroz congrí con ropa vieja y plátanos maduros».
- [ ] Negar el permiso del micrófono → mensaje que te deja **escribir** lo que comiste, y funciona.
- [ ] Sin internet, el dictado puede fallar: anotar qué mensaje sale.

## 7. Medir porción (con fotos)

- [ ] Escáner › «Medir porción». Elegir el tamaño del plato (22 / 26 / 30 cm).
- [ ] «Foto desde arriba» → «Foto de lado» → «Medir porciones».
- [ ] Aparecen alimentos con **cm³ y gramos** sobre la foto y en la lista; la confianza (alta/media/baja) tiene sentido.
- [ ] Comparar los gramos con una **pesa de cocina** si tienes. Anotar la diferencia de cada alimento (se espera que haya error, sobre todo en la altura).
- [ ] «Usar estas porciones» abre el plato con esos gramos; se pueden corregir y guardar.
- [ ] Con una sola foto también funciona.

## 8. Perfil y ajustes

- [ ] **Foto de perfil**: Editar perfil › botón de cámara → elegir de la galería → «Foto actualizada», y aparece en Editar perfil, Perfil e Inicio.
- [ ] Cerrar la app y abrirla: la foto sigue ahí. Iniciar sesión en otro teléfono (o reinstalar): también.
- [ ] Editar nombre, peso, altura: propone metas nuevas y las guarda.
- [ ] Metas diarias: cambiar calorías y comprobar que Inicio se actualiza.
- [ ] Unidades (oz, kJ, libras, pies): cambian los números en todas las pantallas.
- [ ] **Modo oscuro** se aplica en todas las pantallas y se conserva al reabrir.
- [ ] Recordatorios inteligentes: abrir, activar/desactivar, cambiar «No molestar» (elige dos horas).
- [ ] Sección «Legal»: Términos de uso y Política de privacidad se abren y se leen bien (nada cortado).
- [ ] Coach, Racha, Retos, Ayuno y Ánimo abren sin errores.

## 9. Casos incómodos

- [ ] **Sin internet** (modo avión): abrir la app y el diario; escanear → mensaje de «Sin conexión», sin pantalla en blanco ni cierre.
- [ ] Volver a tener internet y repetir: funciona sin reiniciar.
- [ ] **Límite de la IA gratuita**: hacer unos 15 escaneos seguidos. Si aparece «La IA gratuita llegó a su límite…», anotar a partir de cuántos.
- [ ] Rotar el teléfono, minimizar y volver durante un análisis: no se rompe.
- [ ] Texto del sistema muy grande (Ajustes › Accesibilidad): las pantallas siguen siendo usables.
- [ ] Teléfono pequeño y teléfono grande, si tienes los dos.

## 10. Privacidad

- [ ] Los textos legales dicen que las fotos van a Google Gemini: confirmar que esto es lo que quieres comunicar.
- [ ] Revisar en el panel de Supabase (Table editor) que tus datos de prueba están **solo** en tu usuario.

## 11. Eliminar la cuenta (al final, con la cuenta de prueba)

- [ ] Perfil › «Eliminar mi cuenta» → aviso con campo de texto.
- [ ] «Cancelar» no borra nada.
- [ ] Con el campo vacío, «Eliminar» no hace nada.
- [ ] Escribir `ELIMINAR` activa el botón; al pulsarlo, la app vuelve a la bienvenida.
- [ ] Intentar iniciar sesión con esa cuenta: no existe.
- [ ] En Supabase (Authentication › Users) el usuario ya no aparece.

---

## Si algo falla, apunta esto

```
Pantalla:
Qué hice:
Qué pasó:
Qué esperaba:
¿Pasa siempre o a veces?:
Android/iPhone y versión:
Captura o mensaje de error:
```

Para ver el error exacto mientras pruebas, deja la terminal con `flutter run` abierta y copia lo que salga en rojo.
