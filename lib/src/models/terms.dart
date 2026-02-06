class Terms {
  int? id;
  String? name;
  String? codigo; // Código alfanumérico de 3 caracteres
  int? daysToPay;

  Terms({
    this.id,
    this.name,
    this.codigo,
    this.daysToPay,
  });

  Terms.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    codigo = json['codigo'];
    // El backend devuelve 'days' según API.md
    daysToPay = json['days'] ?? json['days_to_pay']; // Compatibilidad con ambos formatos
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'codigo': codigo,
      'days': daysToPay, // El backend espera 'days' según API.md
    };
  }

  /// Valida que el código sea alfanumérico de exactamente 3 caracteres
  bool isValidCodigo() {
    if (codigo == null || codigo!.isEmpty) return false;
    return RegExp(r'^[A-Za-z0-9]{3}$').hasMatch(codigo!);
  }

  /// Valida y establece el código con validación
  bool setCodigo(String? newCodigo) {
    if (newCodigo == null || newCodigo.isEmpty) {
      codigo = null;
      return true;
    }
    
    if (RegExp(r'^[A-Za-z0-9]{3}$').hasMatch(newCodigo)) {
      codigo = newCodigo.toUpperCase(); // Convertir a mayúsculas para consistencia
      return true;
    }
    return false;
  }

  @override
  String toString() {
    return 'Terms(id: $id, name: $name, codigo: $codigo, daysToPay: $daysToPay)';
  }
}


