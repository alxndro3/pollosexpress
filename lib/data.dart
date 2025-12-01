import 'package:cloud_firestore/cloud_firestore.dart';

final db = FirebaseFirestore.instance;

List<Map<String, dynamic>> carrito = [];

Stream<QuerySnapshot<Map<String, dynamic>>> menuStream(String categoria) {
  return db
      .collection("menu_items")
      .where("categoria", isEqualTo: categoria)
      .where("activo", isEqualTo: true)
      .snapshots();
}

Stream<QuerySnapshot<Map<String, dynamic>>> pedidosCliente(String uid) {
  return db
      .collection("orders")
      .where("clienteId", isEqualTo: uid)
      .orderBy("createdAt", descending: true)
      .snapshots();
}

Stream<QuerySnapshot<Map<String, dynamic>>> cocinaStream() {
  return db
      .collection("orders")
      .where("status", whereIn: ["Pendiente", "En preparación"])
      .snapshots();
}

Stream<QuerySnapshot<Map<String, dynamic>>> repartidorStream(String uid) {
  return db
      .collection("orders")
      .where("driverId", isEqualTo: uid)
      .where("status", isEqualTo: "En ruta")
      .snapshots();
}

Stream<QuerySnapshot<Map<String, dynamic>>> ventasHoyStream() {
  final hoy = DateTime.now();
  final inicio = DateTime(hoy.year, hoy.month, hoy.day);

  return db
      .collection("orders")
      .where("createdAt",
          isGreaterThanOrEqualTo: Timestamp.fromDate(inicio))
      .snapshots();
}

Future<Map<String, dynamic>?> validarCupon(String codigo) async {
  final q = await db
      .collection("promos")
      .where("codigo", isEqualTo: codigo.toUpperCase())
      .where("activo", isEqualTo: true)
      .limit(1)
      .get();
  return q.docs.isEmpty ? null : q.docs.first.data();
}

// SEED COMPLETO
Future<void> seedPollosExpress() async {
  final batch = db.batch();

  final menu = db.collection("menu_items");

  final items = [
    {
      "nombre": "Pollo a la brasa entero",
      "categoria": "Pollo a la brasa",
      "precio": 55.0,
      "descripcion": "Pollo entero + papas + ensalada",
      "activo": true,
      "variantes": []
    },
    {
      "nombre": "¼ Pollo a la brasa",
      "categoria": "Pollo a la brasa",
      "precio": 18.0,
      "descripcion": "Porción + papas + ensalada",
      "activo": true,
      "variantes": []
    },
    {
      "nombre": "Combo Familiar",
      "categoria": "Combos",
      "precio": 69.9,
      "descripcion": "1 pollo + papas + ensalada + gaseosa",
      "activo": true,
      "variantes": [
        {"nombre": "Clásico", "precioExtra": 0.0},
        {"nombre": "Con chorizo", "precioExtra": 5.0}
      ]
    },
    {
      "nombre": "Combo Ejecutivo",
      "categoria": "Combos",
      "precio": 22.9,
      "descripcion": "¼ pollo + papas + ensalada + bebida",
      "activo": true,
      "variantes": []
    },
    {
      "nombre": "Pollo al Spiedo",
      "categoria": "Al spiedo",
      "precio": 48.0,
      "descripcion": "Pollo entero al spiedo con papas",
      "activo": true,
      "variantes": []
    },
    {
      "nombre": "Inca Kola 1.5L",
      "categoria": "Bebidas",
      "precio": 8.5,
      "descripcion": "Bebida familiar",
      "activo": true,
      "variantes": []
    },
  ];

  for (var i in items) {
    batch.set(menu.doc(), i);
  }

  final promos = db.collection("promos");

  batch.set(promos.doc(), {
    "codigo": "POLLO10",
    "descripcion": "10% de descuento",
    "tipo": "porcentaje",
    "valor": 10,
    "activo": true,
    "minimo": 50.0
  });

  batch.set(promos.doc(), {
    "codigo": "DESCUENTO5",
    "descripcion": "S/5 de descuento",
    "tipo": "monto",
    "valor": 5,
    "activo": true,
    "minimo": 20.0
  });

  await batch.commit();
}
