# Prompt para pegar en Claude Code

Copia este texto en Claude Code, desde la carpeta donde descomprimiste el paquete.

---

Quiero construir la app móvil **Bocado** (nutrición con escáner de comida) a partir del diseño que está en esta carpeta.

1. Lee primero `HANDOFF.md`: tiene los tokens de diseño, la lista de las 43 pantallas, los flujos y los datos de ejemplo.
2. Las pantallas están en `pantallas/*.dc.html`. Son la especificación exacta: respeta medidas, colores, sombras neumórficas, radios, tipografías (Outfit + DM Sans) y textos en español. El script al final de cada archivo describe el estado y la lógica de ejemplo.
3. Stack: **React Native con Expo y TypeScript**, navegación con Expo Router (tabs: Inicio, Diario, Progreso, Perfil + botón central de escáner).
4. Empieza por:
   - `theme/` con los tokens de claro y oscuro, y componentes base reutilizables: `NeuCard`, `NeuButton`, `NeuIconButton`, `Segmented`, `Stepper`, `ProgressRing`, `MacroBar`, `NeuSwitch`, `Chip`, `ListRow`, `BottomBar`, `TabBar`.
   - Luego las pantallas en este orden: onboarding (1–7), tabs (8–11), escáner y plato (12–16), búsqueda (17–18), y el resto.
5. Usa datos simulados (mock) iguales a los del diseño; deja interfaces/servicios preparados para conectar después la IA de reconocimiento, la cámara, la base de datos de alimentos y el backend.
6. Imágenes en `imagenes/`.
7. Ve pantalla por pantalla, muéstrame el avance y pregúntame antes de decisiones grandes de arquitectura.
