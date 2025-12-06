import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class EmployeeShift {
  final String id;
  final String employeeName;
  final String role;
  final int startHour;
  final int endHour;
  final Color color;

  EmployeeShift({
    String? id,
    required this.employeeName,
    required this.role,
    required this.startHour,
    required this.endHour,
    Color? color,
  })  : id = id ?? uuid.v4(),
        color = color ?? Colors.primaries[uuid.v4().hashCode % Colors.primaries.length].shade100;
        
  EmployeeShift copyWith({
    String? employeeName,
    String? role,
    int? startHour,
    int? endHour,
    Color? color,
  }) {
    return EmployeeShift(
      id: this.id,
      employeeName: employeeName ?? this.employeeName,
      role: role ?? this.role,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      color: color ?? this.color,
    );
  }
}