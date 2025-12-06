import 'package:flutter/material.dart';
import '../sidebar.dart';
import '../models/appointment.dart';
import '../data_manager.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final DataManager dataManager = DataManager(); 
  static const Color bluePrimary = Color(0xFF2563EB);
  
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  final _formKey = GlobalKey<FormState>();

  final List<String> _appointmentTypes = ['Standard', 'Urgence', 'Technique', 'Suivi'];
  final List<String> _locations = ['Présentiel', 'Distanciel'];

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + offset);
    });
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Urgence': return Colors.red.shade100;
      case 'Technique': return Colors.orange.shade100;
      case 'Suivi': return Colors.green.shade100;
      default: return Colors.blue.shade50; 
    }
  }
  
  Color _getTypeTextColor(String type) {
    switch (type) {
      case 'Urgence': return Colors.red.shade900;
      case 'Technique': return Colors.orange.shade900;
      case 'Suivi': return Colors.green.shade900;
      default: return Colors.blue.shade900;
    }
  }

  void _saveAppointment(Appointment newApt, Appointment? oldApt) {
    try {
      if (oldApt != null) {
        dataManager.updateAppointment(oldApt.id, newApt);
      } else {
        dataManager.addAppointment(newApt);
      }
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
    }
  }

  void _deleteAppointment(Appointment apt) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Suppression"),
        content: Text("Supprimer le RDV de ${apt.clientName} ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              dataManager.deleteAppointment(apt);
              setState(() {});
              Navigator.pop(ctx);
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthTitle = '${_monthName(_focusedMonth.month)} ${_focusedMonth.year}';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        child: Row(
          children: [
            AppSidebar(
              selected: MenuItem.calendar,
              onItemSelected: (item) {
                 if (item != MenuItem.calendar) {
                    switch (item) {
                    case MenuItem.home: Navigator.pushReplacementNamed(context, '/'); break;
                    case MenuItem.clients: Navigator.pushReplacementNamed(context, '/clients'); break;
                    case MenuItem.employees: Navigator.pushReplacementNamed(context, '/employees'); break;
                    default: break;
                  }
                 }
              },
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Agenda & Rendez-vous', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 24),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            IconButton(onPressed: () => _changeMonth(-1), icon: const Icon(Icons.chevron_left)),
                            Text(monthTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                            IconButton(onPressed: () => _changeMonth(1), icon: const Icon(Icons.chevron_right)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Expanded(
                      flex: 4, 
                      child: Container(
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildWeekdayHeader(),
                            const SizedBox(height: 10),
                            Expanded(child: _buildMonthGrid()),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text("Planning du ${_selectedDay.day}/${_selectedDay.month}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.add_circle, color: bluePrimary), 
                          onPressed: () => _showAppointmentDialog(context, null),
                        )
                      ],
                    ),
                    const SizedBox(height: 10),

                    Expanded(
                      flex: 3,
                      child: _buildAppointmentList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAppointmentDialog(context, null),
        label: const Text('Nouveau RDV', style: TextStyle(color: Colors.white)),
        icon: const Icon(Icons.add, color: Colors.white),
        backgroundColor: bluePrimary,
      ),
    );
  }


  String _monthName(int month) {
    const names = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];
    return names[month - 1];
  }

  Widget _buildWeekdayHeader() {
    const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return Row(children: days.map((d) => Expanded(child: Center(child: Text(d, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[600]))))).toList());
  }

  Widget _buildMonthGrid() {
    final firstDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final firstWeekdayOffset = firstDayOfMonth.weekday - 1;

    return GridView.builder(
      padding: const EdgeInsets.only(top: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 8, crossAxisSpacing: 8),
      itemCount: daysInMonth + firstWeekdayOffset,
      itemBuilder: (context, index) {
        if (index < firstWeekdayOffset) return const SizedBox();
        final dayNumber = index - firstWeekdayOffset + 1;
        final currentDate = DateTime(_focusedMonth.year, _focusedMonth.month, dayNumber);
        
        final isToday = _isSameDay(currentDate, DateTime.now());
        final isSelected = _isSameDay(currentDate, _selectedDay);
        final hasAppointment = dataManager.appointments.any((apt) => _isSameDay(apt.date, currentDate));

        return GestureDetector(
          onTap: () => setState(() => _selectedDay = currentDate),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? bluePrimary : (isToday ? bluePrimary.withOpacity(0.1) : Colors.grey.shade50),
              borderRadius: BorderRadius.circular(12),
              border: isToday && !isSelected ? Border.all(color: bluePrimary, width: 2) : null,
            ),
            child: Stack(
              children: [
                Center(
                    child: Text("$dayNumber",
                        style: TextStyle(
                            fontWeight: (isToday || isSelected) ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : (isToday ? bluePrimary : Colors.black87),
                            fontSize: 16))),
                if (hasAppointment)
                  Positioned(
                      bottom: 8, left: 0, right: 0,
                      child: Center(child: Container(width: 6, height: 6, decoration: BoxDecoration(color: isSelected ? Colors.white : Colors.red, shape: BoxShape.circle)))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppointmentList() {
    final dailyAppointments = dataManager.appointments.where((apt) => _isSameDay(apt.date, _selectedDay)).toList();

    if (dailyAppointments.isEmpty) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.calendar_today_outlined, size: 40, color: Colors.grey),
            SizedBox(height: 10),
            Text("Aucun rendez-vous prévu.", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: dailyAppointments.length,
      itemBuilder: (context, index) {
        final apt = dailyAppointments[index];
        final timeString = "${apt.date.hour}:${apt.date.minute.toString().padLeft(2, '0')}";
        
        final IconData locationIcon = apt.lieu == 'Distanciel' ? Icons.videocam : Icons.person;
        final Color locationColor = apt.lieu == 'Distanciel' ? Colors.purple : Colors.teal;

        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 10, right: 5, left: 5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: bluePrimary.withOpacity(0.1),
                  radius: 20,
                  child: Text(apt.clientName.isNotEmpty ? apt.clientName[0].toUpperCase() : "?", style: const TextStyle(color: bluePrimary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            title: Row(
              children: [
                Text(apt.clientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: _getTypeColor(apt.type), borderRadius: BorderRadius.circular(8)),
                  child: Text(apt.type, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _getTypeTextColor(apt.type))),
                )
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (apt.clientEmail != null && apt.clientEmail!.isNotEmpty)
                   Text(apt.clientEmail!, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(locationIcon, size: 14, color: locationColor),
                    const SizedBox(width: 4),
                    Text(apt.lieu, style: TextStyle(color: locationColor, fontWeight: FontWeight.w600, fontSize: 12)),
                  ],
                ),
                if (apt.note.isNotEmpty) 
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(apt.note, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade700)),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(timeString, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(width: 8),
                IconButton(icon: const Icon(Icons.edit, color: Colors.orange, size: 20), onPressed: () => _showAppointmentDialog(context, apt)),
                IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), onPressed: () => _deleteAppointment(apt)),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _showAppointmentDialog(BuildContext context, Appointment? appointmentToEdit) async {
    final nameController = TextEditingController(text: appointmentToEdit?.clientName ?? "");
    final noteController = TextEditingController(text: appointmentToEdit?.note ?? "");
    final emailController = TextEditingController(text: appointmentToEdit?.clientEmail ?? "");
    final phoneController = TextEditingController(text: appointmentToEdit?.clientPhone ?? "");
    
    String selectedType = appointmentToEdit?.type ?? _appointmentTypes.first;
    String selectedLocation = appointmentToEdit?.lieu ?? _locations.first;

    DateTime selectedDate = appointmentToEdit?.date ?? _selectedDay;
    TimeOfDay selectedTime = appointmentToEdit != null 
        ? TimeOfDay(hour: appointmentToEdit.date.hour, minute: appointmentToEdit.date.minute) 
        : TimeOfDay.now();

    final isEditing = appointmentToEdit != null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(isEditing ? "Modifier le RDV" : "Nouveau RDV"),
              content: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedType,
                              decoration: const InputDecoration(labelText: "Type", isDense: true),
                              items: _appointmentTypes.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))).toList(),
                              onChanged: (v) => setStateDialog(() => selectedType = v!),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedLocation,
                              decoration: const InputDecoration(labelText: "Lieu", isDense: true),
                              items: _locations.map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontSize: 13)))).toList(),
                              onChanged: (v) => setStateDialog(() => selectedLocation = v!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: "Nom du Client", prefixIcon: Icon(Icons.person)),
                        validator: (v) => v!.isEmpty ? "Nom requis" : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email)),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: phoneController,
                        decoration: const InputDecoration(labelText: "Téléphone", prefixIcon: Icon(Icons.phone)),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: noteController,
                        decoration: const InputDecoration(labelText: "Détails", prefixIcon: Icon(Icons.notes)),
                        maxLines: 2, 
                      ),
                      const SizedBox(height: 20),
                      
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context, initialDate: selectedDate, 
                                  firstDate: DateTime(2020), lastDate: DateTime(2100));
                                if (picked != null) setStateDialog(() => selectedDate = picked);
                              },
                              child: InputDecorator(
                                decoration: const InputDecoration(labelText: "Date", border: OutlineInputBorder()),
                                child: Text("${selectedDate.day}/${selectedDate.month}", style: const TextStyle(fontSize: 14)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final picked = await showTimePicker(context: context, initialTime: selectedTime);
                                if (picked != null) setStateDialog(() => selectedTime = picked);
                              },
                              child: InputDecorator(
                                decoration: const InputDecoration(labelText: "Heure", border: OutlineInputBorder()),
                                child: Text(selectedTime.format(context), style: const TextStyle(fontSize: 14)),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler", style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: bluePrimary),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final finalDate = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, selectedTime.hour, selectedTime.minute);
                      
                      final newApt = isEditing
                        ? appointmentToEdit!.copyWith(
                            clientName: nameController.text,
                            note: noteController.text,
                            type: selectedType,
                            lieu: selectedLocation,
                            clientEmail: emailController.text,
                            clientPhone: phoneController.text,
                            date: finalDate,
                          )
                        : Appointment(
                            clientName: nameController.text,
                            note: noteController.text,
                            type: selectedType,
                            lieu: selectedLocation, 
                            clientEmail: emailController.text, 
                            clientPhone: phoneController.text,
                            date: finalDate,
                          );

                      _saveAppointment(newApt, isEditing ? appointmentToEdit : null);
                      Navigator.pop(context);
                    }
                  },
                  child: Text(isEditing ? "Enregistrer" : "Créer", style: const TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}