import 'package:flutter/material.dart';
import 'models/client.dart';
import 'models/appointment.dart';
import 'models/employee_shift.dart';

class DataException implements Exception {
  final String message;
  DataException(this.message);
  @override
  String toString() => message;
}

class DataManager {
  static final DataManager _instance = DataManager._internal();
  factory DataManager() => _instance;

  final List<Client> _clients = [];
  final List<Appointment> _appointments = [];
  final List<EmployeeShift> _shifts = [];

  DataManager._internal() {
    _clients.addAll([
      Client(contactName: "Alice Smith", companyName: "Tech Solutions", email: "alice@tech.com", phone: "0102030405"),
      Client(contactName: "Bob Jones", companyName: "Bakery Delights", email: "bob@bakery.com", phone: "0607080910"),
      Client(contactName: "Charlie Brown", companyName: "Local Library", email: "charlie@library.org", phone: "0504030201"),
    ]);

    _appointments.addAll([
      Appointment(
        clientName: "Alice Smith",
        clientEmail: "alice@tech.com",
        type: "Urgence",
        lieu: "Distanciel", 
        note: "Le serveur ne répond plus, erreur 500.",
        date: DateTime.now().add(const Duration(hours: 2)),
      ),
      Appointment(
        clientName: "Bob Jones",
        clientEmail: "bob@bakery.com",
        type: "Technique", 
        lieu: "Présentiel", 
        note: "Installation de la fibre optique.",
        date: DateTime.now().add(const Duration(days: 1, hours: 6)),
      ),
    ]);

    _shifts.addAll([
      EmployeeShift(employeeName: "John Doe", role: "Tech N1", startHour: 8, endHour: 16, color: Colors.blue.shade100),
      EmployeeShift(employeeName: "Jane Smith", role: "Admin Réseau", startHour: 10, endHour: 18, color: Colors.green.shade100),
      EmployeeShift(employeeName: "Mike Ross", role: "Support", startHour: 12, endHour: 20, color: Colors.orange.shade100),
    ]);
  }

  List<Client> get clients => List.unmodifiable(_clients);
  List<Appointment> get appointments => List.unmodifiable(_appointments);
  List<EmployeeShift> get shifts => List.unmodifiable(_shifts);

  void addClient(Client client) {
    if (_clients.any((c) => c.email == client.email)) {
      throw DataException("Un client avec cet email existe déjà.");
    }
    _clients.add(client);
  }

  void updateClient(String id, Client updatedClient) {
    final index = _clients.indexWhere((c) => c.id == id);
    if (index == -1) throw DataException("Client introuvable.");
    _clients[index] = updatedClient;
  }

  void deleteClient(Client client) {
    _clients.removeWhere((c) => c.id == client.id);
  }

  void addAppointment(Appointment apt) {
    _appointments.add(apt);
  }

  void updateAppointment(String id, Appointment newApt) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) _appointments[index] = newApt;
  }

  void deleteAppointment(Appointment apt) {
    _appointments.removeWhere((a) => a.id == apt.id);
  }

  void addShift(EmployeeShift shift) {
    if (shift.endHour <= shift.startHour) {
      throw DataException("L'heure de fin doit être après le début.");
    }
    _shifts.add(shift);
  }

  void updateShift(String id, EmployeeShift newShift) {
    final index = _shifts.indexWhere((s) => s.id == id);
    if (index != -1) _shifts[index] = newShift;
  }

  void deleteShift(EmployeeShift shift) {
    _shifts.removeWhere((s) => s.id == shift.id);
  }
}