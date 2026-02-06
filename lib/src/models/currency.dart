class Currency {
  int? id;
  String? codigo;
  String? name;
  String? signo;

  Currency({this.id, this.codigo, this.name, this.signo});

  Currency.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    codigo = json['codigo'];
    name = json['name'];
    signo = json['signo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (id != null) data['id'] = id;
    if (codigo != null) data['codigo'] = codigo;
    if (name != null) data['name'] = name;
    if (signo != null) data['signo'] = signo;
    return data;
  }
}


