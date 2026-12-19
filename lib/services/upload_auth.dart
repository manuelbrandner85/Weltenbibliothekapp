import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart' show ensureAnonymousSession;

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

/// Header with the sign-in for every worker request that acts for the
/// person (chat, notifications, push, profile, progress, invitations).
/// The worker takes the person only from this token, never from an id in
/// the request. Creates the anonymous sign-in first when there is none yet
/// (for example after a start without internet) and renews an expired token.
/// Empty when that is not possible; the worker then answers 401.
Future<Map<String, String>> identityHeaders() async {
  try {
    final auth = Supabase.instance.client.auth;
    if (auth.currentUser == null) {
      await ensureAnonymousSession(maxAttempts: 1);
    }
    var session = auth.currentSession;
    if (session != null && session.isExpired) {
      try {
        final renewed =
            await auth.refreshSession().timeout(const Duration(seconds: 8));
        session = renewed.session ?? session;
      } catch (_) {
        // Keep the old token; the worker answers 401 if it is too old.
      }
    }
    final token = session?.accessToken;
    return {if (token != null && token.isNotEmpty) 'X-Supabase-Token': token};
  } catch (_) {
    // Supabase ist noch nicht initialisiert.
    return const {};
  }
}
