/// Solo llaves PÚBLICAS (anon). Nunca service_role aquí.
/// Reemplaza estos valores cuando tengas tu proyecto Supabase,
/// o pásalos en build: --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://swwnricktlifihrqptam.supabase.co',
  );

  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_U4MEziGPUXAcVHlkNZu8iw_iE96GKre',
  );
}
