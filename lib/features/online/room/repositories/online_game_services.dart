import 'dart:developer';

import 'package:card_game/features/online/room/models/card_model.dart';
import 'package:card_game/features/online/room/models/online_player_model.dart';
import 'package:card_game/utils/custom_toast.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnlineGameService extends GetxService {
  OnlineGameService({SupabaseClient? client}) : _injectedClient = client;

  final SupabaseClient? _injectedClient;
  SupabaseClient get _supabase => _injectedClient ?? Supabase.instance.client;
  Future<void>? _refreshInFlight;

  CardModel? lastUnlockedJoker;

  CardModel? _parseJokerPayload(Map<String, dynamic> payload) {
    final rawRank = payload['joker_rank'];
    final rank = rawRank is int
        ? rawRank
        : int.tryParse(rawRank?.toString() ?? '');
    final rawId = payload['joker_card_id'];
    if (rawId == null || rank == null) return null;

    return CardModel(
      id: rawId.toString(),
      suit: Suit.values.firstWhere(
        (e) =>
            e.name ==
            (payload['joker_suit']?.toString().toLowerCase() ?? 'joker'),
        orElse: () => Suit.joker,
      ),
      rank: rank,
      zone: 'joker_indicator',
    );
  }

  Future<T> _runRethrow<T>(String operation, Future<T> Function() action) async {
    try {
      return await action();
    } catch (e, stackTrace) {
      log('OnlineGameService.$operation failed: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<void> _refreshExpiredSession() {
    if (_injectedClient != null) return Future<void>.value();
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    final future = () async {
      try {
        await _supabase.auth.refreshSession();
      } catch (e, stackTrace) {
        log(
          'OnlineGameService._refreshExpiredSession failed: $e',
          stackTrace: stackTrace,
        );
      } finally {
        _refreshInFlight = null;
      }
    }();
    _refreshInFlight = future;
    return future;
  }

  Stream<T> _guardStream<T>(
    String operation,
    Stream<T> Function() buildStream,
  ) {
    try {
      return buildStream().handleError((Object e, StackTrace stackTrace) {
        log(
          'OnlineGameService.$operation stream error: $e',
          stackTrace: stackTrace,
        );
        if (e.toString().contains('InvalidJWTToken')) {
          _refreshExpiredSession();
        }
      });
    } catch (e, stackTrace) {
      log('OnlineGameService.$operation failed: $e', stackTrace: stackTrace);
      return Stream<T>.empty();
    }
  }

  Stream<List<CardModel>> watchMyHand(String roomId, String myPlayerId) {
    return _guardStream(
      'watchMyHand',
      () => _supabase
          .from('game_cards')
          .stream(primaryKey: ['id'])
          .eq('room_id', roomId)
          .map(
            (data) => data
                .where(
                  (row) =>
                      row['owner_player_id'].toString() == myPlayerId &&
                      row['zone'] == 'player_hand',
                )
                .map((json) => CardModel.fromJson(json))
                .toList(),
          ),
    );
  }

  Stream<List<CardModel>> watchAllRoomCards(String roomId) {
    return _guardStream(
      'watchAllRoomCards',
      () => _supabase
          .from('game_cards')
          .stream(primaryKey: ['id'])
          .eq('room_id', roomId)
          .map((data) => data.map((json) => CardModel.fromJson(json)).toList()),
    );
  }

  Stream<Map<String, dynamic>> watchTableState(String roomId) {
    return _guardStream(
      'watchTableState',
      () => _supabase
          .from('rooms')
          .stream(primaryKey: ['id'])
          .eq('id', roomId)
          .where((data) => data.isNotEmpty)
          .map((data) => data.first),
    );
  }

  Future<Map<String, dynamic>> drawFromDeck({required String roomId}) {
    return _runRethrow('drawFromDeck', () async {
      final response = await _supabase.rpc(
        'draw_from_deck',
        params: {'p_room_id': roomId},
      );
      return Map<String, dynamic>.from(response);
    });
  }

  Future<Map<String, dynamic>> drawFromOpenCard({required String roomId}) {
    return _runRethrow('drawFromOpenCard', () async {
      final response = await _supabase.rpc(
        'draw_from_open_card',
        params: {'p_room_id': roomId},
      );
      return Map<String, dynamic>.from(response);
    });
  }

  Future<bool> unlockJoker({
    required String roomId,
    required List<String> cardIds,
  }) {
    return _runRethrow('unlockJoker', () async {
      lastUnlockedJoker = null;
      final response = Map<String, dynamic>.from(
        await _supabase.rpc(
          'unlock_joker_with_set',
          params: {
            'p_room_id': roomId,
            'p_card_ids': cardIds.map((id) => int.parse(id)).toList(),
          },
        ),
      );
      log('4th card resp $response');
      final ok = response['success'] == true;
      if (ok) {
        lastUnlockedJoker = _parseJokerPayload(response);
      }
      return ok;
    });
  }

  Future<int?> getDrawPileCount({required String roomId}) async {
    try {
      final response = await _supabase.rpc(
        'get_draw_pile_count',
        params: {'p_room_id': roomId},
      );
      if (response is int) return response;
      return int.tryParse(response?.toString() ?? '');
    } catch (e, stackTrace) {
      log(
        'OnlineGameService.getDrawPileCount failed: $e',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> heartbeatPresence({required String roomId}) async {
    try {
      await _supabase.rpc(
        'heartbeat_game_presence',
        params: {'p_room_id': roomId},
      );
    } catch (e, stackTrace) {
      log(
        'OnlineGameService.heartbeatPresence failed: $e',
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> leaveGame({
    required String roomId,
    required int expectedRevision,
  }) async {
    try {
      await _supabase.rpc(
        'leave_game',
        params: {
          'p_room_id': roomId,
          'p_expected_revision': expectedRevision,
        },
      );
    } catch (e, stackTrace) {
      log('OnlineGameService.leaveGame failed: $e', stackTrace: stackTrace);
    }
  }

  Future<CardModel?> getRoomJoker({required String roomId}) async {
    try {
      final response = Map<String, dynamic>.from(
        await _supabase.rpc('get_room_joker', params: {'p_room_id': roomId}),
      );
      if (response['unlocked'] != true) return null;
      return _parseJokerPayload(response);
    } catch (e, stackTrace) {
      log('OnlineGameService.getRoomJoker failed: $e', stackTrace: stackTrace);
      return null;
    }
  }

  Future<bool> declareEndGame({
    required String roomId,
    required List<List<int>> sets,
  }) {
    return _runRethrow('declareEndGame', () async {
      final Map response = await _supabase.rpc(
        'declare_and_end_game',
        params: {'p_room_id': roomId, 'p_grouped_card_ids': sets},
      );
      log('end game resp $response');
      return response['success'] == true;
    });
  }

  Stream<CardModel?> watchOpenCard(String roomId) {
    return _guardStream(
      'watchOpenCard',
      () => _supabase
          .from('game_cards')
          .stream(primaryKey: ['id'])
          .eq('room_id', roomId)
          .map((data) {
            log('Realtime fired');
            final discardCards = data
                .where((row) => row['zone'] == 'discard_pile')
                .toList();

            if (discardCards.isEmpty) return null;

            for (final card in discardCards) {
              log(
                'id=${card['id']} pile=${card['pile_position']} zone=${card['zone']} rank=${card['rank']}',
              );
            }

            final topCard = discardCards.reduce((current, next) {
              final currentPos = current['pile_position'] as int? ?? 0;
              final nextPos = next['pile_position'] as int? ?? 0;
              return currentPos > nextPos ? current : next;
            });

            log(
              'TOP -> id=${topCard['id']} pile=${topCard['pile_position']} rank=${topCard['rank']}',
            );

            return CardModel.fromJson(topCard);
          }),
    );
  }

  Future<bool> discardCard({
    required String roomId,
    required String cardId,
  }) async {
    try {
      await _supabase.rpc(
        'discard_card',
        params: {'p_room_id': roomId, 'p_card_id': int.parse(cardId)},
      );
      return true;
    } catch (e, stackTrace) {
      customToast(message: e.toString());
      log('Error discard $e', stackTrace: stackTrace);
      return false;
    }
  }

  Future<void> reorderHand({
    required String roomId,
    required List<String> cardIds,
  }) async {
    try {
      log('room id $roomId');
      await _supabase.rpc(
        'reorder_hand',
        params: {
          'p_room_id': roomId,
          'p_card_ids': cardIds.map((id) => int.tryParse(id) ?? id).toList(),
        },
      );
    } catch (e, stackTrace) {
      customToast(message: e.toString());
      log('Error reorderHand $e', stackTrace: stackTrace);
    }
  }

  Future<List<OnlinePlayerModel>> watchRankings(String roomId) async {
    try {
      final rows = await _supabase
          .from('player_results')
          .select()
          .eq('room_id', roomId);

      return (rows as List)
          .map((e) => OnlinePlayerModel.fromJson(Map<String, dynamic>.from(e)))
          .toList()
        ..sort((a, b) => a.rank.compareTo(b.rank));
    } catch (e, stackTrace) {
      log(
        'OnlineGameService.watchRankings(player_results) failed: $e',
        stackTrace: stackTrace,
      );
      return _fetchRankingsFallback(roomId);
    }
  }

  Future<List<OnlinePlayerModel>> _fetchRankingsFallback(String roomId) async {
    try {
      final playerRows = await _supabase
          .from('players')
          .select('id, room_id, display_name, seat_index, score, final_rank')
          .eq('room_id', roomId);

      final cardRows = await _supabase
          .from('game_cards')
          .select()
          .eq('room_id', roomId)
          .eq('zone', 'player_hand');

      final cardsByOwner = <String, List<Map<String, dynamic>>>{};
      for (final raw in (cardRows as List)) {
        final map = Map<String, dynamic>.from(raw);
        final ownerId = map['owner_player_id']?.toString();
        if (ownerId == null) continue;
        cardsByOwner
            .putIfAbsent(ownerId, () => <Map<String, dynamic>>[])
            .add(map);
      }

      final results = (playerRows as List).map((raw) {
        final player = Map<String, dynamic>.from(raw);
        final id = player['id'].toString();
        final cards =
            List<Map<String, dynamic>>.from(cardsByOwner[id] ?? const [])
              ..sort(
                (a, b) => ((a['rank'] as int?) ?? 0).compareTo(
                  (b['rank'] as int?) ?? 0,
                ),
              );
        player['cards'] = cards;
        return OnlinePlayerModel.fromJson(player);
      }).toList()
        ..sort((a, b) => a.rank.compareTo(b.rank));

      return results;
    } catch (e, stackTrace) {
      log(
        'OnlineGameService._fetchRankingsFallback failed: $e',
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  Future<void> clearData() async {
    lastUnlockedJoker = null;
  }
}
