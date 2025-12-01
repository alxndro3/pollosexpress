import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'data.dart';

class PedidosScreen extends StatelessWidget {
  const PedidosScreen({super.key});

  Color estadoColor(String e) {
    switch (e) {
      case "Pendiente":
        return Colors.orange;
      case "En preparación":
        return Colors.blue;
      case "En ruta":
        return Colors.purple;
      case "Entregado":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Mis Pedidos")),
      body: StreamBuilder(
        stream: pedidosCliente(uid),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No tienes pedidos"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i].data();
              final estado = d['status'];
              return Card(
                child: ListTile(
                  title: Text("Pedido ${docs[i].id}"),
                  subtitle: Text("Estado: $estado"),
                  trailing: Icon(Icons.circle, color: estadoColor(estado)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
