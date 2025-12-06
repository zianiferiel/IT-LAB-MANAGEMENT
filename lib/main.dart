import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/calendar_page.dart';
import 'pages/clients_page.dart';
import 'pages/employees_page.dart';
import 'sidebar.dart';

void main() {
  runApp(const ITLabApp());
}

class ITLabApp extends StatelessWidget {
  const ITLabApp({super.key});

  static const Color bluePrimary = Color(0xFF2563EB);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IT Lab Management',
      debugShowCheckedModeBanner: false,
      
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: bluePrimary,
          primary: bluePrimary,
          background: const Color(0xFFF3F4F6), 
        ),
        
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white, 
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: bluePrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ),

      initialRoute: '/',
      
      routes: {
        '/': (context) => const HomePage(),
        
        '/calendar': (context) => const CalendarPage(),
        
        '/clients': (context) => const ClientsPage(),
        
        '/employees': (context) => const EmployeesPage(),
      },
    );
  }
}