import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/features/coach/ajuste_metas_logica.dart';
import 'package:nutricion_app/features/coach/coach_logica.dart';
import 'package:nutricion_app/features/coach/lista_compra_logica.dart';
import 'package:nutricion_app/features/onboarding/plan.dart';

Registro _r(
  String id, {
  required DateTime fecha,
  double kcal = 1800,
  double proteina = 0,
  Comida comida = Comida.almuerzo,
  String alimentoId = 'x',
  double gramos = 300,
}) => Registro(
  id: id,
  alimentoId: alimentoId,
  nombre: alimentoId,
  gramos: gramos,
  nutrientes: Nutrientes(kcal: kcal, proteina: proteina),
  fecha: fecha,
  comida: comida,
);

void main() {
  group('calcularCoach', () {
    const metas = Metas();

    test('detecta que el fin de semana come más', () {
      // Lunes 14 a domingo 20 de septiembre; entre semana 1,800 kcal,
      // el fin de semana 2,300 kcal (500 más).
      final historial = [
        for (var d = 14; d <= 18; d++) _r('e$d', fecha: DateTime(2026, 9, d, 13)),
        for (final d in [19, 20]) _r('f$d', fecha: DateTime(2026, 9, d, 13), kcal: 2300),
      ];
      final coach = calcularCoach(
        historial: historial,
        pesos: const [],
        metas: metas,
        hoy: DateTime(2026, 9, 20),
        nombre: 'Rolando',
        objetivo: Objetivo.perder,
      );

      expect(coach.insights, hasLength(1));
      expect(coach.insights.single.tipo, TipoInsight.findeCalorias);
      expect(coach.insights.single.titulo, 'Los fines de semana comes ~500 kcal más');
      expect(coach.insights.single.accionTexto, 'Planificar la cena del sábado');
      expect(coach.retos.map((r) => r.id), ['finde', 'verdura_cena', 'agua']);
      // 5 de los 7 días (lunes a viernes) quedaron dentro de la meta de 2,000.
      expect(coach.puntuacion, 7);
      expect(coach.saludo, '¡Buena semana, Rolando!');
    });

    test('detecta que la proteína mejoró respecto a la semana anterior', () {
      final historial = [
        for (var d = 7; d <= 13; d++) _r('p$d', fecha: DateTime(2026, 9, d, 13), kcal: 1900, proteina: 100),
        _r('actual', fecha: DateTime(2026, 9, 14, 13), kcal: 1900, proteina: 115),
      ];
      final coach = calcularCoach(
        historial: historial,
        pesos: const [],
        metas: metas,
        hoy: DateTime(2026, 9, 15),
        nombre: 'Rolando',
        objetivo: Objetivo.mantener,
      );

      expect(coach.insights, hasLength(1));
      final i = coach.insights.single;
      expect(i.tipo, TipoInsight.proteinaMejora);
      expect(i.titulo, 'Tu proteína subió: 115 g de media');
      expect(i.cuerpo, contains('15 g más que la semana pasada'));
      expect(i.cuerpo, contains('82 % de tu meta'));
      expect(i.accionTexto, isNull);
    });

    test('detecta cenas tardías', () {
      final historial = [
        _r('normal', fecha: DateTime(2026, 9, 14, 19), comida: Comida.cena),
        _r('tarde1', fecha: DateTime(2026, 9, 16, 22, 30), comida: Comida.cena),
        _r('tarde2', fecha: DateTime(2026, 9, 17, 22, 15), comida: Comida.cena),
      ];
      final coach = calcularCoach(
        historial: historial,
        pesos: const [],
        metas: metas,
        hoy: DateTime(2026, 9, 18),
        nombre: '',
        objetivo: Objetivo.mantener,
      );

      expect(coach.insights, hasLength(1));
      expect(coach.insights.single.tipo, TipoInsight.cenaTarde);
      expect(coach.insights.single.titulo, 'Cenaste tarde 2 días');
      expect(coach.retos.map((r) => r.id), ['cena_tarde', 'verdura_cena', 'agua']);
    });

    test('detecta el peso estancado y no cuando el objetivo es mantener', () {
      final pesos = [
        RegistroPeso(fecha: DateTime(2026, 9, 4), kg: 78.6),
        RegistroPeso(fecha: DateTime(2026, 9, 14), kg: 78.5),
        RegistroPeso(fecha: DateTime(2026, 9, 25), kg: 78.4),
      ];
      final conPlateau = calcularCoach(
        historial: const [],
        pesos: pesos,
        metas: metas,
        hoy: DateTime(2026, 9, 25),
        nombre: '',
        objetivo: Objetivo.perder,
      );
      expect(conPlateau.insights, hasLength(1));
      final i = conPlateau.insights.single;
      expect(i.tipo, TipoInsight.pesoEstancado);
      expect(i.titulo, 'Tu peso lleva 3 semanas casi igual');
      expect(i.cuerpo, contains('bajado solo 0.2 kg'));
      expect(i.accionTexto, 'Revisar ajuste de metas');
      expect(conPlateau.saludo, 'Semana irregular');
      expect(conPlateau.resumen, 'Registra tus comidas para que tu coach pueda seguir tu semana.');

      final manteniendo = calcularCoach(
        historial: const [],
        pesos: pesos,
        metas: metas,
        hoy: DateTime(2026, 9, 25),
        nombre: '',
        objetivo: Objetivo.mantener,
      );
      expect(manteniendo.insights.single.tipo, TipoInsight.buenaSemana);
    });

    test('sin patrones destacables cae en un consejo genérico con datos reales', () {
      final historial = [for (var d = 14; d <= 16; d++) _r('n$d', fecha: DateTime(2026, 9, d, 13), kcal: 1900)];
      final coach = calcularCoach(
        historial: historial,
        pesos: const [],
        metas: metas,
        hoy: DateTime(2026, 9, 16),
        nombre: '',
        objetivo: Objetivo.mantener,
      );
      expect(coach.insights, hasLength(1));
      expect(coach.insights.single.tipo, TipoInsight.buenaSemana);
      expect(coach.insights.single.titulo, '3 de 3 días en tu meta');
    });
  });

  group('opcionesAjuste', () {
    test('baja 150 kcal repartiendo el recorte entre carbos y grasas', () {
      const actuales = Metas(kcal: 2000, proteina: 140, carb: 220, grasa: 65);
      final opciones = opcionesAjuste(actuales);
      expect(opciones, hasLength(3));

      final recorte = opciones[0];
      expect(recorte.recomendada, isTrue);
      expect(recorte.titulo, 'Bajar 150 kcal al día');
      expect(recorte.metas.kcal, 1850);
      expect(recorte.metas.proteina, 140, reason: 'la proteína no cambia');
      expect(recorte.metas.carb, 195);
      expect(recorte.metas.grasa, 55);

      expect(opciones[1].titulo, 'Moverte un poco más');
      expect(opciones[1].metas.kcal, actuales.kcal);
      expect(opciones[2].titulo, 'Esperar 2 semanas más');
      expect(opciones[2].metas.kcal, actuales.kcal);
    });

    test('nunca baja de 1,500 kcal', () {
      const actuales = Metas(kcal: 1500, proteina: 120, carb: 150, grasa: 40);
      final opciones = opcionesAjuste(actuales);
      expect(opciones[0].titulo, 'Mantener tus metas');
      expect(opciones[0].metas.kcal, 1500);
    });
  });

  group('listaDeCompra', () {
    test('agrupa por categoría lo que se repite al menos 2 días', () {
      Registro reg(String id, int dia, String alimentoId, Comida comida, double gramos) =>
          _r(id, fecha: DateTime(2026, 9, dia, 13), comida: comida, alimentoId: alimentoId, gramos: gramos);

      final historial = [
        reg('a', 13, 'pollo', Comida.cena, 300),
        reg('b', 17, 'pollo', Comida.cena, 300),
        reg('c', 20, 'pollo', Comida.cena, 300),
        reg('d', 14, 'salmon', Comida.cena, 400),
        reg('e', 21, 'salmon', Comida.cena, 500),
        reg('f', 15, 'manzana', Comida.desayuno, 200),
        reg('g', 22, 'manzana', Comida.desayuno, 200),
        reg('h', 16, 'brocoli', Comida.cena, 150), // Un solo día: no cuenta.
      ];
      final categorias = {'pollo': 'Carnes', 'salmon': 'Pescados', 'manzana': 'Frutas', 'brocoli': 'Vegetales'};

      final grupos = listaDeCompra(historial: historial, categoriaPorAlimento: categorias, hoy: DateTime(2026, 9, 25));

      expect(grupos.map((g) => g.titulo), ['Proteínas', 'Frutas y verduras']);
      final proteinas = grupos.first.articulos;
      expect(proteinas.map((a) => a.id), ['pollo', 'salmon'], reason: 'pollo tiene un día más y va primero');
      expect(proteinas[0].cantidad, '900 g');
      expect(proteinas[0].uso, '3 cenas');
      expect(proteinas[1].cantidad, '900 g');
      expect(proteinas[1].uso, '2 cenas');

      final frutas = grupos[1].articulos;
      expect(frutas.single.id, 'manzana');
      expect(frutas.single.uso, '2 desayunos');
      expect(frutas.single.cantidad, '400 g');
    });

    test('sin historial repetido no hay nada que comprar', () {
      final historial = [_r('a', fecha: DateTime(2026, 9, 20), alimentoId: 'pollo')];
      final grupos = listaDeCompra(
        historial: historial,
        categoriaPorAlimento: const {'pollo': 'Carnes'},
        hoy: DateTime(2026, 9, 25),
      );
      expect(grupos, isEmpty);
    });
  });
}
