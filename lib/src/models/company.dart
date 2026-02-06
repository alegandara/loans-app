import 'dart:convert';

Company companyFromJson(String str) => Company.fromJson(json.decode(str));

String companyToJson(Company data) => json.encode(data.toJson());

class Company {
  int? id;
  String? name;
  String? address;
  String? vat;
  String? apiMigo;
  String? apiApp;
  bool? generaFolioSunat; // Controla si se genera folio SUNAT automáticamente
  DateTime? createdAt;
  DateTime? updatedAt;

  Company({
    this.id,
    this.name,
    this.address,
    this.vat,
    this.apiMigo,
    this.apiApp,
    this.generaFolioSunat,
    this.createdAt,
    this.updatedAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: json["id"],
    name: json["name"],
    address: json["address"],
    vat: json["vat"],
    apiMigo: json["api_migo"],
    apiApp: json["api_app"],
    generaFolioSunat: json["genera_folio_sunat"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "address": address,
    "vat": vat,
    "api_migo": apiMigo,
    "api_app": apiApp,
    "genera_folio_sunat": generaFolioSunat,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };

  @override
  String toString() {
    return 'Company(id: $id, name: $name, address: $address, vat: $vat, apiMigo: $apiMigo, apiApp: $apiApp, generaFolioSunat: $generaFolioSunat, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}


