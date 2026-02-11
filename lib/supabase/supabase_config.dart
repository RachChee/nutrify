import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://ziuxgefjcgqvzisfhirz.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InppdXhnZWZqY2dxdnppc2ZoaXJ6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzAxMDk2NTIsImV4cCI6MjA4NTY4NTY1Mn0.VsQ4dv5GTveRx6jyKNQzs2JbWkqqkRmovGJIa9B3sz0';
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }
}

// Helper to get Supabase client
final supabase = Supabase.instance.client;