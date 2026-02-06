import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

/// Servicio para buscar datos fiscales por RUC o DNI según MIGO-DOC.
/// Usa la API del backend: GET vat/lookup/{ruc} o dni/lookup/{dni}.
class FiscalSearchService {
  final String baseApiUrl;
  final GetStorage _storage = GetStorage();

  FiscalSearchService({required this.baseApiUrl});

  String? get _token => _storage.read('_token') as String?;

  /// Indica si el token actual es válido para llamar a la API (no es token local).
  bool get hasValidApiToken {
    final t = _token;
    return t != null && t.isNotEmpty && t != 'local_token';
  }

  /// Construye la URL de búsqueda según el tipo de documento.
  String _buildSearchUrl(String documentNumber, String identificationType) {
    if (identificationType.toUpperCase() == 'RUC' && documentNumber.length == 11) {
      return '$baseApiUrl/vat/lookup/$documentNumber';
    }
    if (identificationType.toUpperCase() == 'DNI' && documentNumber.length == 8) {
      return '$baseApiUrl/dni/lookup/$documentNumber';
    }
    throw ArgumentError(
      'Formato inválido: $identificationType con ${documentNumber.length} dígitos. '
      'RUC debe tener 11 dígitos, DNI 8 dígitos.',
    );
  }

  /// Headers comunes para todas las peticiones a la API.
  Map<String, String> get _headers {
    final t = _token;
    if (t == null || t.isEmpty) {
      throw Exception('Token no disponible');
    }
    return {
      'Authorization': 'Bearer $t',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  /// Busca datos por RUC o DNI. Retorna el Map completo de la respuesta (body parseado).
  /// Lanza si no hay token o si la petición falla.
  Future<Map<String, dynamic>> searchByVat(
    String documentNumber,
    String identificationType,
  ) async {
    if (!hasValidApiToken) {
      throw Exception(
        'Token de autenticación no encontrado o no válido para API. '
        'Realiza login con el backend antes de buscar.',
      );
    }

    final url = _buildSearchUrl(documentNumber, identificationType);
    // Debug: URL usada para la búsqueda
    print('[FiscalSearch] URL usada: $url');
    final response = await http.get(Uri.parse(url), headers: _headers);

    if (response.statusCode == 401) {
      throw Exception(
        'No autorizado. El token pudo haber expirado. Vuelve a iniciar sesión.',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Error al buscar: ${response.statusCode}. ${response.body}',
      );
    }

    if (response.body.isEmpty) {
      throw Exception('Respuesta vacía del servidor');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    return data;
  }

  /// Extrae el Map de datos útiles (dentro de "data") si existe.
  static Map<String, dynamic>? extractData(Map<String, dynamic> response) {
    if (response['success'] != true) return null;
    final data = response['data'];
    if (data is Map) return Map<String, dynamic>.from(data as Map);
    return null;
  }

  /// Obtiene nombre para RUC (razón social).
  static String getRucName(Map<String, dynamic> data) {
    return (data['razon_social'] ??
            data['nombre_o_razon_social'] ??
            data['nombre'] ??
            data['empresa'] ??
            '') as String;
  }

  /// Obtiene dirección para RUC.
  static String getRucAddress(Map<String, dynamic> data) {
    return (data['direccion'] ??
            data['domicilio_fiscal'] ??
            data['direccion_fiscal'] ??
            data['direccion_simple'] ??
            '') as String;
  }

  /// Obtiene nombre para DNI (puede ser nombre completo o nombres + apellidos).
  static String getDniName(Map<String, dynamic> data) {
    final nombre = data['nombre'] ?? data['nombres'] ?? data['nombre_completo'];
    if (nombre != null && nombre.toString().isNotEmpty) return nombre.toString();
    final nombres = data['nombres']?.toString() ?? '';
    final apellidos = data['apellidos']?.toString() ?? '';
    return '$nombres $apellidos'.trim();
  }

  /// Obtiene dirección para DNI.
  static String getDniAddress(Map<String, dynamic> data) {
    return (data['direccion'] ?? data['domicilio'] ?? '') as String;
  }
}
