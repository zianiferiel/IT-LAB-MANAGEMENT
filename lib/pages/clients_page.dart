import 'package:flutter/material.dart';
import '../sidebar.dart';
import '../data_manager.dart'; 
import '../models/client.dart';

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  // Instance du Singleton
  final DataManager dataManager = DataManager();

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color background = Color(0xFFF3F4F6);
  static const Color textDark = Color(0xFF111827);
  static const Color textGrey = Color(0xFF6B7280);

  String _searchQuery = "";
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // Utilisation du getter .clients
    final filteredClients = dataManager.clients.where((client) {
      final query = _searchQuery.toLowerCase();
      return client.contactName.toLowerCase().contains(query) ||
             client.companyName.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Row(
          children: [
            AppSidebar(
              selected: MenuItem.clients,
              onItemSelected: (item) {
                if (item != MenuItem.clients) {
                    switch (item) {
                    case MenuItem.home: Navigator.pushReplacementNamed(context, '/'); break;
                    case MenuItem.calendar: Navigator.pushReplacementNamed(context, '/calendar'); break;
                    case MenuItem.employees: Navigator.pushReplacementNamed(context, '/employees'); break;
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
                                Text('Clients & Prospects', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textDark)),
                                SizedBox(height: 4),
                                Text('Gérez votre portefeuille client efficacement.', style: TextStyle(fontSize: 14, color: textGrey)),
                              ],
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _showClientDialog(context, null),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.add_circle_outline, size: 20),
                              label: const Text('Nouveau Client', style: TextStyle(fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            _buildStatCard("Total Clients", "${dataManager.clients.length}", Icons.people_outline, Colors.blue),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade200),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
                                ),
                                child: TextField(
                                  onChanged: (value) => setState(() => _searchQuery = value),
                                  decoration: const InputDecoration(
                                    hintText: 'Rechercher (Nom, Entreprise..)',
                                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filteredClients.isEmpty 
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
                        itemCount: filteredClients.length,
                        separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _buildClientCard(filteredClients[index]);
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


  Future<void> _showClientDialog(BuildContext context, Client? clientToEdit) async {
    final nameCtrl = TextEditingController(text: clientToEdit?.contactName ?? "");
    final companyCtrl = TextEditingController(text: clientToEdit?.companyName ?? "");
    final emailCtrl = TextEditingController(text: clientToEdit?.email ?? "");
    final phoneCtrl = TextEditingController(text: clientToEdit?.phone ?? "");
    
    final isEditing = clientToEdit != null;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? "Modifier le Client" : "Nouveau Client"),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: "Nom du Contact", prefixIcon: Icon(Icons.person)),
                    validator: (v) => v!.isEmpty ? "Le nom est requis" : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: companyCtrl,
                    decoration: const InputDecoration(labelText: "Entreprise", prefixIcon: Icon(Icons.business)),
                    validator: (v) => v!.isEmpty ? "L'entreprise est requise" : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email)),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(labelText: "Téléphone", prefixIcon: Icon(Icons.phone)),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text("Annuler", style: TextStyle(color: Colors.grey))
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  try {
                    if (isEditing) {
                      final updated = clientToEdit!.copyWith(
                        contactName: nameCtrl.text,
                        companyName: companyCtrl.text,
                        email: emailCtrl.text,
                        phone: phoneCtrl.text,
                      );
                      dataManager.updateClient(clientToEdit.id, updated);
                    } else {
                      final newClient = Client(
                        contactName: nameCtrl.text,
                        companyName: companyCtrl.text,
                        email: emailCtrl.text,
                        phone: phoneCtrl.text,
                      );
                      dataManager.addClient(newClient);
                    }
                    
                    setState(() {}); 
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(isEditing ? "Client modifié !" : "Client ajouté !"), backgroundColor: Colors.green)
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString()), backgroundColor: Colors.red)
                    );
                  }
                }
              }, 
              child: const Text("Enregistrer", style: TextStyle(color: Colors.white))
            ),
          ],
        );
      },
    );
  }

  void _confirmDelete(Client client) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer ce client ?"),
        content: Text("Voulez-vous vraiment supprimer ${client.contactName} ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          TextButton(
            onPressed: () {
              dataManager.deleteClient(client);
              setState(() {});
              Navigator.pop(ctx);
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildClientCard(Client client) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: primaryBlue.withOpacity(0.08),
              child: Text(
                client.contactName.isNotEmpty ? client.contactName.substring(0, 2).toUpperCase() : "??",
                style: const TextStyle(color: primaryBlue, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(client.contactName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textDark)),
                  const SizedBox(height: 4),
                  Row(children: [const Icon(Icons.business, size: 14, color: textGrey), const SizedBox(width: 6), Text(client.companyName, style: const TextStyle(color: textGrey, fontSize: 14))]),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [const Icon(Icons.email_outlined, size: 14, color: textGrey), const SizedBox(width: 8), Text(client.email, style: const TextStyle(color: textDark, fontSize: 13))]),
                  const SizedBox(height: 6),
                  Row(children: [const Icon(Icons.phone_outlined, size: 14, color: textGrey), const SizedBox(width: 8), Text(client.phone, style: const TextStyle(color: textDark, fontSize: 13))]),
                ],
              ),
            ),
            const SizedBox(width: 20),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert, color: Colors.grey),
              onSelected: (value) {
                if (value == 'edit') _showClientDialog(context, client);
                else if (value == 'delete') _confirmDelete(client);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text("Modifier")])),
                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text("Supprimer", style: TextStyle(color: Colors.red))])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textDark)), Text(title, style: const TextStyle(color: textGrey, fontSize: 12))]),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("Aucun client trouvé", style: TextStyle(color: textGrey, fontSize: 16)),
        ],
      ),
    );
  }
}