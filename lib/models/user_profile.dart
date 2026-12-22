class UserProfile {

  final String name;
  final String phone;
  final String address;
  final String paymentInfo;

  
  const UserProfile({
    required this.name,
    required this.phone,
    this.address = '',
    this.paymentInfo = '',
  });

  

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final source = _unwrap(json);
    return UserProfile(
      name: _string(source['name'] ?? source['full_name']),
      phone: _string(source['phone']),
      address: _string(source['address']),
      paymentInfo: _string(source['payment_info']),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'address': address,
    'payment_info': paymentInfo,
  };

  static Map<String, dynamic> _unwrap(Map<String, dynamic> json) {
    final nested = json['user'] ?? json['profile'] ?? json['data'];
    if (nested is Map<String, dynamic>) {
      return _unwrap(nested);
    }
    return json;
  }

  static String _string(Object? value) => value is String ? value : '';
}
