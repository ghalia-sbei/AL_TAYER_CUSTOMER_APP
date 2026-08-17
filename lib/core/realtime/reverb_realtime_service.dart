import 'dart:async';
import 'dart:convert';

import 'package:al_tayer_customer_app/core/constants/reverb_config.dart';
import 'package:al_tayer_customer_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:al_tayer_customer_app/features/tracking_order/data/models/driver_location_updated_event.dart';
import 'package:al_tayer_customer_app/features/tracking_order/data/models/order_driver_cancelled_retrying_event.dart';
import 'package:al_tayer_customer_app/features/tracking_order/data/models/order_status_changed_event.dart';
import 'package:al_tayer_customer_app/features/tracking_order/data/models/order_stop_updated_event.dart';
import 'package:dart_pusher_channels/dart_pusher_channels.dart';
import 'package:flutter/foundation.dart';

/// Customer-side Reverb client on `private-App.Models.User.{customerId}`.
///
/// Wire frames put a **JSON string** in `data`; we double-decode that string
/// into the flat payload objects documented by the backend.
///
/// Use [retain]/[release] so leaving a screen does not tear down a shared
/// connection that another listener may still need.
class ReverbRealtimeService {
  ReverbRealtimeService(this._localDataSource);

  final AuthLocalDataSource _localDataSource;

  PusherChannelsClient? _client;
  PrivateChannel? _channel;
  StreamSubscription<void>? _connectionSubs;
  final _eventSubs = <StreamSubscription<ChannelReadEvent>>[];

  final _locationController =
      StreamController<DriverLocationUpdatedEvent>.broadcast();
  final _statusController =
      StreamController<OrderStatusChangedEvent>.broadcast();
  final _stopController =
      StreamController<OrderStopUpdatedEvent>.broadcast();
  final _driverCancelledRetryingController =
      StreamController<OrderDriverCancelledRetryingEvent>.broadcast();

  int? _subscribedCustomerId;
  int _retainCount = 0;
  bool _disposed = false;

  Stream<DriverLocationUpdatedEvent> get driverLocationUpdates =>
      _locationController.stream;

  Stream<OrderStatusChangedEvent> get orderStatusChanges =>
      _statusController.stream;

  Stream<OrderStopUpdatedEvent> get orderStopUpdates => _stopController.stream;

  Stream<OrderDriverCancelledRetryingEvent> get driverCancelledRetrying =>
      _driverCancelledRetryingController.stream;

  /// Keeps the shared socket alive while at least one screen is listening.
  Future<void> retain(int customerId) async {
    if (_disposed) return;
    _retainCount++;
    await subscribeToCustomerChannel(customerId);
  }

  /// Drops one retain. Disconnects only when no retainers remain.
  Future<void> release() async {
    if (_retainCount > 0) _retainCount--;
    if (_retainCount == 0) {
      await unsubscribe();
    }
  }

