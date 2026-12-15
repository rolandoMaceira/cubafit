import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/data/habitos.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/features/que_ceno/ideas.dart';
import 'package:nutricion_app/features/racha/racha_logica.dart';
import 'package:nutricion_app/features/recordatorios/horarios.dart';
import 'package:nutricion_app/features/retos/retos_catalogo.dart';

import 'fakes.dart';

Registro _r(DateTime f, {Comida comida = Comida.almuerzo, double kcal = 500, String nombre = 'x'}) => Registro(
  id: '${f.toIso8601String()}-${comida.name}-$nombre',
  alimentoId: 'x',
  nombre: nombre,
  gramos: 300,
  nutrientes: Nutrientes(kcal: kcal, proteina: 30),
  fecha: f,
  comida: comida,
);

void main() {
  final viernes = DateTime(2026, 9, 25);

  group('Racha flexible', () {
    // El diseño: del 12 al 24 registrado salvo el 20; hoy (25) sin registro.
    final historial = [
      for (var d = 12; d <= 24; d++)
        if (d != 20) _r(DateTime(2026, 9, d, 13)),
    ];

    test('reproduce el diseño: 12 días y un comodín usado', () {
      final r = RachaFlexible(historial, hoy: viernes);
      expect(r.dias, 12);
      expect(r.estado(DateTime(2026, 9, 20)), EstadoDiaRacha.comodin);
      expect(r.estado(viernes), EstadoDiaRacha.hoy);
      expect(r.comodinesDisponibles, 1);
      expect(r.proximoHito, 14);
    });

    test('sin comodín automático, el hueco corta la racha', () {
      expect(RachaFlexible(historial, hoy: viernes, automatico: false).dias, 4);
    });

    test('dos huecos en el mes gastan los dos comodines', () {
      final dos = historial.where((r) => r.fecha.day != 16).toList();
      final r = RachaFlexible(dos, hoy: viernes);
      expect(r.comodinesDisponibles, 0);
      expect(r.dias, 11);
    });
  });

  group('¿Qué ceno?', () {
    const queda = Nutrientes(kcal: 760, proteina: 58, carb: 70, grasa: 27);

    test('el encaje premia lo que se parece a lo que falta', () {
      expect(encaje(const Nutrientes(kcal: 700, proteina: 55, carb: 65, grasa: 25), queda), greaterThan(85));
      expect(encaje(const Nutrientes(kcal: 1600, proteina: 10, carb: 200, grasa: 80), queda), lessThan(50));
    });

    test('explica por qué', () {
      expect(
        porqueIdea(const Nutrientes(kcal: 408, proteina: 60, carb: 17, grasa: 12), queda),
        'Cubre toda la proteína que te falta; te sobrarían calorías para un postre.',
      );
      expect(
        porqueIdea(const Nutrientes(kcal: 700, proteina: 39, carb: 42, grasa: 20), queda),
        'Te quedarías a 19 g de tu meta de proteína y deja margen de calorías.',
      );
    });

    test('mezcla platos y comidas propias, sin repetir', () {
      final platos = CatalogoFalso().lista;
      final ideas = ideasCena(
        platos: platos,
        historial: [_r(DateTime(2026, 9, 23, 21), comida: Comida.cena, nombre: 'Salmón a la plancha', kcal: 500)],
        queda: queda,
        ahora: viernes.add(const Duration(hours: 19)),
      );
      expect(ideas.first.encaje >= ideas.last.encaje, isTrue);
      expect(ideas.where((i) => i.nombre.toLowerCase() == 'salmón a la plancha'), hasLength(1));
      expect(ideas.firstWhere((i) => i.nombre == 'Salmón a la plancha').meta, 'Como tu cena del miércoles');
    });
  });

  group('Recordatorios', () {
    test('aprende la hora habitual y avisa 30 min después', () {
      final historial = [for (var d = 14; d <= 24; d++) _r(DateTime(2026, 9, d, 21, 5), comida: Comida.cena)];
      final h = HorarioHabitual(historial, hoy: viernes);
      expect(h.entreSemana(Comida.cena), 21 * 60 + 5);
      expect(hhmm(h.aviso(TipoRecordatorio.cena)), '21:35');
      expect(h.explicacion(TipoRecordatorio.cena), 'Sueles cenar a las 21:05');
      // Sin datos, la hora fija.
      expect(hhmm(h.aviso(TipoRecordatorio.desayuno)), '8:00');
    });

    test('la configuración se guarda y se lee', () {
      final c = const ConfigRecordatorios().con(cambiar: TipoRecordatorio.snack).con(inteligente: false);
      final leida = ConfigRecordatorios.fromJson(c.toJson());
      expect(leida.inteligente, isFalse);
      expect(leida.activo(TipoRecordatorio.snack), isTrue);
      expect(leida.cuantosActivos, 5);
    });
  });

  group('Hábitos', () {
    test('ayuno: empezar y terminar', () async {
      var ahora = DateTime(2026, 9, 25, 21);
      final remoto = HabitosFalso();
      final s = HabitosStore(remoto, reloj: () => ahora);
      await s.cargar();
      await s.empezarAyuno(16);
      expect(s.ayunoActivo, isNotNull);
      ahora = ahora.add(const Duration(hours: 16));
      await s.terminarAyuno();
      expect(s.ayunoActivo, isNull);
      expect(remoto.ayunosGuardados.single.duracion(ahora).inHours, 16);
    });

    test('retos: unirse, marcar y completar', () async {
      final s = HabitosStore(HabitosFalso(), reloj: () => viernes);
      await s.cargar();
      await s.unirse('finde');
      await s.marcarHoy('finde', true);
      expect(s.reto('finde')!.marcas, hasLength(1));
      expect(s.reto('finde')!.completado(), isFalse);
      final completo = s.reto('finde')!.conMarca(viernes.add(const Duration(days: 1)), true);
      expect(completo.completado(), isTrue);
    });

    test('insignias con datos reales', () {
      final insignias = calcularInsignias(
        historial: [for (var d = 10; d <= 24; d++) _r(DateTime(2026, 9, d, 13))],
        pesos: [
          RegistroPeso(fecha: DateTime(2026, 8, 1), kg: 84),
          RegistroPeso(fecha: viernes, kg: 78.4),
        ],
        retos: const [],
        vasosHoy: 4,
        hoy: viernes,
      );
      final ganadas = {for (final i in insignias) i.nombre: i.ganada};
      expect(ganadas['Primera semana'], isTrue);
      expect(ganadas['Racha de 10 días'], isTrue);
      expect(ganadas['Racha de 2 semanas'], isTrue);
      expect(ganadas['−5 kg'], isTrue);
      expect(ganadas['Hidratado'], isFalse);
    });
  });
}
