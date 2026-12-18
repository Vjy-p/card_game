import 'dart:async';

import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/core/services/lobby_sync_services.dart';
import 'package:card_game/features/online/room/repositories/online_game_services.dart';
import 'package:card_game/features/online/room/repositories/supabase_room_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _ThrowingSupabaseClient extends Fake implements SupabaseClient {
  @override
  PostgrestFilterBuilder<T> rpc<T>(
    String fn, {
    Map<String, dynamic>? params,
    dynamic get = false,
  }) {
    throw StateError('Simulated RPC failure for $fn');
  }

  @override
  SupabaseQueryBuilder from(String table) {
    throw StateError('Simulated table stream failure for $table');
  }
}

class _ErrorStreamRoomRepository extends Fake implements SupabaseRoomRepository {
  final controller = StreamController<int>.broadcast();

  @override
  Stream<int> watchLobbyRevision({required String roomId}) => controller.stream;

  void dispose() {
    controller.close();
  }
}

void main() {
  setUp(() {
    Get.testMode = true;
    CommonServices.setMockStorage();
  });

  tearDown(() {
    CommonServices.setMockStorage();
    Get.reset();
  });

  test('CommonServices handles non-string stored values safely', () async {
    CommonServices.setMockStorage({'userName': 123, 'userId': null});
    expect(CommonServices.getUserName(), '123');
    expect(CommonServices.getUserId(), '');
    expect(CommonServices.getEmail(), '');

    await CommonServices.setUser(
      userName: 'Alex',
      userId: 'u_1',
      email: 'alex@example.com',
    );
    expect(CommonServices.getUserName(), 'Alex');
    await CommonServices.clearData();
    expect(CommonServices.getUserName(), '');
  });

  test(
    'LobbySyncService swallows stream errors and throwing callbacks safely',
    () async {
      final repo = _ErrorStreamRoomRepository();
      addTearDown(repo.dispose);
      final sync = LobbySyncService(repo);

      sync.start(
        roomId: 'room_1',
        currentRevision: 1,
        onRevisionChanged: () async {
          throw StateError('Callback error');
        },
      );

      repo.controller.addError(StateError('Realtime disconnected'));
      repo.controller.add(2);
      await Future<void>.delayed(Duration.zero);

      sync.stop();
      sync.dispose();
    },
  );

  test(
    'SupabaseRoomRepository guards stream setup and rethrows RPC failures',
    () async {
      final repo = SupabaseRoomRepository(client: _ThrowingSupabaseClient());

      await expectLater(
        repo.createRoom(displayName: 'Host'),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        repo.getPublicTables(),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        repo.toggleReady(roomId: 'r1', isReady: true),
        throwsA(isA<StateError>()),
      );

      final revisions = await repo.watchLobbyRevision(roomId: 'r1').toList();
      expect(revisions, isEmpty);

      final publicFeedRevisions = await repo
          .watchPublicTablesRevision()
          .toList();
      expect(publicFeedRevisions, isEmpty);
    },
  );

  test(
    'OnlineGameService handles fallback methods safely and rethrows guarded RPCs',
    () async {
      final service = OnlineGameService(client: _ThrowingSupabaseClient());

      await expectLater(
        service.drawFromDeck(roomId: 'r1'),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        service.unlockJoker(roomId: 'r1', cardIds: ['1', '2', '3', '4']),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        service.declareEndGame(roomId: 'r1', sets: const []),
        throwsA(isA<StateError>()),
      );

      // Non-throwing fallback methods complete cleanly.
      expect(await service.watchRankings('r1'), isEmpty);
      await service.discardCard(roomId: 'r1', cardId: '10');
      await service.reorderHand(roomId: 'r1', cardIds: const ['10']);
      await service.clearData();

      expect(await service.watchMyHand('r1', 'p1').toList(), isEmpty);
      expect(await service.watchAllRoomCards('r1').toList(), isEmpty);
      expect(await service.watchTableState('r1').toList(), isEmpty);
      expect(await service.watchOpenCard('r1').toList(), isEmpty);
    },
  );
}
