import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ConfigProvider extends GetxController {
  static const String _storageKey = 'backend_url';
  static const String _migoTokenKey = 'migo_api_token';
  static const String _defaultMigoToken = '4OGlq19szdo4qZM1Sfquw3CMWnPo1VGp3jYAJs6KO3oZCOQnQMnyNBIGxk6J';

  final GetStorage _storage = GetStorage();
  RxString backendUrl = ''.obs;
  RxString migoApiToken = ''.obs;
  static const String _defaultBackendUrl = 'https://test-loans.fullapps.us/';
  
  @override
  void onInit() {
    super.onInit();
    _loadBackendUrl();
  }
  
  // Cargar URL del backend desde almacenamiento
  void _loadBackendUrl() {
    final savedUrl = _storage.read(_storageKey);
    if (savedUrl != null && savedUrl.isNotEmpty) {
      backendUrl.value = savedUrl;
      print('🔧 URL del backend cargada: ${backendUrl.value}');
    } else {
      // URL por defecto para nueva instalación
      backendUrl.value = _defaultBackendUrl;
      print('🔧 URL del backend por defecto: ${backendUrl.value}');
    }

    final savedMigoToken = _storage.read(_migoTokenKey);
    if (savedMigoToken != null && savedMigoToken.toString().isNotEmpty) {
      migoApiToken.value = savedMigoToken.toString();
    } else {
      migoApiToken.value = _defaultMigoToken;
    }
  }
  
  // Guardar nueva URL del backend
  Future<void> saveBackendUrl(String newUrl) async {
    // Validar que la URL tenga el formato correcto
    if (!newUrl.startsWith('http://') && !newUrl.startsWith('https://')) {
      newUrl = 'https://$newUrl';
    }
    
    // Asegurar que termine con /
    if (!newUrl.endsWith('/')) {
      newUrl = '$newUrl/';
    }
    
    backendUrl.value = newUrl;
    await _saveBackendUrl(newUrl);
    print('🔧 Nueva URL del backend guardada: $newUrl');
  }
  
  Future<void> saveMigoApiToken(String token) async {
    migoApiToken.value = token.trim();
    await _storage.write(_migoTokenKey, migoApiToken.value);
  }

  // Guardar en almacenamiento
  Future<void> _saveBackendUrl(String url) async {
    await _storage.write(_storageKey, url);
  }
  
  // Obtener URL completa para API - USAR URL DINÁMICA
  String get apiUrl {
    if (backendUrl.value.isEmpty) {
      throw Exception('❌ ERROR: No hay URL del backend configurada. Configure la URL desde la pantalla de configuración.');
    }
    return '${backendUrl.value}api/v1';
  }

  /// URL base para storage (fotos, etc.): https://dominio.com
  String get storageBaseUrl {
    if (backendUrl.value.isEmpty) return '';
    String base = backendUrl.value;
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    base = base.replaceAll(RegExp(r'/api/v1/?$'), '');
    return base;
  }
  
  // Resetear a URL por defecto
  Future<void> resetToDefault() async {
    await saveBackendUrl(_defaultBackendUrl);
  }

  Future<void> clearMigoApiToken() async {
    migoApiToken.value = _defaultMigoToken;
    await _storage.remove(_migoTokenKey);
  }
  
  // Validar si la URL es accesible
  Future<bool> validateUrl(String url) async {
    try {
      // Validar formato básico
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }
      if (!url.endsWith('/')) {
        url = '$url/';
      }
      
      // Aquí podrías hacer una petición de prueba
      // Por ahora solo validamos el formato
      return Uri.tryParse(url) != null;
    } catch (e) {
      return false;
    }
  }
}


