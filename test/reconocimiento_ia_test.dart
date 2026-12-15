// La respuesta de la función `reconocer` (Gemini / Open Food Facts) se
// convierte en un resultado que el escáner ya sabe mostrar.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/features/escaner/escaneo.dart';
import 'package:nutricion_app/features/escaner/servicios_escaner.dart';

void main() {
  test('un plato con varios ingredientes conserva gramos, macros y posición', () {
    final r = resultadoDesdeIA({
      'tipo': 'plato',
      'nombre': 'Arroz con frijoles',
      'confianza': 0.8,
      'ingredientes': [
        {'nombre': 'Arroz blanco', 'categoria': 'CEREAL', 'gramos': 150, 'kcal': 130, 'proteina': 2.7, 'carb': 28, 'grasa': 0.3, 'x': 0.3, 'y': 0.6},
        {'nombre': 'Frijoles negros', 'categoria': 'LEGUMBRE', 'gramos': 100, 'kcal': 132, 'proteina': 8.9, 'carb': 24, 'grasa': 0.5},
      ],
    });
    expect(r.tipo, TipoEscaneo.plato);
    expect(r.simulado, isFalse);
    expect(r.ingredientes, hasLength(2));
    expect(r.ingredientes.first.posicion, isNotNull);
    expect(r.ingredientes.last.posicion, isNull);
    expect(r.total.kcal, closeTo(130 * 1.5 + 132, 0.01));
  });

  test('un código de barras trae su calidad Nutri-Score', () {
    final r = resultadoDesdeIA({
      'tipo': 'codigo',
      'nombre': 'Yogur · Marca',
      'calidad': {'puntuacion': 8.3, 'titulo': 'muy buena', 'detalle': 'Nutri-Score B'},
      'ingredientes': [
        {'nombre': 'Yogur', 'categoria': 'OTRO', 'gramos': 125, 'kcal': 60, 'proteina': 4, 'carb': 5, 'grasa': 2},
      ],
    });
    expect(r.tipo, TipoEscaneo.codigo);
    expect(r.calidad!.titulo, 'muy buena');
  });

  test('sin ingredientes se avisa en vez de mostrar un resultado vacío', () {
    expect(
      () => resultadoDesdeIA({'tipo': 'plato', 'nombre': 'Nada', 'ingredientes': <Object>[]}),
      throwsA(isA<ReconocimientoFallo>()),
    );
  });

  test('un plato de la carta se lee del JSON y tolera valores que faltan', () {
    final p = PlatoCarta.fromJson({'nombre': 'Flan de leche', 'kcal': 300, 'proteina': 7});
    expect(p.nombre, 'Flan de leche');
    expect((p.kcal, p.proteina, p.carb, p.grasa), (300.0, 7.0, 0.0, 0.0));
  });

  test('el reconocimiento simulado devuelve la carta de ejemplo', () async {
    final platos = await const ReconocimientoSimulado(espera: Duration.zero).leerCarta(Uint8List(0));
    expect(platos, cartaEjemplo);
  });
}
