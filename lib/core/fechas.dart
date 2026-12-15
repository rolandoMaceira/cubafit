const _dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
const _meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// «septiembre» (mes de 1 a 12).
String nombreMes(int mes) => _meses[mes - 1];

/// «sep».
String mesCorto(int mes) => _meses[mes - 1].substring(0, 3);

/// «Viernes, 25 de septiembre».
String fechaLarga(DateTime d) => '${_dias[d.weekday - 1]}, ${d.day} de ${_meses[d.month - 1]}';

/// «Jueves 24 sep».
String fechaCorta(DateTime d) => '${_dias[d.weekday - 1]} ${d.day} ${mesCorto(d.month)}';

/// «26 ago».
String diaMes(DateTime d) => '${d.day} ${mesCorto(d.month)}';

/// «21–27 sep» o «29 sep – 5 oct».
String rangoDias(DateTime desde, DateTime hasta) => desde.month == hasta.month
    ? '${desde.day}–${hasta.day} ${mesCorto(hasta.month)}'
    : '${diaMes(desde)} – ${diaMes(hasta)}';

/// «2026-09-28»: clave estable para fechar preferencias que se olvidan al
/// cambiar de semana (retos del coach, lista de la compra).
String claveFecha(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Separador de miles con coma, como en el diseño: 2,000.
String miles(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}
