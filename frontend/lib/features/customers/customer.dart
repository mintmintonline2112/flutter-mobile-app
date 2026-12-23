import '../../core/api/api_client.dart';

class Customer {
  const Customer({this.id, required this.name, this.address = '', this.phone = ''});

  Customer.fromJson(Json json)
    : id = json['id'] as int,
      name = json['name'] as String,
      address = json['address'] as String? ?? '',
      phone = json['phone'] as String? ?? '';

  final int? id;
  final String name;
  final String address;
  final String phone;

  Json toJson() => {'name': name, 'address': address, 'phone': phone};
}
