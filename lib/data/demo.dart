import '../features/diario/diario_screen.dart';
import '../features/inicio/inicio_screen.dart';
import '../features/perfil/perfil_screen.dart';
import '../features/progreso/progreso_screen.dart';
import 'models.dart';

/// Datos de muestra del diseño (HANDOFF.md §3). Sirven para las vistas
/// previas y mientras no esté conectado el backend.
abstract final class Demo {
  static const avatar = 'assets/images/avatar.jpg';

  static final inicio = InicioData(
    nombre: 'Rolando',
    fecha: DateTime(2026, 9, 25),
    avatar: avatar,
    metaKcal: 2000,
    kcal: 1240,
    gramos: 974,
    proteina: 82,
    carb: 150,
    grasa: 38,
    metaProteina: 140,
    metaCarb: 220,
    metaGrasa: 65,
    vasosAgua: 5,
    metaAguaL: 2.5,
    ayuno: 'Ventana abierta · quedan 2 h 15',
    cenaRegistrada: false,
    comidas: const [
      ComidaResumen(
        titulo: 'Desayuno',
        detalle: 'Avena con plátano',
        gramos: 320,
        kcal: 420,
        imagen: 'assets/images/avena.jpg',
      ),
      ComidaResumen(
        titulo: 'Almuerzo',
        detalle: 'Pollo, arroz y ensalada',
        gramos: 465,
        kcal: 610,
        imagen: 'assets/images/pollo-arroz.jpg',
      ),
    ],
  );

  static const metas = Metas(kcal: 2000, proteina: 140, carb: 220, grasa: 65);

  static final diario = DiarioData(
    semana: [for (var d = 21; d <= 27; d++) DateTime(2026, 9, d)],
    seleccionado: DateTime(2026, 9, 25),
    hoy: DateTime(2026, 9, 25),
    total: const Nutrientes(kcal: 1240, proteina: 82, carb: 150, grasa: 38),
    gramos: 974,
    metaKcal: 2000,
    vasos: 5,
    metaAguaL: 2.5,
    secciones: const [
      SeccionDiario(
        comida: Comida.desayuno,
        imagen: 'assets/images/avena.jpg',
        items: [
          ItemDiario(nombre: 'Avena en hojuelas', gramos: 60, kcal: 230),
          ItemDiario(nombre: 'Plátano', gramos: 120, kcal: 107),
          ItemDiario(nombre: 'Leche semidesnatada', gramos: 140, kcal: 83),
        ],
      ),
      SeccionDiario(
        comida: Comida.almuerzo,
        imagen: 'assets/images/pollo-arroz.jpg',
        items: [
          ItemDiario(nombre: 'Pechuga de pollo', gramos: 150, kcal: 248),
          ItemDiario(nombre: 'Arroz blanco cocido', gramos: 180, kcal: 234),
          ItemDiario(nombre: 'Ensalada con aceite de oliva', gramos: 135, kcal: 128),
        ],
      ),
      SeccionDiario(
        comida: Comida.merienda,
        items: [
          ItemDiario(nombre: 'Yogur griego natural', gramos: 170, kcal: 100),
          ItemDiario(nombre: 'Almendras', gramos: 19, kcal: 110),
        ],
      ),
      SeccionDiario(comida: Comida.cena, items: []),
    ],
  );

  static final progreso = ProgresoData(
    rango: RangoProgreso.semana,
    tituloCalorias: 'Calorías · 21–27 sep',
    mediaKcal: 1905,
    metas: metas,
    barras: const [
      BarraKcal(etiqueta: 'L', kcal: 1850),
      BarraKcal(etiqueta: 'M', kcal: 2100),
      BarraKcal(etiqueta: 'X', kcal: 1720),
      BarraKcal(etiqueta: 'J', kcal: 1950),
      BarraKcal(etiqueta: 'V', kcal: 1240, actual: true),
      BarraKcal(etiqueta: 'S', kcal: 0),
      BarraKcal(etiqueta: 'D', kcal: 0),
    ],
    racha: 12,
    enMeta: 4,
    conRegistro: 5,
    bajarPeso: true,
    coach: (titulo: 'Tu coach semanal · 8/10', texto: '4 consejos nuevos para la próxima semana'),
    peso: PesoResumen(
      actualKg: 78.4,
      cambioKg: -1.6,
      inicio: '80.0 kg · 26 ago',
      // Los puntos del SVG del diseño (y = 14 … 62) pasados a kilos.
      puntos: [
        for (final y in [14, 18, 16, 26, 30, 34, 40, 44, 52, 56, 62]) 80 - (y - 14) / 48 * 1.6,
      ],
    ),
    mediaMacros: const Nutrientes(proteina: 128, carb: 205, grasa: 61),
  );

  static const perfil = PerfilData(
    nombre: 'Rolando',
    objetivo: 'perder grasa',
    pesoKg: 78.4,
    pesoMetaKg: 74.0,
    alturaCm: 175,
    metas: metas,
    recordatorios: true,
    oscuro: false,
    recordatoriosActivos: 4,
    avatar: avatar,
  );
}
