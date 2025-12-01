import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseSeeder {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Future<void> seedAll() async {
    final batch = db.batch();

    // -------------------------------------------------------
    // 1. CATEGORÍAS
    // -------------------------------------------------------
    final categorias = [
      "Pollo a la brasa",
      "Al spiedo",
      "Combos",
      "Bebidas"
    ];

    for (var cat in categorias) {
      final ref = db.collection("categorias").doc();
      batch.set(ref, {"nombre": cat});
    }

    // -------------------------------------------------------
    // 2. MENÚ COMPLETO
    // -------------------------------------------------------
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

    // -------------------------------------------------------
    // 3. CUPONES
    // -------------------------------------------------------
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

    // -------------------------------------------------------
    // 4. ROLES (INFO REFERENCIAL)
    // -------------------------------------------------------
    final roles = db.collection("roles");
    final rolesList = ["admin", "cliente", "cocina", "repartidor"];

    for (var r in rolesList) {
      batch.set(roles.doc(r), {"nombre": r});
    }

    // -------------------------------------------------------
    // 5. USUARIOS BASE (AUTOCREACIÓN)
    // -------------------------------------------------------
    await _crearUsuario("admin@pollos.com", "123456", "Administrador", "admin");
    await _crearUsuario("cocina@pollos.com", "123456", "Cocinero", "cocina");
    await _crearUsuario("driver@pollos.com", "123456", "Repartidor", "repartidor");

    // -------------------------------------------------------
    // 6. ESTADOS de pedido
    // -------------------------------------------------------
    final estados = ["Pendiente", "En preparación", "Listo", "En ruta", "Entregado"];
    final estadosRef = db.collection("estado_pedido");

    for (var e in estados) {
      batch.set(estadosRef.doc(), {"estado": e});
    }

    // -------------------------------------------------------
    // 7. Ventanas Horarias
    // -------------------------------------------------------
    final horas = ["12:00 - 1:00 PM", "1:00 - 2:00 PM", "7:00 - 8:00 PM", "8:00 - 9:00 PM"];
    final horarios = db.collection("horarios");

    for (var h in horas) {
      batch.set(horarios.doc(), {"rango": h, "activo": true});
    }

    // -------------------------------------------------------
    // 8. Pedido DEMO
    // -------------------------------------------------------
    final pedidoDemo = db.collection("orders").doc();
    batch.set(pedidoDemo, {
      "clienteId": "demo",
      "items": [
        {"nombre": "Combo Familiar", "cantidad": 1, "precio": 69.9}
      ],
      "total": 69.9,
      "status": "Pendiente",
      "createdAt": Timestamp.now(),
      "metodo": "delivery",
      "direccion": "Av. Siempre Viva 123",
    });

    // -------------------------------------------------------
    // EJECUTAR TODO
    // -------------------------------------------------------
    await batch.commit();
  }

  // Crear usuario automáticamente
  Future<void> _crearUsuario(
      String email, String password, String nombre, String rol) async {
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email, password: password);

      await db.collection("users").doc(cred.user!.uid).set({
        "uid": cred.user!.uid,
        "email": email,
        "nombre": nombre,
        "rol": rol,
      });
    } catch (_) {
      // Evitar errores si ya existe
    }
  }
}
