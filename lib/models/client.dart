import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Client {
  final String id;
  final String contactName;
  final String companyName;
  final String email;
  final String phone;

  Client({
    String? id,
    required this.contactName,
    required this.companyName,
    required this.email,
    required this.phone,
  }) : id = id ?? uuid.v4();
  
  Client copyWith({
    String? contactName,
    String? companyName,
    String? email,
    String? phone,
  }) {
    return Client(
      id: this.id,
      contactName: contactName ?? this.contactName,
      companyName: companyName ?? this.companyName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }

  @override
  String toString() => "$contactName ($companyName)";
}