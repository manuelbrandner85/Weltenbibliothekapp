import 'package:supabase_flutter/supabase_flutter.dart';

/// Header, mit dem der Worker den Nutzer beim Hochladen prueft.
/// Leer ohne Supabase-Session, dann lehnt der Worker den Upload ab.
Map<String, String> uploadAuthHeaders() {
  try {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    return {if (token != null) 'X-Supabase-Token': token};
  } catch (_) {
    // Supabase ist noch nicht initialisiert.
    return const {};
  }
}
