import 'package:flutter/material.dart';

enum MenuItem {
  home,
  calendar,
  clients,
  employees,
  settings, 
}

class AppSidebar extends StatelessWidget {
  final MenuItem selected;
  final Function(MenuItem) onItemSelected;

  const AppSidebar({
    super.key,
    required this.selected,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250, 
      color: Colors.white, 
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Icon(Icons.code, color: Colors.blue[800], size: 30),
                const SizedBox(width: 10),
                Text(
                  'IT LAB',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

         
          _SideBarButton(
            icon: Icons.dashboard,
            label: 'Tableau de bord',
            isSelected: selected == MenuItem.home,
            onTap: () => onItemSelected(MenuItem.home),
          ),
          _SideBarButton(
            icon: Icons.calendar_today,
            label: 'Calendrier',
            isSelected: selected == MenuItem.calendar,
            onTap: () => onItemSelected(MenuItem.calendar),
          ),
          _SideBarButton(
            icon: Icons.people,
            label: 'Clients',
            isSelected: selected == MenuItem.clients,
            onTap: () => onItemSelected(MenuItem.clients),
          ),
          _SideBarButton(
            icon: Icons.work,
            label: 'Employés',
            isSelected: selected == MenuItem.employees,
            onTap: () => onItemSelected(MenuItem.employees),
          ),

          
          const Spacer(),

          
          const Divider(), 
          _SideBarButton(
            icon: Icons.settings,
            label: 'Réglages',
            isSelected: selected == MenuItem.settings,
            onTap: () => onItemSelected(MenuItem.settings),
          ),
          const SizedBox(height: 24), 
        ],
      ),
    );
  }
}

class _SideBarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SideBarButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isSelected ? Colors.blue[800]! : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue[800] : Colors.grey[600],
              size: 22,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.blue[800] : Colors.grey[800],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}