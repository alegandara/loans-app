class Customer {
  String? id;
  String? name;
  String? vat;
  String? address;
  String? identificationType;
  String? phone;
  String? email;
  String? notes;
  int? groupId;

  Customer({
    this.id,
    this.name,
    this.vat,
    this.address,
    this.identificationType,
    this.phone,
    this.email,
    this.notes,
    this.groupId,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id']?.toString(),
    name: json['name'],
    vat: json['vat'],
    address: json['address'],
    identificationType: json['identification_type'],
    phone: json['phone'],
    email: json['email'],
    notes: json['notes'],
    groupId: json['group_id'] is num ? (json['group_id'] as num).toInt() : int.tryParse('${json['group_id'] ?? ''}'),
  );

  static List<Customer> fromJsonList(List<dynamic> jsonList) => 
    jsonList.map((item) => Customer.fromJson(item)).toList();

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    // Solo agregar campos si no son nulos
    if (id != null) data['id'] = id;
    if (name != null) data['name'] = name;
    if (vat != null) data['vat'] = vat;
    if (address != null && address!.isNotEmpty) data['address'] = address;
    if (identificationType != null) data['identification_type'] = identificationType;
    if (phone != null && phone!.isNotEmpty) data['phone'] = phone;
    if (email != null && email!.isNotEmpty) data['email'] = email;
    if (notes != null && notes!.isNotEmpty) data['notes'] = notes;
    if (groupId != null) data['group_id'] = groupId;
    return data;
  }

  @override
  String toString() {
    return 'Customer(id: $id, name: $name, vat: $vat, address: $address, identificationType: $identificationType, phone: $phone, email: $email, notes: $notes, groupId: $groupId)';
  }
}


