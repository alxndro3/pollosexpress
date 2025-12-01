import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'data.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String metodo = "Delivery";
  String ventana = "Lo antes posible";

  final direccionCtrl = TextEditingController();
  final codigoPromoCtrl = TextEditingController();

  double descuento = 0;
  Map<String, dynamic>? promo;

  double get subtotal =>
      carrito.fold(0, (p, i) => p + (i['precio'] as double));

  @override
  Widget build(BuildContext context) {
    final total = (subtotal - descuento).clamp(0, 9999.0);

    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Método",
                style: TextStyle(fontWeight: FontWeight.bold)),
            SegmentedButton(
              segments: const [
                ButtonSegment(value: "Delivery", label: Text("Delivery")),
                ButtonSegment(value: "Recojo", label: Text("Recojo")),
              ],
              selected: {metodo},
              onSelectionChanged: (v) =>
                  setState(() => metodo = v.first),
            ),
            const SizedBox(height: 14),

            if (metodo == "Delivery") ...[
              TextField(
                  controller: direccionCtrl,
                  decoration:
                      const InputDecoration(label: Text("Dirección"))),
              const SizedBox(height: 14),
            ],

            const Text("Ventana horaria",
                style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButtonFormField(
                value: ventana,
                items: const [
                  "Lo antes posible",
                  "12:00 - 12:30",
                  "12:30 - 13:00",
                  "13:00 - 13:30",
                ]
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => ventana = v!)),
            const SizedBox(height: 14),

            // CUPONES
            const Text("Cupón",
                style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Expanded(
                    child: TextField(
                  controller: codigoPromoCtrl,
                  decoration:
                      const InputDecoration(label: Text("Código")),
                )),
                IconButton(
                    onPressed: aplicarCupon,
                    icon: const Icon(Icons.check)),
              ],
            ),
            const SizedBox(height: 10),

            Text("Subtotal: S/ ${subtotal.toStringAsFixed(2)}"),
            Text("Descuento: S/ ${descuento.toStringAsFixed(2)}"),
            Text("Total: S/ ${total.toStringAsFixed(2)}",
                style:
                    const TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 20),
            FilledButton(
                onPressed: confirmarPedido,
                child: const Text("Confirmar pedido"))
          ],
        ),
      ),
    );
  }

  Future<void> aplicarCupon() async {
    final data =
        await validarCupon(codigoPromoCtrl.text.trim());
    if (data == null) {
      setState(() {
        descuento = 0;
        promo = null;
      });
      return;
    }

    double desc = 0;
    if (data['tipo'] == 'porcentaje') {
      desc = subtotal * (data['valor'] / 100);
    } else {
      desc = data['valor'] + 0.0;
    }

    setState(() {
      descuento = desc;
      promo = data;
    });
  }

  Future<void> confirmarPedido() async {
    final user = FirebaseAuth.instance.currentUser!;
    await FirebaseFirestore.instance.collection("orders").add({
      "clienteId": user.uid,
      "clienteEmail": user.email,
      "createdAt": FieldValue.serverTimestamp(),
      "deliveryMethod": metodo,
      "address": metodo == "Delivery" ? direccionCtrl.text.trim() : "",
      "timeWindow": ventana,
      "status": "Pendiente",
      "items": carrito,
      "subtotal": subtotal,
      "descuento": descuento,
      "total": subtotal - descuento,
      "promo": promo?['codigo'] ?? "",
      "driverId": "",
      "prepStartAt": null,
      "prepEndAt": null,
      "deliveredAt": null
    });

    carrito.clear();
    if (mounted) {
      Navigator.pushReplacementNamed(context, "/pedidos");
    }
  }
}
