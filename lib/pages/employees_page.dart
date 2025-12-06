import 'package:flutter/material.dart';
import '../sidebar.dart';
import '../data_manager.dart';
import '../models/employee_shift.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  final DataManager dataManager = DataManager(); 

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color background = Color(0xFFF3F4F6);
  static const Color textDark = Color(0xFF111827);
  static const Color textGrey = Color(0xFF6B7280);

  final _formKey = GlobalKey<FormState>();
  final List<String> _roles = ['Développeur', 'Support N1', 'Support N2', 'Admin Réseau', 'Commercial'];

  @override
  Widget build(BuildContext context) {
    final nowHour = DateTime.now().hour;
    final activeCount = dataManager.shifts.where((s) => nowHour >= s.startHour && nowHour < s.endHour).length;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Row(
          children: [
            AppSidebar(
              selected: MenuItem.employees,
              onItemSelected: (item) {
                if (item != MenuItem.employees) {
                    switch (item) {
                    case MenuItem.home: Navigator.pushReplacementNamed(context, '/'); break;
                    case MenuItem.calendar: Navigator.pushReplacementNamed(context, '/calendar'); break;
                    case MenuItem.clients: Navigator.pushReplacementNamed(context, '/clients'); break;
                    default: break;
                  }
                }
              },
            ),

            Expanded(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    color: background,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Équipe & Planning', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textDark)),
                                SizedBox(height: 4),
                                Text('Gérez les shifts et les affectations.', style: TextStyle(fontSize: 14, color: textGrey)),
                              ],
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _showShiftDialog(context, null),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.add, size: 20),
                              label: const Text('Ajouter un Shift', style: TextStyle(fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  Expanded(
                    child: dataManager.shifts.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
                        itemCount: dataManager.shifts.length,
                        separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _buildShiftCard(dataManager.shifts[index]);
                        },
                      ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShiftCard(EmployeeShift shift) {
    final currentHour = DateTime.now().hour;
    final isActive = currentHour >= shift.startHour && currentHour < shift.endHour;
    final duration = shift.endHour - shift.startHour;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: shift.color,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
              ),
            ),
            
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.grey.shade100,
                      child: Text(shift.employeeName.isNotEmpty ? shift.employeeName[0].toUpperCase() : "?", style: const TextStyle(fontWeight: FontWeight.bold, color: textDark)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(shift.employeeName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textDark)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                            child: Text(shift.role, style: TextStyle(fontSize: 12, color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("${shift.startHour}:00", style: const TextStyle(fontWeight: FontWeight.bold, color: textGrey)),
                              Text("${duration}h de shift", style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
                              Text("${shift.endHour}:00", style: const TextStyle(fontWeight: FontWeight.bold, color: textGrey)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Stack(
                            children: [
                              Container(height: 8, decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(4))),
                              FractionallySizedBox(
                                widthFactor: isActive ? 0.5 : 1.0,
                                child: Container(
                                  height: 8, 
                                  decoration: BoxDecoration(
                                    color: isActive ? Colors.green : shift.color, 
                                    borderRadius: BorderRadius.circular(4)
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),

                    const SizedBox(width: 16),
                    
                    PopupMenuButton(
                      icon: const Icon(Icons.more_vert, color: Colors.grey),
                      onSelected: (value) {
                        if (value == 'edit') _showShiftDialog(context, shift);
                        if (value == 'delete') _deleteShift(shift);
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text("Modifier")])),
                        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text("Supprimer", style: TextStyle(color: Colors.red))])),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.schedule, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("Aucun shift planifié", style: TextStyle(color: textGrey)),
        ],
      ),
    );
  }


  Future<void> _showShiftDialog(BuildContext context, EmployeeShift? shiftToEdit) async {
    final nameCtrl = TextEditingController(text: shiftToEdit?.employeeName ?? "");
    String selectedRole = shiftToEdit?.role ?? _roles.first;
    int startH = shiftToEdit?.startHour ?? 9;
    int endH = shiftToEdit?.endHour ?? 17;
    
    final isEditing = shiftToEdit != null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(isEditing ? "Modifier le Shift" : "Nouveau Shift"),
              content: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: "Nom de l'employé", prefixIcon: Icon(Icons.person)),
                        validator: (v) => v!.isEmpty ? "Nom requis" : null,
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        value: selectedRole,
                        decoration: const InputDecoration(labelText: "Poste / Rôle", prefixIcon: Icon(Icons.work)),
                        items: _roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                        onChanged: (v) => setStateDialog(() => selectedRole = v!),
                      ),
                      const SizedBox(height: 20),
                      Text("Horaires", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: startH,
                              decoration: const InputDecoration(labelText: "Début", border: OutlineInputBorder()),
                              items: List.generate(24, (i) => DropdownMenuItem(value: i, child: Text("$i:00"))),
                              onChanged: (v) => setStateDialog(() => startH = v!),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.arrow_forward, color: Colors.grey),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: endH,
                              decoration: const InputDecoration(labelText: "Fin", border: OutlineInputBorder()),
                              items: List.generate(24, (i) => DropdownMenuItem(value: i, child: Text("$i:00"))),
                              onChanged: (v) => setStateDialog(() => endH = v!),
                            ),
                          ),
                        ],
                      ),
                      if (endH <= startH)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text("L'heure de fin doit être après le début", style: TextStyle(color: Colors.red.shade700, fontSize: 12)),
                        )
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler", style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
                  onPressed: () {
                    if (_formKey.currentState!.validate() && endH > startH) {
                      try {
                        if (isEditing) {
                          final updated = shiftToEdit!.copyWith(
                            employeeName: nameCtrl.text,
                            role: selectedRole,
                            startHour: startH,
                            endHour: endH
                          );
                          dataManager.updateShift(shiftToEdit.id, updated);
                        } else {
                          final newShift = EmployeeShift(
                            employeeName: nameCtrl.text,
                            role: selectedRole,
                            startHour: startH,
                            endHour: endH
                          );
                          dataManager.addShift(newShift);
                        }

                        setState(() {});
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Planning mis à jour"), backgroundColor: Colors.green));
                      } catch (e) {
                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                      }
                    }
                  },
                  child: const Text("Enregistrer", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteShift(EmployeeShift shift) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer"),
        content: Text("Retirer ${shift.employeeName} du planning ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              dataManager.deleteShift(shift);
              setState(() {});
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Shift supprimé"), backgroundColor: Colors.red));
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}