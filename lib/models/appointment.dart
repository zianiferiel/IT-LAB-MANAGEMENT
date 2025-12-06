import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Appointment {
  final String id; 
  final String clientName;
  final String? clientPhone;
  final String? clientEmail;
  final DateTime date;
  
  final String type;   
  final String lieu;   
  final String note;   

  Appointment({
    String? id,
    required this.clientName,
    required this.date,
    this.type = 'Standard',
    this.lieu = 'Présentiel',
    this.note = '',
    this.clientPhone,
    this.clientEmail,
  }) : id = id ?? uuid.v4();

  Appointment copyWith({
    String? clientName,
    DateTime? date,
    String? type,
    String? lieu,
    String? note,
    String? clientPhone,
    String? clientEmail,
  }) {
    return Appointment(
      id: this.id,
      clientName: clientName ?? this.clientName,
      date: date ?? this.date,
      type: type ?? this.type,
      lieu: lieu ?? this.lieu,
      note: note ?? this.note,
      clientPhone: clientPhone ?? this.clientPhone,
      clientEmail: clientEmail ?? this.clientEmail,
    );
  }
}