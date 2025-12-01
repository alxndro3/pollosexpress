import 'package:flutter/material.dart';
import 'data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      menuCrud(),
      panelCocina(),
      dashboard(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin PollosExpress"),
        actions: [
          IconButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, "/login");
                }
              },
              icon: const Icon(Icons.logout))
        ],
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.restaurant), label: "Menú"),
            NavigationDestination(icon: Icon(Icons.kitchen), label: "Cocina"),
            NavigationDestination(icon: Icon(Icons.analytics), label: "Dashboard"),
          ]),
      floatingActionButton: index == 0
          ? FloatingActionButton(
              onPressed: () => abrirFormMenu(),
              child: const Icon(Icons.add))
          : null,
    );
  }

  // CRUD MENÚ
  Widget menuCrud() {
    return StreamBuilder(
      stream: db.collection("menu_items").snapshots(),
      builder: (_, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data!.docs;

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i].data();

            return Card(
              child: ListTile(
                title: Text(d["nombre"] ?? "Sin nombre"),
                subtitle:
                    Text("${d["categoria"] ?? 'Sin categoría'} – S/ ${d["precio"] ?? 0}"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => abrirFormMenu(id: docs[i].id, data: d)),
                    IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () =>
                            db.collection("menu_items").doc(docs[i].id).delete()),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void abrirFormMenu({String? id, Map<String, dynamic>? data}) {
    final nombre = TextEditingController(text: data?["nombre"]);
    final desc = TextEditingController(text: data?["descripcion"]);
    final precio = TextEditingController(text: data?["precio"]?.toString());
    String cat = data?["categoria"] ?? "Combos";
    bool activo = data?["activo"] ?? true;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(id == null ? "Nuevo plato" : "Editar plato"),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nombre,
                  decoration: const InputDecoration(label: Text("Nombre"))),
              const SizedBox(height: 8),
              TextField(
                  controller: desc,
                  decoration:
                      const InputDecoration(label: Text("Descripción"))),
              const SizedBox(height: 8),
              DropdownButtonFormField(
                  value: cat,
                  items: const [
                    DropdownMenuItem(
                        value: "Pollo a la brasa",
                        child: Text("Pollo a la brasa")),
                    DropdownMenuItem(value: "Al spiedo", child: Text("Al spiedo")),
                    DropdownMenuItem(value: "Combos", child: Text("Combos")),
                    DropdownMenuItem(value: "Bebidas", child: Text("Bebidas")),
                  ],
                  onChanged: (v) => cat = v!),
              const SizedBox(height: 8),
              TextField(
                controller: precio,
                decoration: const InputDecoration(label: Text("Precio")),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                  value: activo,
                  onChanged: (v) => activo = v,
                  title: const Text("Activo")),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar")),
          FilledButton(
              onPressed: () {
                final m = {
                  "nombre": nombre.text,
                  "descripcion": desc.text,
                  "categoria": cat,
                  "precio": double.tryParse(precio.text) ?? 0,
                  "activo": activo,
                };

                if (id == null) {
                  db.collection("menu_items").add(m);
                } else {
                  db.collection("menu_items").doc(id).update(m);
                }

                Navigator.pop(context);
              },
              child: const Text("Guardar"))
        ],
      ),
    );
  }

  // PANEL COCINA (MEJORADO + ASIGNACIÓN DE REPARTIDOR)
  Widget panelCocina() {
    return StreamBuilder(
      stream: cocinaStream(),
      builder: (_, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data!.docs;

        if (docs.isEmpty) {
          return const Center(child: Text("No hay pedidos en cocina"));
        }

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i].data();
            final id = docs[i].id;

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info del pedido
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Pedido $id",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text("Estado: ${d['status']}"),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Botones
                    Column(
                      children: [
                        SizedBox(
                          width: 100,
                          child: FilledButton(
                            onPressed: () {
                              db.collection("orders").doc(id).update({
                                "status": "En preparación",
                                "prepStartAt": FieldValue.serverTimestamp(),
                              });
                            },
                            child: const Text("Preparar"),
                          ),
                        ),
                        const SizedBox(height: 6),

                        SizedBox(
                          width: 100,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                            onPressed: () async {
                              // Marca como Listo
                              await db.collection("orders").doc(id).update({
                                "status": "Listo",
                                "prepEndAt": FieldValue.serverTimestamp(),
                              });

                              // Busca repartidor disponible
                              final rep = await db
                                  .collection("users")
                                  .where("rol", isEqualTo: "repartidor")
                                  .limit(1)
                                  .get();

                              if (rep.docs.isNotEmpty) {
                                final driverId = rep.docs.first.id;

                                // Asigna repartidor + En ruta
                                await db.collection("orders").doc(id).update({
                                  "driverId": driverId,
                                  "status": "En ruta",
                                });
                              }
                            },
                            child: const Text("Listo"),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // DASHBOARD
  Widget dashboard() {
    return StreamBuilder(
      stream: ventasHoyStream(),
      builder: (_, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data!.docs;

        double ventas = 0;
        int pedidos = docs.length;
        double tiempoPrep = 0;
        int countPrep = 0;

        for (final d in docs) {
          final data = d.data();
          ventas += (data["total"] ?? 0);
          final s = data["prepStartAt"] as Timestamp?;
          final e = data["prepEndAt"] as Timestamp?;
          if (s != null && e != null) {
            tiempoPrep += e.toDate().difference(s.toDate()).inMinutes.toDouble();
            countPrep++;
          }
        }

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              metric("Ventas hoy", "S/ ${ventas.toStringAsFixed(2)}"),
              metric("Pedidos hoy", "$pedidos"),
              metric(
                  "Tiempo promedio prep",
                  countPrep == 0
                      ? "N/A"
                      : "${(tiempoPrep / countPrep).toStringAsFixed(1)} min"),
              const SizedBox(height: 30),
              FilledButton(
                  onPressed: () async {
                    await seedPollosExpress();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Datos de prueba cargados 🔥")));
                    }
                  },
                  child: const Text("Cargar datos demo"))
            ],
          ),
        );
      },
    );
  }

  Widget metric(String titulo, String valor) {
    return Card(
      child: ListTile(
        title: Text(titulo),
        trailing:
            Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
