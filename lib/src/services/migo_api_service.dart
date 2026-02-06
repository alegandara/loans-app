import 'dart:convert';

import 'package:http/http.dart' as http;

/// Servicio para consultar datos fiscales directamente desde Migo API.
///
/// Endpoints:
/// - POST https://api.migo.pe/api/v1/ruc   { token, ruc }
/// - POST https://api.migo.pe/api/v1/dni   { token, dni }
class MigoApiService {
  static const String _baseUrl = 'https://api.migo.pe/api/v1';

  final String token;

  MigoApiService({required this.token});

  Map<String, String> get _headers => const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

  Future<Map<String, dynamic>> lookupRuc(String ruc) async {
    final url = Uri.parse('$_baseUrl/ruc');
    final res = await http.post(
      url,
      headers: _headers,
      body: json.encode({'token': token, 'ruc': ruc}),
    );

    if (res.statusCode != 200) {
      throw Exception('Migo API error ${res.statusCode}: ${res.body}');
    }

    final body = (res.body.isEmpty ? '{}' : res.body);
    return json.decode(body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> lookupDni(String dni) async {
    final url = Uri.parse('$_baseUrl/dni');
    final res = await http.post(
      url,
      headers: _headers,
      body: json.encode({'token': token, 'dni': dni}),
    );

    if (res.statusCode != 200) {
      throw Exception('Migo API error ${res.statusCode}: ${res.body}');
    }

    final body = (res.body.isEmpty ? '{}' : res.body);
    return json.decode(body) as Map<String, dynamic>;
  }

  static bool isSuccess(Map<String, dynamic> response) => response['success'] == true;

  static String getRucName(Map<String, dynamic> response) =>
      (response['nombre_o_razon_social'] ?? response['nombre'] ?? '').toString();

  static String getRucAddress(Map<String, dynamic> response) =>
      (response['direccion'] ?? response['direccion_simple'] ?? '').toString();

  static String getDniName(Map<String, dynamic> response) => (response['nombre'] ?? '').toString();
}

