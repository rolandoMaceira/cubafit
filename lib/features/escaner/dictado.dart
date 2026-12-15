import 'package:speech_to_text/speech_to_text.dart';

/// Pasa la voz a texto. En la app usa el reconocimiento del propio teléfono
/// (gratis, sin enviar el audio a nuestro servidor); en los tests, uno falso.
abstract interface class Dictado {
  /// Empieza a escuchar. [alTexto] recibe lo entendido hasta ahora y
  /// [alTerminar] avisa cuando deja de escuchar (por silencio o por error).
  /// Devuelve falso si no hay permiso de micrófono o el teléfono no puede
  /// reconocer voz.
  Future<bool> iniciar({required void Function(String texto) alTexto, required void Function() alTerminar});

  Future<void> detener();
}

/// Sin reconocimiento de voz (vistas previas y tests): la pantalla ofrece escribir.
class DictadoNulo implements Dictado {
  @override
  Future<bool> iniciar({required void Function(String texto) alTexto, required void Function() alTerminar}) async =>
      false;

  @override
  Future<void> detener() async {}
}

Dictado sinDictado() => DictadoNulo();

class DictadoDispositivo implements Dictado {
  final _voz = SpeechToText();
  bool _listo = false;
  void Function()? _alTerminar;

  Future<String?> _idioma() async {
    final locales = await _voz.locales();
    final sistema = (await _voz.systemLocale())?.localeId;
    if (sistema != null && sistema.toLowerCase().startsWith('es')) return sistema;
    for (final l in locales) {
      if (l.localeId.toLowerCase().startsWith('es')) return l.localeId;
    }
    return sistema;
  }

  @override
  Future<bool> iniciar({required void Function(String texto) alTexto, required void Function() alTerminar}) async {
    _alTerminar = alTerminar;
    try {
      if (!_listo) {
        _listo = await _voz.initialize(
          onStatus: (s) {
            if (s == 'done' || s == 'notListening') _alTerminar?.call();
          },
          onError: (_) => _alTerminar?.call(),
        );
      }
      if (!_listo) return false;
      await _voz.listen(
        onResult: (r) => alTexto(r.recognizedWords),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          listenMode: ListenMode.dictation,
          localeId: await _idioma(),
          listenFor: const Duration(seconds: 60),
          pauseFor: const Duration(seconds: 4),
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> detener() async {
    try {
      await _voz.stop();
    } catch (_) {
      // Si ya había parado, no hay nada que hacer.
    }
  }
}
