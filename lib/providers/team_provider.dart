import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/team.dart';
import '../services/isar_service.dart';

final isarServiceProvider = Provider<IsarService>((ref) => IsarService());

final savedTeamsProvider = FutureProvider<List<Team>>((ref) async {
  final svc = ref.watch(isarServiceProvider);
  return svc.getAllTeamModels();
});

final editingTeamProvider = StateNotifierProvider<EditingTeamNotifier, Team?>((ref) {
  final svc = ref.read(isarServiceProvider);
  return EditingTeamNotifier(svc);
});

class EditingTeamNotifier extends StateNotifier<Team?> {
  final IsarService _svc;
  Timer? _debounce;

  EditingTeamNotifier(this._svc) : super(null);

  void startNewTeam(String name) {
    state = Team(name: name, pokemons: [], createdAt: DateTime.now());
    _scheduleSave();
  }

  void setTeamName(String name) {
    if (state == null) return;
    state = Team(id: state!.id, name: name, pokemons: state!.pokemons, createdAt: state!.createdAt);
    _scheduleSave();
  }

  void setPokemonAt(int slotIndex, TeamPokemon? pokemon) {
    if (state == null) return;
    final pokes = List<TeamPokemon>.from(state!.pokemons);
    while (pokes.length <= slotIndex) pokes.add(TeamPokemon(speciesId: 0));
    if (pokemon == null) {
      if (slotIndex < pokes.length) pokes[slotIndex] = TeamPokemon(speciesId: 0);
    } else {
      pokes[slotIndex] = pokemon;
    }
    state = Team(id: state!.id, name: state!.name, pokemons: pokes, createdAt: state!.createdAt);
    _scheduleSave();
  }

  void loadTeam(Team team) {
    state = team;
    _scheduleSave();
  }

  void clear() {
    state = null;
    _debounce?.cancel();
  }

  void _scheduleSave({Duration delay = const Duration(seconds: 1)}) {
    _debounce?.cancel();
    _debounce = Timer(delay, () async {
      final current = state;
      if (current == null) return;
      if (!current.isValid) return;
      final savedId = await _svc.insertOrUpdateTeamModel(current);
      state = Team(id: savedId, name: current.name, pokemons: current.pokemons, createdAt: current.createdAt);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
