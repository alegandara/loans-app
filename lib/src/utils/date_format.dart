import 'package:intl/intl.dart';

/// Formato de fecha para mostrar al usuario: DD-MM-AAAA
const String kDateFormatDisplay = 'dd-MM-yyyy';

/// Formato de fecha para API: AAAA-MM-DD
const String kDateFormatApi = 'yyyy-MM-dd';

/// Formatea una fecha para mostrar al usuario (DD-MM-AAAA).
String formatDateDisplay(DateTime d) => DateFormat(kDateFormatDisplay).format(d);

/// Formatea una fecha para enviar a la API (AAAA-MM-DD).
String formatDateForApi(DateTime d) => DateFormat(kDateFormatApi).format(d);

/// Parsea un string de fecha (dd-MM-yyyy o yyyy-MM-dd) a DateTime.
DateTime? parseDate(String? s) {
  if (s == null || s.trim().isEmpty) return null;
  final t = s.trim();
  try {
    return DateFormat(kDateFormatDisplay).parse(t);
  } catch (_) {
    try {
      return DateTime.parse(t.split(' ').first);
    } catch (_) {
      return null;
    }
  }
}

/// Convierte un string de fecha (dd-MM-yyyy o yyyy-MM-dd) a formato API (yyyy-MM-dd).
String toApiDate(String? s) {
  final d = parseDate(s);
  if (d == null) return s ?? '';
  return formatDateForApi(d);
}
