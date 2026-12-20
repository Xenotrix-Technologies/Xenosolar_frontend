import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:xeno_crm_flutter/application/notifications/notification_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/notifications/models/notification_dto.dart';

class SocketService {
  final StorageService _storageService;
  NotificationBloc? _notificationBloc;
  io.Socket? socket;

  SocketService(this._storageService);

  void attachBloc(NotificationBloc bloc) {
    _notificationBloc = bloc;
  }

  Future<void> initSocket() async {
    final String token = _storageService.token;
    final String userId = _storageService.userId;

    if (socket != null && socket!.connected) {
      log('Socket is already initialized and connected');
      return;
    }

    final optionsBuilder = io.OptionBuilder()
        .enableReconnection()
        .setReconnectionDelay(1)
        .enableForceNew()
        .setPath('/socket.io/');

    if (kIsWeb) {
      optionsBuilder
          .setTransports(['websocket', 'polling'])
          .setQuery({'token': token, 'userId': userId});
    } else {
      optionsBuilder.setTransports(['websocket']).setExtraHeaders({
        'Authorization': 'Bearer $token',
        'ngrok-skip-browser-warning': 'true',
        'Connection': 'upgrade',
        'Upgrade': 'websocket',
      });
    }

    final serverUrl = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1)
        : ApiConfig.baseUrl;
    socket = io.io(serverUrl, optionsBuilder.build());
    socket?.connect();

    socket?.on('error', (error) {
      log('❌ Socket Error: $error');
    });

    socket?.onConnect((_) {
      log('✅ SUCCESS: Socket connected successfully for userId: $userId');

      socket?.on('user_registered', (data) {
        log('🎯 User successfully registered: $data');
      });

      socket?.emit("authenticate", {
        "userId": userId,
        "token": token,
      });

      socket?.emit('register_user', {"userId": userId});

      _listenNotificationList(userId);
    });

    socket?.on('connect_error', (error) => log('❌ Connection Error: $error'));
    socket?.on(
        'connect_timeout', (timeout) => log('⏰ Connection Timeout: $timeout'));
    socket?.onConnectError((err) => log('❌ Connect Error: $err'));
    socket?.onError((err) => log('❌ Error: $err'));
    socket?.onDisconnect((_) => log('🔌 Disconnect'));
    socket?.on('connecting', (_) => log('🔄 Connecting...'));
    socket?.on('connect_failed', (_) => log('❌ Connect Failed'));

    await Future.delayed(const Duration(seconds: 4), () {
      if (socket?.connected == false) {
        log('❌ Socket failed to connect after timeout');
      }
    });
  }

  void _listenNotificationList(String userId) {
    socket?.off("notification");
    socket?.off('user-$userId');
    socket?.off("all_notification");
    socket?.off("user_notification");

    socket?.on('user_notification', (data) {
      try {
        if (data is Map<String, dynamic>) {
          if (data.containsKey('Total_Count') &&
              data.containsKey('transformedResults')) {
            final totalCount = data['Total_Count'] as int? ?? 0;
            final transformedResults =
                data['transformedResults'] as List<dynamic>?;

            if (transformedResults != null) {
              final notifications = transformedResults
                  .map((item) => NotificationDto.fromJson(item, {}).toEntity())
                  .toList();

              _notificationBloc
                  ?.add(SetNotificationsEvent(notifications, totalCount));
            }
          } else if (data.containsKey('notification')) {
            socket?.emit('get_user_notifications', {'userId': userId});
          }
        }
      } catch (e, stackTrace) {
        log('❌ Error processing user_notification: $e');
        log('📍 Stack trace: $stackTrace');
      }
    });

    socket?.on('notification', (payload) {
      try {
        socket?.emit('register_user', {"userId": userId});
        socket?.emit('get_user_notifications', {'userId': userId});
      } catch (e) {
        log('❌ Error processing notification event: $e');
      }
    });
  }

  void readNotification({int? id}) {
    final String userId = _storageService.userId;

    socket?.emit(
        "read_notification", {"notification_id": id ?? 0, "user_id": userId});

    if (id == 0) {
      _notificationBloc?.add(const MarkAllNotificationsReadEvent());
    } else if (id != null) {
      _notificationBloc?.add(MarkNotificationReadEvent(id.toString()));
    }
  }

  void getNotifications() {
    final String userId = _storageService.userId;
    socket?.emit('get_user_notifications', {'userId': userId});
  }

  void sendNotification({int? id}) {
    socket?.emit("notification");
  }

  void disconnect() {
    socket?.disconnect();
    socket = null;
  }
}
