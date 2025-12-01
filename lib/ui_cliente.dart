import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'data.dart';

class ClienteHome extends StatefulWidget {
  const ClienteHome({super.key});

  @override
  State<ClienteHome> createState() => _ClienteHomeState();
}

class _ClienteHomeState extends State<ClienteHome> {
  int index = 0;
  String categoria = "Pollo a la brasa";

  final categorias = const [
    "Pollo a la brasa",
    "Al spiedo",
    "Combos",
    "Bebidas"
  ];

  void cerrarSesion() async {
    carrito.clear();               // Limpia carrito
    await FirebaseAuth.instance.signOut();

    // Redirige al login y elimina el historial
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      menuView(),
      carritoView(),
      Center(
        child: FilledButton(
          onPressed:
              carrito.isEmpty ? null : () => Navigator.pushNamed(context, "/checkout"),
          child: const Text("Hacer pedido"),
        ),
      )
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("PollosExpress"),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: "Mis pedidos",
            onPressed: () => Navigator.pushNamed(context, "/pedidos"),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Cerrar sesión",
            onPressed: cerrarSesion,     // ← CORREGIDO
          )
        ],
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.restaurant), label: "Menú"),
          NavigationDestination(icon: Icon(Icons.shopping_cart), label: "Carrito"),
          NavigationDestination(icon: Icon(Icons.delivery_dining), label: "Pedir"),
        ],
      ),
    );
  }

  // -------------------------------
  //   MENÚ
  // -------------------------------
  Widget menuView() {
    return Column(
      children: [
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categorias.map((c) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: ChoiceChip(
                  label: Text(c),
                  selected: categoria == c,
                  onSelected: (_) => setState(() => categoria = c),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream: menuStream(categoria),
            builder: (_, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snap.data!.docs;

              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final d = docs[i].data();

                  // PROTECCIÓN CONTRA NULOS
                  final nombre = (d["nombre"] ?? "Sin nombre").toString();
                  final descripcion = (d["descripcion"] ?? "").toString();
                  final precio = (d["precio"] ?? 0).toDouble();

                  return Card(
                    child: ListTile(
                      title: Text(nombre),
                      subtitle: Text(descripcion),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("S/ $precio"),
                          FilledButton(
                            onPressed: () {
                              carrito.add({
                                "nombre": nombre,
                                "precio": precio,
                                "cantidad": 1,
                                "variante": "",
                              });
                              setState(() {});
                            },
                            child: const Text("Añadir"),
                          )
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // -------------------------------
  //    CARRITO
  // -------------------------------
  Widget carritoView() {
    return carrito.isEmpty
        ? const Center(child: Text("Carrito vacío"))
        : ListView.builder(
            itemCount: carrito.length,
            itemBuilder: (_, i) {
              final c = carrito[i];
              return Card(
                child: ListTile(
                  title: Text(c["nombre"]),
                  trailing: Text("S/ ${c["precio"]}"),
                ),
              );
            },
          );
  }
}
