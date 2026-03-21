import 'dart:convert';
import 'customer.dart';
import 'terms.dart';
import 'tax.dart';
import 'group.dart';
import 'period.dart';

Loan loanFromJson(String str) => Loan.fromJson(json.decode(str));

String loanToJson(Loan data) => json.encode(data.toJson());

class Loan {
  int? id;
  int? clientId;
  int? termId;
  int? taxId;
  int? groupId;
  int? periodId;
  int? userId;
  int? quotas;
  /// Cuotas pendientes por pagar (solo lectura, API: `quotas_restantes`).
  int? quotasRestantes;
  String? date;
  String? dateInit;
  String? dateFinal;
  String? status;
  double? percent;
  double? loanAmount;
  double? taxAmount;
  double? totalAmount;
  double? payAmount;
  double? profilAmount;
  double? eachPayAmount;
  double? payments;
  double? balance;
  DateTime? createdAt;
  DateTime? updatedAt;
  
  // Relaciones
  Customer? client;
  Terms? term;
  Tax? tax;
  Group? group;
  Period? period;

  Loan({
    this.id,
    this.clientId,
    this.termId,
    this.taxId,
    this.groupId,
    this.periodId,
    this.userId,
    this.quotas,
    this.quotasRestantes,
    this.date,
    this.dateInit,
    this.dateFinal,
    this.status,
    this.percent,
    this.loanAmount,
    this.taxAmount,
    this.totalAmount,
    this.payAmount,
    this.profilAmount,
    this.eachPayAmount,
    this.payments,
    this.balance,
    this.createdAt,
    this.updatedAt,
    this.client,
    this.term,
    this.tax,
    this.group,
    this.period,
  });

  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    final s = v.toString().trim().replaceAll(',', '.');
    return double.tryParse(s);
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString().trim());
  }

  factory Loan.fromJson(Map<String, dynamic> json) => Loan(
    id: json["id"],
    clientId: _parseInt(json["client_id"] ?? json["clientId"]),
    termId: _parseInt(json["term_id"] ?? json["termId"]),
    taxId: _parseInt(json["tax_id"] ?? json["taxId"]),
    groupId: _parseInt(json["group_id"] ?? json["groupId"]),
    periodId: _parseInt(json["period_id"] ?? json["periodId"]),
    userId: _parseInt(json["user_id"] ?? json["userId"]),
    quotas: _parseInt(json["quotas"]),
    quotasRestantes: _parseInt(json["quotas_restantes"] ?? json["quotasRestantes"]),
    date: json["date"],
    dateInit: json["date_init"] ?? json["dateInit"],
    dateFinal: json["date_final"] ?? json["dateFinal"],
    status: json["status"],
    percent: _parseDouble(json["percent"]),
    loanAmount: _parseDouble(json["loan_amount"] ?? json["loanAmount"]),
    taxAmount: _parseDouble(json["tax_amount"] ?? json["taxAmount"]),
    totalAmount: _parseDouble(json["total_amount"] ?? json["totalAmount"]),
    payAmount: _parseDouble(json["pay_amount"] ?? json["payAmount"]),
    profilAmount: _parseDouble(json["profil_amount"] ?? json["profilAmount"]),
    eachPayAmount: _parseDouble(json["each_pay_amount"] ?? json["eachPayAmount"]),
    payments: _parseDouble(json["payments"]),
    balance: _parseDouble(json["balance"]),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    client: json["client"] != null ? Customer.fromJson(json["client"] is Map ? json["client"] : {}) : null,
    term: json["term"] != null ? Terms.fromJson(json["term"] is Map ? json["term"] : {}) : null,
    tax: json["tax"] != null ? Tax.fromJson(json["tax"] is Map ? json["tax"] : {}) : null,
    group: json["group"] != null ? Group.fromJson(json["group"] is Map ? json["group"] : {}) : null,
    period: json["period"] != null ? Period.fromJson(json["period"] is Map ? json["period"] : {}) : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "client_id": clientId,
    "term_id": termId,
    "tax_id": taxId,
    "group_id": groupId,
    "period_id": periodId,
    "user_id": userId,
    "quotas": quotas,
    "quotas_restantes": quotasRestantes,
    "date": date,
    "date_init": dateInit,
    "date_final": dateFinal,
    "status": status,
    "percent": percent,
    "loan_amount": loanAmount,
    "tax_amount": taxAmount,
    "total_amount": totalAmount,
    "pay_amount": payAmount,
    "profil_amount": profilAmount,
    "each_pay_amount": eachPayAmount,
    "payments": payments,
    "balance": balance,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };

  /// JSON para requests (POST/PUT) según `CRUD-PRESTAMOS.ms`.
  /// Evita enviar `id`, `created_at`, `updated_at` y otros campos solo-lectura.
  Map<String, dynamic> toRequestJson() => {
        if (clientId != null) "client_id": clientId,
        if (termId != null) "term_id": termId,
        if (taxId != null) "tax_id": taxId,
        if (groupId != null) "group_id": groupId,
        if (periodId != null) "period_id": periodId,
        if (quotas != null) "quotas": quotas,
        if (date != null) "date": date,
        if (dateInit != null) "date_init": dateInit,
        if (dateFinal != null) "date_final": dateFinal,
        if (status != null) "status": status,
        if (percent != null) "percent": percent,
        if (loanAmount != null) "loan_amount": loanAmount,
        if (taxAmount != null) "tax_amount": taxAmount,
        if (totalAmount != null) "total_amount": totalAmount,
        if (payAmount != null) "pay_amount": payAmount,
        if (profilAmount != null) "profil_amount": profilAmount,
        if (eachPayAmount != null) "each_pay_amount": eachPayAmount,
        if (payments != null) "payments": payments,
        if (balance != null) "balance": balance,
      };

  @override
  String toString() {
    return 'Loan(id: $id, clientId: $clientId, loanAmount: $loanAmount, totalAmount: $totalAmount, status: $status)';
  }
}
