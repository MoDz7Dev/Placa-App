import 'package:intl/intl.dart';

/// Formatea un monto en Bolivianos, p. ej. "Bs 1.234,50".
String formatBs(num monto) =>
    'Bs ${NumberFormat('#,##0.00', 'es').format(monto)}';

/// Formatea una fecha como "dd/MM/yyyy".
String formatFecha(DateTime fecha) => DateFormat('dd/MM/yyyy').format(fecha);
