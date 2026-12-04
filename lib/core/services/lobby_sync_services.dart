import 'dart:async';
import 'dart:developer';

import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';

class LobbySyncService {
  LobbySyncService(this._repository);

  final SupabaseRoomRepository _repository;

  StreamSubscription<int>? _subscription;

  void start({
    required String roomId,
    required int currentRevision,
    required Future<void> Function() onRevisionChanged,
  }) {
    stop();

    try {
      _subscription = _repository
          .watchLobbyRevision(roomId: roomId)
          .listen(
            (revision) async {
              if (revision > currentRevision) {
                try {
                  await onRevisionChanged();
                } catch (e, stackTrace) {
                  log(
                    'LobbySyncService.onRevisionChanged failed: $e',
                    stackTrace: stackTrace,
                  );
                }
              }
            },
            onError: (Object e, StackTrace stackTrace) {
              log(
                'LobbySyncService.watchLobbyRevision error: $e',
                stackTrace: stackTrace,
              );
            },
          );
    } catch (e, stackTrace) {
      log('LobbySyncService.start failed: $e', stackTrace: stackTrace);
    }
  }

  void stop() {
    try {
      _subscription?.cancel();
    } catch (e, stackTrace) {
      log('LobbySyncService.stop failed: $e', stackTrace: stackTrace);
    } finally {
      _subscription = null;
    }
  }

  void dispose() {
    stop();
  }
}
