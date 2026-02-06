import 'dart:convert';

LoanDetail loanDetailFromJson(String str) => LoanDetail.fromJson(json.decode(str));

String loanDetailToJson(LoanDetail data) => json.encode(data.toJson());

class LoanDetail {
  int? id;
  int? loanId;
  int? line;
  String? payDay;
  double? amountToPay;
  double? pay;
  double? realPay;
  double? grossPayment;
  String? realPayDay;
  int? daysLate;
  double? interest;
  double? earnings;
  String? notes;
  String? imagePay;
  String? imagePayUrl;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  LoanDetail({
    this.id,
    this.loanId,
    this.line,
    this.payDay,
    this.amountToPay,
    this.pay,
    this.realPay,
    this.grossPayment,
    this.realPayDay,
    this.daysLate,
    this.interest,
    this.earnings,
    this.notes,
    this.imagePay,
    this.imagePayUrl,
    this.status,
    this.createdAt,
    this.updatedAt,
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

  factory LoanDetail.fromJson(Map<String, dynamic> json) => LoanDetail(
    id: json["id"],
    loanId: _parseInt(json["loan_id"] ?? json["loanId"]),
    line: _parseInt(json["line"]),
    payDay: json["pay_day"] ?? json["payDay"],
    amountToPay: _parseDouble(json["amount_to_pay"] ?? json["amountToPay"]),
    pay: _parseDouble(json["pay"]),
    realPay: _parseDouble(json["real_pay"] ?? json["realPay"]),
    grossPayment: _parseDouble(json["gross_payment"] ?? json["grossPayment"]),
    realPayDay: json["real_pay_day"] ?? json["realPayDay"],
    daysLate: _parseInt(json["days_late"] ?? json["daysLate"]),
    interest: _parseDouble(json["interest"]),
    earnings: _parseDouble(json["earnings"]),
    notes: json["notes"],
    imagePay: json["image_pay"] ?? json["imagePay"],
    imagePayUrl: json["image_pay_url"] ?? json["imagePayUrl"],
    status: json["status"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "loan_id": loanId,
    "line": line,
    "pay_day": payDay,
    "amount_to_pay": amountToPay,
    "pay": pay,
    "real_pay": realPay,
    "gross_payment": grossPayment,
    "real_pay_day": realPayDay,
    "days_late": daysLate,
    "interest": interest,
    "earnings": earnings,
    "notes": notes,
    "image_pay": imagePay,
    "status": status,
  };

  /// JSON para requests (POST/PUT) según `CRUD-PRESTAMOS.ms`
  Map<String, dynamic> toRequestJson() => {
        if (loanId != null) "loan_id": loanId,
        if (line != null) "line": line,
        if (payDay != null) "pay_day": payDay,
        if (amountToPay != null) "amount_to_pay": amountToPay,
        if (pay != null) "pay": pay,
        if (realPay != null) "real_pay": realPay,
        if (grossPayment != null) "gross_payment": grossPayment,
        if (realPayDay != null) "real_pay_day": realPayDay,
        if (daysLate != null) "days_late": daysLate,
        if (interest != null) "interest": interest,
        if (earnings != null) "earnings": earnings,
        if (notes != null) "notes": notes,
        if (imagePay != null) "image_pay": imagePay,
        if (status != null) "status": status,
      };

  @override
  String toString() {
    return 'LoanDetail(id: $id, loanId: $loanId, line: $line, amountToPay: $amountToPay, realPay: $realPay)';
  }
}
