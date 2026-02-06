class User {
  String? id;
  String? name;
  String? lastname;
  String? email;
  String? phone;
  String? password;
  String? image;
  String? imageLocal;
  String? token;
  String? userType;
  String? storeId;
  List<String>? profile;

  User({
    this.id,
    this.name,
    this.lastname,
    this.email,
    this.phone,
    this.password,
    this.image,
    this.imageLocal,
    this.token,
    this.userType,
    this.storeId,
    this.profile,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    name = json['name'];
    lastname = json['lastname'];
    email = json['email'];
    phone = json['phone'];
    password = json['password'];
    image = json['image'];
    imageLocal = json['image_local'];
    token = json['token'];
    userType = json['user_type'];
    storeId = json['store_id']?.toString();
    profile = json['profile'] != null ? List<String>.from(json['profile']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['lastname'] = lastname;
    data['email'] = email;
    data['phone'] = phone;
    data['password'] = password;
    data['image'] = image;
    data['image_local'] = imageLocal;
    data['token'] = token;
    data['user_type'] = userType;
    data['store_id'] = storeId;
    data['profile'] = profile;
    return data;
  }
}


