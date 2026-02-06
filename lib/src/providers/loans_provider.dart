import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/loan.dart';
import '../models/loan_detail.dart';
import '../models/response_api.dart';
import 'config_provider.dart';

class LoansProvider extends GetConnect {
  String get url {
    final configProvider = Get.find<ConfigProvider>();
    return configProvider.apiUrl;
  }

  String? _token;

  void _initializeToken() {
    _token = GetStorage().read('_token');
  }

  // Get all loans with filters and pagination
  Future<List<Loan>> getAll(Map<String, dynamic>? params) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      String queryString = '';
      if (params != null && params.isNotEmpty) {
        final queryParams = <String, String>{};
        params.forEach((key, value) {
          if (value != null && value.toString().isNotEmpty) {
            queryParams[key] = value.toString();
          }
        });
        if (queryParams.isNotEmpty) {
          queryString = '?${Uri(queryParameters: queryParams).query}';
        }
      }

      Response response = await get(
        '$url/loans$queryString',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        List dataList = [];
        
        if (response.body is Map) {
          // Verificar si tiene la estructura de paginación
          if (response.body['data'] != null && response.body['data'] is Map) {
            Map<String, dynamic> paginationData = response.body['data'];
            if (paginationData['data'] != null) {
              dataList = paginationData['data'];
            }
          } else if (response.body['data'] != null && response.body['data'] is List) {
            // Estructura simple sin paginación
            dataList = response.body['data'];
          } else if (response.body['loans'] != null) {
            dataList = response.body['loans'];
          }
        } else if (response.body is List) {
          dataList = response.body;
        }

        return dataList.map((e) => Loan.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener préstamos: $e');
      return [];
    }
  }

  // Get single loan by ID
  Future<Loan?> getLoanById(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      Response response = await get(
        '$url/loans/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null) {
          return Loan.fromJson(response.body['data']);
        }
      }
      return null;
    } catch (e) {
      print('Error al obtener préstamo: $e');
      return null;
    }
  }

  // Create new loan
  Future<ResponseApi> createLoan(Loan loan) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await post(
        '$url/loans',
        jsonEncode(loan.toRequestJson()),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  // Update loan
  Future<ResponseApi> updateLoan(int id, Loan loan) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await put(
        '$url/loans/$id',
        jsonEncode(loan.toRequestJson()),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  /// Update parcial del préstamo (status, payments/balance, etc.)
  Future<ResponseApi> updateLoanFields(int id, Map<String, dynamic> fields) async {
    _initializeToken();

    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await put(
        '$url/loans/$id',
        jsonEncode(fields),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  // Delete loan
  Future<ResponseApi> deleteLoan(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await delete(
        '$url/loans/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  // Get loans statistics
  Future<Map<String, dynamic>?> getLoansStatistics(Map<String, dynamic>? params) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return null;
    }

    try {
      String queryString = '';
      if (params != null && params.isNotEmpty) {
        final queryParams = <String, String>{};
        params.forEach((key, value) {
          if (value != null && value.toString().isNotEmpty) {
            queryParams[key] = value.toString();
          }
        });
        if (queryParams.isNotEmpty) {
          queryString = '?${Uri(queryParameters: queryParams).query}';
        }
      }

      Response response = await get(
        '$url/loans/statistics$queryString',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        if (response.body['data'] != null) {
          return response.body['data'] as Map<String, dynamic>;
        }
      }
      return null;
    } catch (e) {
      print('Error al obtener estadísticas: $e');
      return null;
    }
  }

  // Loan Details methods
  Future<List<LoanDetail>> getLoanDetailsByLoan(int loanId) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return [];
    }

    try {
      Response response = await get(
        '$url/loans-details/by-loan/$loanId',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200 && response.body != null) {
        List dataList = [];
        
        if (response.body['data'] != null) {
          if (response.body['data'] is List) {
            dataList = response.body['data'];
          }
        }

        return dataList.map((e) => LoanDetail.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener detalles del préstamo: $e');
      return [];
    }
  }

  Future<ResponseApi> createLoanDetail(LoanDetail detail) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await post(
        '$url/loans-details',
        jsonEncode(detail.toRequestJson()),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  Future<ResponseApi> updateLoanDetail(int id, LoanDetail detail) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await put(
        '$url/loans-details/$id',
        jsonEncode(detail.toRequestJson()),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }

  Future<ResponseApi> deleteLoanDetail(int id) async {
    _initializeToken();
    
    if (_token == null || _token!.isEmpty) {
      return ResponseApi(success: false, message: 'Token no disponible');
    }

    try {
      Response response = await delete(
        '$url/loans-details/$id',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.body == null) {
        return ResponseApi(success: false, message: 'No se recibió respuesta del servidor');
      }

      return ResponseApi.fromJson(response.body);
    } catch (e) {
      return ResponseApi(success: false, message: 'Error: $e');
    }
  }
}
