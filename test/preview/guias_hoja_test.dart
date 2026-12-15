// Dibuja las posturas inicial y final de cada guía en build/previews/Guias*.png
// para revisarlas a ojo.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutricion_app/features/entrenador/figura_ejercicio.dart';
import 'package:nutricion_app/features/entrenador/guia_ejercicio.dart';

void main() {
  testWidgets('hoja de guías', (tester) async {
    final claves = guias.keys.toList();
    const porHoja = 8;
    for (var hoja = 0; hoja * porHoja < claves.length; hoja++) {
      final grupo = claves.skip(hoja * porHoja).take(porHoja).toList();
      final llave = GlobalKey();
      tester.view.physicalSize = const Size(1600, 1400);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        RepaintBoundary(
          key: llave,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              backgroundColor: const Color(0xFFE7EDE8),
              body: GridView.count(
                crossAxisCount: 4,
                childAspectRatio: 1,
                children: [
                  for (final k in grupo)
                    Column(
                      children: [
                        Text(k, style: const TextStyle(fontSize: 18, color: Colors.black)),
                        Expanded(
                          child: Row(
                            children: [
                              for (final avance in [0.0, 1.0])
                                Expanded(
                                  child: CustomPaint(
                                    painter: PintorFigura(
                                      escena: guias[k]!.escena,
                                      avance: avance,
                                      cuerpo: const Color(0xFF223028),
                                      acento: const Color(0xFF2E9E6B),
                                      mueble: const Color(0x33223028),
                                    ),
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final obj = llave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await obj.toImage();
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        final f = File('build/previews/Guias$hoja.png')..createSync(recursive: true);
        f.writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
