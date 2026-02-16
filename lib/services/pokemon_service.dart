import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';
import 'isar_service.dart';

class PokemonService {
  final http.Client httpClient;
  final _base = 'https://pokeapi.co/api/v2';
  final IsarService _isar = IsarService();

  PokemonService({http.Client? client}) : httpClient = client ?? http.Client();

  Future<Pokemon> fetchPokemonById(int id) async {
    final cached = await _isar.getCachedPokemonJson(id);
    if (cached != null) {
      try {
        final data = jsonDecode(cached) as Map<String, dynamic>;
        return _parsePokemonFromApi(data);
      } catch (_) {}
    }

    final url = Uri.parse('$_base/pokemon/$id');
    final res = await httpClient.get(url);
    if (res.statusCode != 200) throw Exception('Failed to load pokemon $id');
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    unawaited(_isar.putPokemonCache(id, res.body));
    return _parsePokemonFromApi(data);
  }

  Pokemon _parsePokemonFromApi(Map<String, dynamic> data) {
    final id = data['id'] as int;
    final name = data['name'] as String;
    final types = (data['types'] as List).map((t) => (t['type']['name'] as String)).toList();
    final abilities = (data['abilities'] as List).map((a) {
      final url = a['ability']['url'] as String;
      final id = _extractIdFromUrl(url);
      return AbilityRef(id: id, name: a['ability']['name'] as String, isHidden: a['is_hidden'] as bool);
    }).toList();
    final moves = (data['moves'] as List).map((m) {
      final url = m['move']['url'] as String;
      final id = _extractIdFromUrl(url);
      return MoveRef(id: id, name: m['move']['name'] as String);
    }).toList();
    return Pokemon(id: id, name: name, types: types, abilities: abilities, moves: moves);
  }

  int _extractIdFromUrl(String url) {
    final parts = url.split('/').where((p) => p.isNotEmpty).toList();
    return int.tryParse(parts.last) ?? 0;
  }

  Future<List<Pokemon>> searchFilteredPokemon({
    int? generationId,
    String? typeName,
    int? abilityId,
    int? moveId,
    int limit = 200,
  }) async {
    List<int> candidateIds = [];
    if (generationId != null) {
      final url = Uri.parse('$_base/generation/$generationId');
      final res = await httpClient.get(url);
      if (res.statusCode != 200) throw Exception('Failed to load generation $generationId');
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final species = (data['pokemon_species'] as List).map((s) => s['url'] as String).map(_extractIdFromUrl).toList();
      candidateIds = species;
    } else {
      candidateIds = List.generate(limit, (i) => i + 1);
    }

    final results = <Pokemon>[];
    final concurrency = 6;
    final sem = _AsyncSemaphore(concurrency);
    final futures = <Future>[];
    for (final id in candidateIds) {
      await sem.acquire();
      final f = fetchPokemonById(id).then((p) {
        if (typeName != null && !p.types.contains(typeName)) return;
        if (abilityId != null && !p.abilities.any((a) => a.id == abilityId)) return;
        if (moveId != null && !p.moves.any((m) => m.id == moveId)) return;
        results.add(p);
      }).catchError((_) {}).whenComplete(() => sem.release());
      futures.add(f);
      if (results.length >= limit) break;
    }
    await Future.wait(futures);
    return results;
  }

  void dispose() => httpClient.close();
}

class _AsyncSemaphore {
  int _count;
  final _waiters = <Completer>[];

  _AsyncSemaphore(this._count);

  Future<void> acquire() {
    if (_count > 0) {
      _count--;
      return Future.value();
    }
    final c = Completer<void>();
    _waiters.add(c);
    return c.future;
  }

  void release() {
    if (_waiters.isNotEmpty) {
      final c = _waiters.removeAt(0);
      c.complete();
    } else {
      _count++;
    }
  }
}
