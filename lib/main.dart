import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'ui_cliente.dart';
import 'ui_checkout.dart';
import 'ui_pedidos.dart';
import 'ui_admin.dart';
import 'ui_repartidor.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PollosExpressApp());
}

class PollosExpressApp extends StatelessWidget {
  const PollosExpressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginScreen(),
        '/cliente': (_) => const ClienteHome(),
        '/checkout': (_) => const CheckoutScreen(),
        '/pedidos': (_) => const PedidosScreen(),
        '/admin': (_) => const AdminPanel(),
        '/repartidor': (_) => const RepartidorPanel(),
      },
    );
  }
}

// --------------------------- LOGIN -----------------------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final pass = TextEditingController();
  final nombre = TextEditingController();

  bool registro = false;
  String rol = "cliente";
  String? error;

  Future<void> redirPorRol() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    final rolUser = snap.data()?['rol'] ?? 'cliente';

    final destino = {
      'cliente': '/cliente',
      'admin': '/admin',
      'cocina': '/admin',
      'repartidor': '/repartidor',
    }[rolUser] ?? '/cliente';

    Navigator.pushReplacementNamed(context, destino);
  }

  Future<void> login() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: pass.text.trim(),
      );
      await redirPorRol();
    } catch (e) {
      setState(() => error = e.toString());
    }
  }

  Future<void> registrar() async {
    try {
      final cred =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: pass.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
        "uid": cred.user!.uid,
        "email": email.text.trim(),
        "nombre": nombre.text.trim(),
        "rol": rol,
      });

      await redirPorRol();
    } catch (e) {
      setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Center(
      child: SizedBox(
        width: 350,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.local_fire_department, size: 80),
              const Text("PollosExpress",
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
              const SizedBox(height: 20),
              TextField(
                  controller: email,
                  decoration: const InputDecoration(labelText: "Correo")),
              const SizedBox(height: 10),
              TextField(
                controller: pass,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Contraseña"),
              ),
              if (registro) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: nombre,
                  decoration: const InputDecoration(labelText: "Nombre"),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField(
                  value: rol,
                  items: const [
                    DropdownMenuItem(value: "cliente", child: Text("Cliente")),
                    DropdownMenuItem(value: "admin", child: Text("Admin")),
                    DropdownMenuItem(value: "cocina", child: Text("Cocina")),
                    DropdownMenuItem(
                        value: "repartidor", child: Text("Repartidor")),
                  ],
                  onChanged: (v) => setState(() => rol = v!),
                ),
              ],
              const SizedBox(height: 20),
              if (error != null)
                Text(error!,
                    style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 10),
              FilledButton(
                  onPressed: registro ? registrar : login,
                  child: Text(registro ? "Registrarse" : "Ingresar")),
              TextButton(
                  onPressed: () => setState(() => registro = !registro),
                  child: Text(registro
                      ? "¿Ya tienes cuenta? Inicia sesión"
                      : "¿No tienes cuenta? Regístrate"))
            ],
          ),
        ),
      ),
    ));
  }
}
