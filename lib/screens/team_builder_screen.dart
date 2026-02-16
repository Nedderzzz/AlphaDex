import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/team.dart';
import '../providers/team_provider.dart';
import '../services/isar_service.dart';

class TeamBuilderScreen extends ConsumerStatefulWidget {
  const TeamBuilderScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<TeamBuilderScreen> createState() => _TeamBuilderScreenState();
}

class _TeamBuilderScreenState extends ConsumerState<TeamBuilderScreen> {
  static const statLabels = ['HP', 'Atk', 'Def', 'SpA', 'SpD', 'Spe'];
  final _isar = IsarService();

  @override
  void initState() {
    super.initState();
    _initDefaultTeamName();
  }

  Future<void> _initDefaultTeamName() async {
    final count = await _isar.teamCount();
    final defaultName = 'Team ${count + 1}';
    ref.read(editingTeamProvider.notifier).startNewTeam(defaultName);
  }

  void _saveTeam() async {
    final team = ref.read(editingTeamProvider);
    if (team == null) return;
    if (!team.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Team invalid: ensure EV totals per Pokémon ≤ 510 and ≤ 6 Pokémon')),
      );
      return;
    }
    final id = await _isar.insertOrUpdateTeamModel(team);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Team saved (id: $id)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final team = ref.watch(editingTeamProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(team?.name ?? 'Team Builder'),
        actions: [
          IconButton(onPressed: _saveTeam, icon: const Icon(Icons.save)),
        ],
      ),
      body: team == null
          ? const Center(child: Text('No team editing'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: 6,
              itemBuilder: (context, index) {
                final slot = index < team.pokemons.length ? team.pokemons[index] : TeamPokemon(speciesId: 0);
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (slot.speciesId > 0)
                              CachedNetworkImage(
                                imageUrl: 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${slot.speciesId}.png',
                                width: 64,
                                height: 64,
                                placeholder: (c, s) => const SizedBox(width: 64, height: 64),
                                errorWidget: (c, s, e) => const Icon(Icons.error),
                              )
                            else
                              Container(
                                width: 64,
                                height: 64,
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.add),
                              ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(slot.nickname ?? 'Slot ${index + 1}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  Text('Species ID: ${slot.speciesId}'),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      ElevatedButton(
                                        onPressed: () {
                                          _promptSetSpecies(index);
                                        },
                                        child: const Text('Set Pokémon'),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          ref.read(editingTeamProvider.notifier).setPokemonAt(index, TeamPokemon(speciesId: 0));
                                        },
                                        child: const Text('Clear'),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text('IVs (0-31)'),
                        for (var s = 0; s < 6; s++)
                          Row(
                            children: [
                              SizedBox(width: 36, child: Text(statLabels[s])),
                              Expanded(
                                child: Slider(
                                  value: (slot.ivs[s]).toDouble(),
                                  min: 0,
                                  max: 31,
                                  divisions: 31,
                                  label: slot.ivs[s].toString(),
                                  onChanged: (v) {
                                    final newIvs = List<int>.from(slot.ivs);
                                    newIvs[s] = v.toInt();
                                    final newPokemon = TeamPokemon(
                                      speciesId: slot.speciesId,
                                      nickname: slot.nickname,
                                      ivs: newIvs,
                                      evs: slot.evs,
                                      moves: slot.moves,
                                      abilityId: slot.abilityId,
                                      itemId: slot.itemId,
                                    );
                                    ref.read(editingTeamProvider.notifier).setPokemonAt(index, newPokemon);
                                  },
                                ),
                              ),
                              SizedBox(width: 40, child: Text('${slot.ivs[s]}')),
                            ],
                          ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('EVs (0-252)'),
                            Text('Total: ${slot.totalEvs()}', style: TextStyle(color: slot.totalEvs() > 510 ? Colors.red : Colors.black)),
                          ],
                        ),
                        for (var s = 0; s < 6; s++)
                          Row(
                            children: [
                              SizedBox(width: 36, child: Text(statLabels[s])),
                              Expanded(
                                child: Slider(
                                  value: (slot.evs[s]).toDouble(),
                                  min: 0,
                                  max: 252,
                                  divisions: 252,
                                  label: slot.evs[s].toString(),
                                  onChanged: (v) {
                                    final newEvs = List<int>.from(slot.evs);
                                    newEvs[s] = v.toInt();
                                    if (newEvs[s] > 252) newEvs[s] = 252;
                                    final candidate = TeamPokemon(
                                      speciesId: slot.speciesId,
                                      nickname: slot.nickname,
                                      ivs: slot.ivs,
                                      evs: newEvs,
                                      moves: slot.moves,
                                      abilityId: slot.abilityId,
                                      itemId: slot.itemId,
                                    );
                                    if (candidate.totalEvs() <= 510) {
                                      ref.read(editingTeamProvider.notifier).setPokemonAt(index, candidate);
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('EV total cannot exceed 510')),
                                      );
                                    }
                                  },
                                ),
                              ),
                              SizedBox(width: 40, child: Text('${slot.evs[s]}')),
                            ],
                          ),
                        if (slot.totalEvs() > 510)
                          const Padding(
                            padding: EdgeInsets.only(top: 8.0),
                            child: Text('Error: EV total exceeds 510', style: TextStyle(color: Colors.red)),
                          )
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomSheet: SizedBox(
        height: 56,
        child: Center(
          child: Text('BannerAd placeholder - reserve space'),
        ),
      ),
    );
  }

  void _promptSetSpecies(int index) async {
    final controller = TextEditingController();
    final res = await showDialog<int?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Pokémon by ID'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Enter species id (e.g., 1)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(null), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(int.tryParse(controller.text)), child: const Text('Set')),
        ],
      ),
    );
    if (res != null && res > 0) {
      final pokemon = TeamPokemon(speciesId: res);
      ref.read(editingTeamProvider.notifier).setPokemonAt(index, pokemon);
    }
  }
}