  Future<void> subscribeToCustomerChannel(int customerId) async {
    if (_disposed) return;
    if (_subscribedCustomerId == customerId &&
        _client != null &&
        _channel != null) {
      return;
    }

    await unsubscribe(clearRetain: false);
    if (_disposed) return;

    final token = await _localDataSource.getAccessToken();
    if (token == null || token.isEmpty) {
      debugPrint('Reverb: missing customer access token');
      return;
    }

    final options = PusherChannelsOptions.fromHost(
      scheme: ReverbConfig.wsScheme,
      host: ReverbConfig.host,
      port: ReverbConfig.port,
      key: ReverbConfig.appKey,
    );

    final client = PusherChannelsClient.websocket(
      options: options,
      connectionErrorHandler: (exception, trace, refresh) {
        debugPrint('Reverb connection error: $exception');
        refresh();
      },
    );

    final channelName = ReverbConfig.privateUserChannel(customerId);
    final channel = client.privateChannel(
      channelName,
      authorizationDelegate:
          EndpointAuthorizableChannelTokenAuthorizationDelegate
              .forPrivateChannel(
        authorizationEndpoint: ReverbConfig.broadcastingAuthUri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );

    _client = client;
    _channel = channel;
    _subscribedCustomerId = customerId;

    _connectionSubs = client.onConnectionEstablished.listen((_) {
      channel.subscribeIfNotUnsubscribed();
    });

    _eventSubs.addAll([
      channel
          .bind(ReverbConfig.driverLocationUpdatedEvent)
          .listen(_onLocationEvent),
      channel
          .bind(ReverbConfig.orderStatusChangedEvent)
          .listen(_onStatusEvent),
      channel.bind(ReverbConfig.orderStopUpdatedEvent).listen(_onStopEvent),
      channel
          .bind(ReverbConfig.orderDriverCancelledRetryingEvent)
          .listen(_onDriverCancelledRetryingEvent),
    ]);

    debugPrint('Reverb: connecting to $channelName');
    await client.connect();
  }

  void _onLocationEvent(ChannelReadEvent event) {
    final map = decodeReverbData(event.data);
    if (map == null) return;
    try {
      final parsed = DriverLocationUpdatedEvent.fromJson(map);
      if (parsed.orderId <= 0) return;
      if (!_locationController.isClosed) {
        _locationController.add(parsed);
      }
    } catch (e, st) {
      debugPrint('Reverb: failed to parse location event: $e\n$st');
    }
  }

  void _onStatusEvent(ChannelReadEvent event) {
    final map = decodeReverbData(event.data);
    if (map == null) return;
    try {
      final parsed = OrderStatusChangedEvent.fromJson(map);
      if (parsed.orderId <= 0 || parsed.status.isEmpty) return;
      debugPrint(
        'Reverb: order.status.changed order=${parsed.orderId} '
        'status=${parsed.status}',
      );
      if (!_statusController.isClosed) {
        _statusController.add(parsed);
      }
    } catch (e, st) {
      debugPrint('Reverb: failed to parse status event: $e\n$st');
    }
  }

  void _onStopEvent(ChannelReadEvent event) {
    final map = decodeReverbData(event.data);
    if (map == null) return;
    try {
      final parsed = OrderStopUpdatedEvent.fromJson(map);
      if (parsed.orderId <= 0) return;
      if (!_stopController.isClosed) {
        _stopController.add(parsed);
      }
    } catch (e, st) {
      debugPrint('Reverb: failed to parse stop event: $e\n$st');
    }
  }

  void _onDriverCancelledRetryingEvent(ChannelReadEvent event) {
    final map = decodeReverbData(event.data);
    if (map == null) return;
    try {
      final parsed = OrderDriverCancelledRetryingEvent.fromJson(map);
      if (parsed.orderId <= 0) return;
      if (!_driverCancelledRetryingController.isClosed) {
        _driverCancelledRetryingController.add(parsed);
      }
    } catch (e, st) {
      debugPrint('Reverb: failed to parse cancelled_retrying: $e\n$st');
    }
  }

  /// Decodes Pusher/Reverb `data`, which is often a **JSON string** that needs
  /// a second parse (same as Echo's double-parse).
  @visibleForTesting
  static Map<String, dynamic>? decodeReverbData(dynamic data) {
    var current = data;
    // Wire: data is a JSON-encoded string; some clients may already decode once.
    for (var i = 0; i < 2; i++) {
      if (current is Map<String, dynamic>) return current;
      if (current is Map) return Map<String, dynamic>.from(current);
      if (current is! String) return null;
      final trimmed = current.trim();
      if (trimmed.isEmpty) return null;
      current = jsonDecode(trimmed);
    }
    if (current is Map<String, dynamic>) return current;
    if (current is Map) return Map<String, dynamic>.from(current);
    return null;
  }

  Future<void> unsubscribe({bool clearRetain = true}) async {
    if (clearRetain) _retainCount = 0;

    for (final sub in _eventSubs) {
      await sub.cancel();
    }
    _eventSubs.clear();

    await _connectionSubs?.cancel();
    _connectionSubs = null;

    try {
      _channel?.unsubscribe();
    } catch (_) {}
    _channel = null;

    try {
      _client?.dispose();
    } catch (_) {}
    _client = null;
    _subscribedCustomerId = null;
  }

  Future<void> dispose() async {
    _disposed = true;
    await unsubscribe();
    await _locationController.close();
    await _statusController.close();
    await _stopController.close();
    await _driverCancelledRetryingController.close();
  }
}
