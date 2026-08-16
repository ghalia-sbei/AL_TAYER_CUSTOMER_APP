import 'package:al_tayer_customer_app/core/constants/api_config.dart';

/// Laravel Reverb connection settings for the customer app.
///
/// Never put `REVERB_APP_SECRET` here — that stays on the backend only.
///
/// On a **real phone**, `localhost` points at the phone. Default host is
/// derived from [ApiConfig.baseUrl] (e.g. `10.208.112.116`). Override with
/// `--dart-define=REVERB_HOST=192.168.x.x` when needed.
class ReverbConfig {
  ReverbConfig._();

  static const String _hostOverride = String.fromEnvironment('REVERB_HOST');

  static const int port = int.fromEnvironment(
    'REVERB_PORT',
    defaultValue: 8201,
  );

  static const String appKey = String.fromEnvironment(
    'REVERB_APP_KEY',
    defaultValue: 'cy6tunpdtstxvv7hmock',
  );

  static const bool useTls = bool.fromEnvironment(
    'REVERB_USE_TLS',
    defaultValue: false,
  );

  /// WebSocket scheme (`ws` / `wss`). HTTP scheme in backend `.env` maps here.
  static String get wsScheme => useTls ? 'wss' : 'ws';

  /// Reachable host of the machine running Reverb (not `localhost` on device).
  static String get host {
    if (_hostOverride.isNotEmpty) return _hostOverride;
    return Uri.parse(ApiConfig.baseUrl).host;
  }

  /// `POST {API_BASE_URL}/broadcasting/auth` with the customer Bearer token.
  static Uri get broadcastingAuthUri =>
      Uri.parse('${ApiConfig.baseUrl}/broadcasting/auth');

  static String privateUserChannel(int customerId) =>
      'private-App.Models.User.$customerId';

  static const String driverLocationUpdatedEvent = 'driver.location.updated';
  static const String orderStatusChangedEvent = 'order.status.changed';
  static const String orderStopUpdatedEvent = 'order.stop.updated';
  static const String orderDriverCancelledRetryingEvent =
      'order.driver.cancelled_retrying';
}
