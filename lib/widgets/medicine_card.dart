import 'package:flutter/material.dart';
import '../models/medicine_model.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;

  MedicineCard({required this.medicine});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: ListTile(
        title: Text(medicine.name),
        subtitle: Text(
            "${medicine.company} | Rs.${medicine.price} | Qty: ${medicine.quantity}"),
      ),
    );
  }
}