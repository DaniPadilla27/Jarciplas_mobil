import 'package:flutter/material.dart';
import 'screens/presentation_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventario_screen.dart';
import 'screens/pedidos_screen.dart';
import 'screens/notificaciones_screen.dart';
import 'screens/perfil_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      // Aquí definimos las rutas
      initialRoute: '/presentation',
      routes: {
        '/presentation': (context) => const PresentationScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const DashboardScreen(),
        '/inventario': (context) => const InventarioScreen(),
        '/pedidos': (context) => const PedidosScreen(),
        '/notificaciones': (context) => const NotificacionesScreen(),
        '/perfil': (context) => const PerfilScreen(),
        
      },
    );
  }
}
