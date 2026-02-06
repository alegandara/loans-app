import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../providers/config_provider.dart';

class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  final ConfigProvider configProvider = Get.find<ConfigProvider>();
  final TextEditingController _urlController = TextEditingController();
  bool _isLoading = false;
  final TextEditingController _migoTokenController = TextEditingController();
  bool _isSavingToken = false;

  @override
  void initState() {
    super.initState();
    _urlController.text = configProvider.backendUrl.value;
    _migoTokenController.text = configProvider.migoApiToken.value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configuración del Backend',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Configura la URL del servidor backend que utilizará la aplicación.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            
            // URL actual
            Obx(() => Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'URL Actual:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      configProvider.backendUrl.value,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'API URL: ${configProvider.apiUrl}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            )),
            
            const SizedBox(height: 24),
            
            // Campo para nueva URL
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'Nueva URL del Backend',
                hintText: 'https://tu-servidor.com/',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
                helperText: 'Ingresa la URL completa del servidor (incluyendo https://)',
              ),
              keyboardType: TextInputType.url,
            ),
            
            const SizedBox(height: 16),
            
            // Botones
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveUrl,
                    icon: _isLoading 
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                    label: Text(_isLoading ? 'Guardando...' : 'Guardar URL'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _resetToDefault,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Restaurar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),

            // Token Migo API
            Obx(() => Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Migo API Token:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      configProvider.migoApiToken.value.isEmpty
                          ? '(sin token)'
                          : 'Token guardado (${configProvider.migoApiToken.value.length} chars)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _migoTokenController,
                      decoration: const InputDecoration(
                        labelText: 'Token Migo API',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.vpn_key),
                        helperText: 'Se guarda localmente en el dispositivo',
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isSavingToken ? null : _saveMigoToken,
                            icon: _isSavingToken
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.save),
                            label: Text(_isSavingToken ? 'Guardando...' : 'Guardar Token'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueGrey,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: _isSavingToken
                              ? null
                              : () async {
                                  await configProvider.clearMigoApiToken();
                                  _migoTokenController.clear();
                                  setState(() {});
                                },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Borrar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )),
            
            const SizedBox(height: 24),
            
            // Información adicional
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        const Text(
                          'Información',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• La URL debe incluir el protocolo (https://)\n'
                      '• Los cambios se aplicarán inmediatamente\n'
                      '• La configuración se guarda localmente',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveUrl() async {
    final newUrl = _urlController.text.trim();
    
    if (newUrl.isEmpty) {
      Get.snackbar(
        'Error',
        'Por favor ingresa una URL válida',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Validar URL
      final isValid = await configProvider.validateUrl(newUrl);
      if (!isValid) {
        Get.snackbar(
          'Error',
          'La URL ingresada no es válida',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      // Guardar nueva URL
      await configProvider.saveBackendUrl(newUrl);
      
      Get.snackbar(
        'Éxito',
        'URL del backend actualizada correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
      // Actualizar el campo de texto
      _urlController.text = configProvider.backendUrl.value;
      
    } catch (e) {
      Get.snackbar(
        'Error',
        'No se pudo guardar la URL: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resetToDefault() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await configProvider.resetToDefault();
      _urlController.text = configProvider.backendUrl.value;
      
      Get.snackbar(
        'Éxito',
        'URL restaurada al valor por defecto',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'No se pudo restaurar la URL: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveMigoToken() async {
    final token = _migoTokenController.text.trim();

    setState(() {
      _isSavingToken = true;
    });

    try {
      await configProvider.saveMigoApiToken(token);
      Get.snackbar(
        'Éxito',
        'Token de Migo guardado correctamente',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'No se pudo guardar el token: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() {
        _isSavingToken = false;
      });
    }
  }
}


