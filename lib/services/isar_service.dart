import 'dart:convert';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/isar_models.dart';
import '../models/team.dart';

class IsarService {
  static final IsarService _instance = IsarService._internal();
  factory IsarService() => _instance;
  IsarService._internal();

  Isar? _isar;

  Future<Isar> get db async {
    if (_isar != null) return _isar!;
    final dir = await getApplicationSupportDirectory();
    _isar = await Isar.open([TeamStoreSchema, PokemonCacheSchema], directory: dir.path);
    return _isar!;
  }

  Future<int> insertOrUpdateTeamModel(Team team) async {
    final isar = await db;
    return await isar.writeTxn<int>(() async {
      if (team.id != null) {
        final existing = await isar.teamStores.get(team.id!);
        if (existing != null) {
          existing.name = team.name;
          existing.payloadJson = jsonEncode(team.toJson());
          existing.updatedAt = DateTime.now();
          await isar.teamStores.put(existing);
          return existing.id;
        }
      }
      final store = TeamStore()
        ..name = team.name
        ..payloadJson = jsonEncode(team.toJson())
        ..createdAt = team.createdAt
        ..updatedAt = DateTime.now();
      final newId = await isar.teamStores.put(store);
      return newId;
    });
  }

  Future<List<Team>> getAllTeamModels({int limit = 10}) async {
    final isar = await db;
    final rows = await isar.teamStores.where().sortByUpdatedAtDesc().limit(limit).findAll();
    return rows.map((r) {
      final payload = jsonDecode(r.payloadJson) as Map<String, dynamic>;
      final t = Team.fromJson(payload);
      t.id = r.id;
      return t;
    }).toList();
  }

  Future<void> deleteTeamById(int id) async {
    final isar = await db;
    await isar.writeTxn(() async {
      await isar.teamStores.delete(id);
    });
  }

  Future<int> teamCount() async {
    final isar = await db;
    return await isar.teamStores.count();
  }

  final int maxCacheEntries = 1500;

  Future<String?> getCachedPokemonJson(int speciesId) async {
    final isar = await db;
    final cache = await isar.pokemonCaches.filter().speciesIdEqualTo(speciesId).findFirst();
    if (cache == null) return null;
    await isar.writeTxn(() async {
      cache.lastAccessed = DateTime.now();
      await isar.pokemonCaches.put(cache);
    });
    return cache.payloadJson;
  }

  Future<void> putPokemonCache(int speciesId, String json) async {
    final isar = await db;
    await isar.writeTxn(() async {
      final existing = await isar.pokemonCaches.filter().speciesIdEqualTo(speciesId).findFirst();
      final now = DateTime.now();
      if (existing != null) {
        existing.payloadJson = json;
        existing.lastAccessed = now;
        await isar.pokemonCaches.put(existing);
      } else {
        final cache = PokemonCache()
          ..speciesId = speciesId
          ..payloadJson = json
          ..lastAccessed = now;
        await isar.pokemonCaches.put(cache);
      }
      final count = await isar.pokemonCaches.count();
      if (count > maxCacheEntries) {
        final toRemove = await isar.pokemonCaches.where().sortByLastAccessedAsc().limit(count - maxCacheEntries).findAll();
        for (final r in toRemove) {
          await isar.pokemonCaches.delete(r.id);
        }
      }
    });
  }
}
