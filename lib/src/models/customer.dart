class Customer {
  String? id;
  String? name;
  String? vat;
  String? address;
  String? photo;
  String? photoUrl;
  double? latitude;
  double? longitude;
  String? identificationType;
  String? phone;
  String? email;
  String? notes;
  int? groupId;
  int? messengerId;

  Customer({
    this.id,
    this.name,
    this.vat,
    this.address,
    this.photo,
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.identificationType,
    this.phone,
    this.email,
    this.notes,
    this.groupId,
    this.messengerId,
  });

  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: json['id']?.toString(),
    name: json['name'],
    vat: json['vat'],
    address: json['address'],
    photo: json['photo']?.toString(),
    photoUrl: json['photo_url']?.toString(),
    latitude: _parseDouble(json['latitude'] ?? json['lat']),
    longitude: _parseDouble(json['longitude'] ?? json['lng'] ?? json['lon']),
    identificationType: json['identification_type'],
    phone: json['phone'],
    email: json['email'],
    notes: json['notes'],
    groupId: json['group_id'] is num ? (json['group_id'] as num).toInt() : int.tryParse('${json['group_id'] ?? ''}'),
    messengerId: json['messenger_id'] is num ? (json['messenger_id'] as num).toInt() : int.tryParse('${json['messenger_id'] ?? ''}'),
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
    if (photo != null && photo!.isNotEmpty) data['photo'] = photo;
    if (photoUrl != null && photoUrl!.isNotEmpty) data['photo_url'] = photoUrl;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    if (identificationType != null) data['identification_type'] = identificationType;
    if (phone != null && phone!.isNotEmpty) data['phone'] = phone;
    if (email != null && email!.isNotEmpty) data['email'] = email;
    if (notes != null && notes!.isNotEmpty) data['notes'] = notes;
    if (groupId != null) data['group_id'] = groupId;
    if (messengerId != null) data['messenger_id'] = messengerId;
    return data;
  }

  @override
  String toString() {
    return 'Customer(id: $id, name: $name, vat: $vat, address: $address, lat: $latitude, lng: $longitude, identificationType: $identificationType, phone: $phone, email: $email, notes: $notes, groupId: $groupId)';
  }
}


