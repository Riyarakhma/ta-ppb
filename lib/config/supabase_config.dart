import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // 🔥 GANTI DENGAN API KEY KAMU!
  static const String supabaseUrl = 'https://tlzbggomttqeikjvzceb.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRsemJnZ29tdHRxZWlranZ6Y2ViIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ0NDI2OTQsImV4cCI6MjA4MDAxODY5NH0.-A5hX8ZOuzHnpSDn1mv0RgW8yT_rIptXCy7F1DDTdgs';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
