import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static Future<void> init() async {
    await Supabase.initialize(
      url: 'https://uupgnoiciinibjssiuia.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV1cGdub2ljaWluaWJqc3NpdWlhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzUxNDU2MzIsImV4cCI6MjA5MDcyMTYzMn0.-LqbgvME_Zf1Nn-TUXHThKyRsyJ4AxVxHJpEqy_D_gE',
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}