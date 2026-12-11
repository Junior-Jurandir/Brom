/// Public Supabase client configuration (no secret keys in client bundle).
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://llbodntibjaasitsfook.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_RIGirR3gU7rkz9oEugQ6TA_VA52a6kU',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// Runtime flag set by [main] after [Supabase.initialize] succeeds.
  static bool isInitialized = false;
}
