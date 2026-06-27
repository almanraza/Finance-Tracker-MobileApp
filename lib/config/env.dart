/// ─── Environment Configuration ────────────────────────────────────────────
/// 
/// LOCAL DEV (Android emulator):
///   _env = Env.local
///   10.0.2.2 maps to your PC's localhost from the Android emulator
///
/// LOCAL DEV (physical device on same WiFi):
///   _env = Env.device
///   Set _deviceIp to your PC's local IP (run `ipconfig` on Windows)
///
/// PRODUCTION (Railway):
///   _env = Env.production
///   Set _railwayUrl to your Railway deployment URL
///
enum Env { local, device, production }

class AppConfig {
  // ── Change this one line to switch environments ───────────────────────────
  
  static const _env = Env.production;

  // ── Your Railway backend URL (set after deploying) ────────────────────────
static const _railwayUrl = 'https://finance-tracker-production-e965.up.railway.app';

  // ── Your PC's local IP for physical device testing ────────────────────────
  static const _deviceIp = '192.168.1.100'; // run `ipconfig` to find yours

  // ── Resolved base URL ─────────────────────────────────────────────────────
  static String get baseUrl {
    switch (_env) {
      case Env.local:
        return 'http://10.0.2.2:8000/api/v1';   // Android emulator → localhost
      case Env.device:
        return 'http://$_deviceIp:8000/api/v1';  // Physical device
      case Env.production:
        return '$_railwayUrl/api/v1';             // Railway
    }
  }

  static bool get isProduction => _env == Env.production;
}
