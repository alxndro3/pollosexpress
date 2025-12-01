import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RepartidorPanel extends StatelessWidget {
  const RepartidorPanel({super.key});

  Future<void> cerrarSesion(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    // Redirige al login limpiando historial
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Repartidor"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Cerrar sesión",
            onPressed: () => cerrarSesion(context),
          )
        ],
      ),

      body: StreamBuilder(
        stream: repartidorStream(uid),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("Sin pedidos asignados"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i].data();

              return Card(
                child: ListTile(
                  title: Text("Pedido ${docs[i].id}"),
                  subtitle: Text("Cliente: ${d['clienteEmail']}"),
                  trailing: FilledButton(
                    onPressed: () => entregar(docs[i].id),
                    child: const Text("Entregar"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> entregar(String id) async {
    await FirebaseFirestore.instance.collection("orders").doc(id).update({
      "status": "Entregado",
      "deliveredAt": FieldValue.serverTimestamp(),
    });
  }
}
