import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/medicine_model.dart';

class MedicineService {
  static final client = Supabase.instance.client;

  // ✅ ADD
  static Future<void> addMedicine(Medicine med) async {
    print("📤 Adding medicine: ${med.toMap()}");

    await client.from('medicines').insert(med.toMap());

    print("✅ Insert success");
  }

  // ✅ GET
  static Future<List<Medicine>> getMedicines() async {
    print("📥 Fetching medicines...");

    final data = await client.from('medicines').select();

    print("📦 Data received: $data");

    return data.map<Medicine>((e) => Medicine.fromMap(e)).toList();
  }

  // ✅ DELETE
  static Future<void> deleteMedicine(String id) async {
    print("🗑 Deleting ID: $id");

    if (id.isEmpty) {
      throw Exception("Invalid ID");
    }

    await client.from('medicines').delete().eq('id', id);

    print("✅ Delete success");
  }

  // ✅ UPDATE (FIXED ERROR HERE)
  static Future<void> updateMedicine(Medicine med) async {
    print("🔄 Updating medicine...");

    final id = med.id;

    if (id == null) {
      throw Exception("❌ ID is null, cannot update");
    }

    print("📌 Updating ID: $id");
    print("📦 New Data: ${med.toMap()}");

    await client
        .from('medicines')
        .update(med.toMap())
        .eq('id', id); // ✅ FIXED (no error now)

    print("✅ Update success");
  }
}