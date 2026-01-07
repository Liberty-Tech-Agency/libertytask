/// Environment configuration for LibertyTask
abstract class EnvConfig {
  /// Supabase project URL
  static const String supabaseUrl = 'https://byqzttxyfuwnykbclffg.supabase.co';

  /// Supabase anonymous/public key
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ5cXp0dHh5ZnV3bnlrYmNsZmZnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcyMDE2NzksImV4cCI6MjA4Mjc3NzY3OX0.RCx5UNieJf_YA2ksMWA93Q4VrxuCqdiB6njEbidEMB0';

  /// Supabase is always configured
  static bool get isConfigured => true;
}
