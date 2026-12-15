import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/core/unidades.dart';
import 'package:nutricion_app/data/models.dart';
import 'package:nutricion_app/features/notificaciones/avisos.dart';

import 'fakes.dart';

void main() {
  group('Unidades', () {
    test('métrico por defecto', () {
      const u = Unidades.metrico;
      expect(u.comida(182), '182 g');
      expect(u.energia(1905), '1,905 kcal');
      expect(u.peso(78.4), '78.4 kg');
      expect(u.altura(175), '175 cm');
      expect(u.agua(1.25), ('1.25', 'L'));
      expect(u.resumen, 'Gramos · kg');
    });

    test('imperial como en el diseño', () {
      const u = Unidades(onzas: true, kilojulios: true, libras: true, pies: true, onzasLiquidas: true);
      expect(u.comida(182), '6.4 oz');
      expect(u.energia(95), '397 kJ');
      expect(u.peso(78.4), '172.8 lb');
      expect(u.altura(175), '5 ft 9 in');
      expect(u.liquido(250), '8.5 fl oz');
      expect(Unidades.fromJson(u.toJson()), u);
    });
  });

  group('Avisos', () {
    final viernes = DateTime(2026, 9, 25);
    List<Registro> dias(int desde, int hasta, {double kcal = 1800, double proteina = 120}) => [
      for (var d = desde; d <= hasta; d++)
        Registro(
          id: 'd$d',
          alimentoId: 'x',
          nombre: 'x',
          gramos: 300,
          nutrientes: Nutrientes(kcal: kcal, proteina: proteina),
          fecha: DateTime(2026, 9, d, 13),
          comida: Comida.almuerzo,
        ),
    ];

    test('por la noche sin cena y con poca proteína', () {
      final avisos = generarAvisos(
        historial: [...dias(14, 24), ...dias(25, 25, kcal: 1240, proteina: 82)],
        pesos: const [],
        metas: const Metas(),
        ahora: viernes.add(const Duration(hours: 20)),
      );
      expect(avisos.map((a) => a.tipo), containsAll([TipoAviso.cena, TipoAviso.proteina, TipoAviso.racha]));
      final cena = avisos.firstWhere((a) => a.tipo == TipoAviso.cena);
      expect(cena.texto, 'Te quedan 760 kcal para llegar a tu meta de hoy.');
      expect(avisos.firstWhere((a) => a.tipo == TipoAviso.proteina).titulo, 'Vas al 59% de tu proteína');
      expect(avisos.firstWhere((a) => a.tipo == TipoAviso.racha).titulo, '¡12 días seguidos!');
    });

    test('por la mañana todavía no avisa de la cena', () {
      final avisos = generarAvisos(
        historial: dias(25, 25, kcal: 400, proteina: 20),
        pesos: const [],
        metas: const Metas(),
        ahora: viernes.add(const Duration(hours: 9)),
      );
      expect(avisos.where((a) => a.tipo == TipoAviso.cena), isEmpty);
      expect(avisos.where((a) => a.tipo == TipoAviso.proteina), isEmpty);
    });

    test('peso registrado compara con el anterior', () {
      final avisos = generarAvisos(
        historial: const [],
        pesos: [
          RegistroPeso(fecha: DateTime(2026, 9, 21), kg: 78.9),
          RegistroPeso(fecha: DateTime(2026, 9, 24), kg: 78.6),
        ],
        metas: const Metas(),
        ahora: viernes.add(const Duration(hours: 10)),
      );
      final peso = avisos.single;
      expect(peso.titulo, 'Peso registrado: 78.6 kg');
      expect(peso.texto, '0.3 kg menos que el lunes. ¡Sigue así!');
    });

    test('el lunes llega el resumen de la semana anterior', () {
      final lunes = DateTime(2026, 9, 28, 10);
      final avisos = generarAvisos(
        historial: [...dias(21, 24), ...dias(25, 25, kcal: 2400)],
        pesos: const [],
        metas: const Metas(),
        ahora: lunes,
      );
      final resumen = avisos.firstWhere((a) => a.tipo == TipoAviso.resumen);
      expect(resumen.texto, contains('4 de 5 días'));
    });
  });

  test('el falso de auth guarda el correo nuevo', () async {
    final auth = AuthFalso();
    await auth.cambiarCorreo('nuevo@correo.com');
    expect(auth.correoNuevo, 'nuevo@correo.com');
  });
}
