import 'package:flutter/material.dart';
import '../sidebar.dart';
import '../data_manager.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DataManager dataManager = DataManager(); // Singleton
  static const Color bluePrimary = Color(0xFF2563EB);
  static const Color backgroundColor = Color(0xFFF3F4F6);
  static const Color textDark = Color(0xFF111827);

  @override
  Widget build(BuildContext context) {
    final clientCount = dataManager.clients.length.toString();
    final activeTechsCount = dataManager.shifts.length.toString();
    final openTicketsCount = dataManager.appointments.length.toString();

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Row(
          children: [
            AppSidebar(
              selected: MenuItem.home,
              onItemSelected: (item) {
                 if (item != MenuItem.home) {
                   Navigator.pushReplacementNamed(context, _getRouteForItem(item));
                 }
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    
                    const SizedBox(height: 24),
                    
                    Row(
                      children: [
                        Expanded(child: _SummaryCard(title: 'Tickets Ouverts (RDV)', value: openTicketsCount, icon: Icons.confirmation_number_outlined, color: Colors.orange, trend: 'Planifiés')),
                        const SizedBox(width: 16),
                        Expanded(child: _SummaryCard(title: 'Techniciens Actifs', value: activeTechsCount, icon: Icons.people_alt_outlined, color: bluePrimary, trend: 'En shift')),
                        const SizedBox(width: 16),
                        Expanded(child: _SummaryCard(title: 'Total Clients', value: clientCount, icon: Icons.folder_shared_outlined, color: Colors.green, trend: 'Base de données')),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildTodayOverviewCard()),
                        const SizedBox(width: 24),
                        Expanded(flex: 1, child: _buildRecentActivityCard()),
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


  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween, 
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            Text(
              'Tableau de Bord', 
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: textDark)
            ), 
            Text(
              'Vue d\'ensemble de l\'activité IT.', 
              style: TextStyle(color: Colors.grey)
            )
          ]
        ),
        Row(
          children: [
            IconButton(onPressed: (){}, icon: const Icon(Icons.search, color: Colors.grey)), 
            IconButton(onPressed: (){}, icon: const Icon(Icons.notifications_outlined, color: Colors.grey)), 
          ]
        )
      ]
    );
  }

  Widget _buildTodayOverviewCard() {
    return Container(
      padding: const EdgeInsets.all(24), 
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0,4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Agenda du jour", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), TextButton(onPressed: ()=> Navigator.pushReplacementNamed(context, '/calendar'), child: const Text("Voir Calendrier"))]),
        const SizedBox(height: 16),
        _buildAgendaItem(time: '09:00', title: 'Migration Serveur', type: 'RDV', color: Colors.purple),
        _buildAgendaItem(time: '10:30', title: 'Début Shift John D.', type: 'SHIFT', color: bluePrimary),
        _buildAgendaItem(time: '14:00', title: 'Audit Sécurité', type: 'INTERNE', color: Colors.orange, isLast: true),
      ]),
    );
  }

  Widget _buildAgendaItem({required String time, required String title, required String type, required Color color, bool isLast = false}) {
    return Padding(padding: EdgeInsets.only(bottom: isLast ? 0 : 16.0), child: Row(children: [
      Text(time, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)), const SizedBox(width: 16),
      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)), child: Text(type, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color))),
      const SizedBox(width: 12), Expanded(child: Text(title, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w500))),
    ]));
  }

  Widget _buildRecentActivityCard() {
    return Container(
      padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0,4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("Activité Récente", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 16),
        _buildActivityItem(text: "Ticket #123 fermé", time: "il y a 5m", icon: Icons.check_circle_outline, color: Colors.green), const Divider(),
        _buildActivityItem(text: "Nouveau client ajouté", time: "il y a 2h", icon: Icons.person_add_alt, color: bluePrimary), const Divider(),
        _buildActivityItem(text: "Alerte Serveur CPU > 90%", time: "il y a 4h", icon: Icons.warning_amber_rounded, color: Colors.red),
      ]),
    );
  }

  Widget _buildActivityItem({required String text, required String time, required IconData icon, required Color color}) {
      return Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Row(children: [Icon(icon, color: color, size: 20), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(text, style: const TextStyle(fontSize: 13)), Text(time, style: TextStyle(fontSize: 11, color: Colors.grey[500]))]))]));
  }

  String _getRouteForItem(MenuItem item) {
    switch (item) { case MenuItem.home: return '/'; case MenuItem.calendar: return '/calendar'; case MenuItem.clients: return '/clients'; case MenuItem.employees: return '/employees'; default: return '/'; }
  }
}

class _SummaryCard extends StatelessWidget {
  final String title, value, trend; final IconData icon; final Color color;
  const _SummaryCard({required this.title, required this.value, required this.icon, required this.color, required this.trend});
  @override Widget build(BuildContext context) {
    return Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0,4))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)), Text(trend, style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500))]), const SizedBox(height: 16), Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)), const SizedBox(height: 4), Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500))]));
  }
}