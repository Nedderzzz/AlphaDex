import 'package:json_annotation/json_annotation.dart';

part 'team.g.dart';

@JsonSerializable(explicitToJson: true)
class TeamPokemon {
  final int speciesId;
  String? nickname;
  final List<int> ivs; // length 6, 0-31
  final List<int> evs; // length 6, 0-252, sum <= 510
  final List<int> moves; // move ids
  final int? itemId;
  final int? abilityId;

  TeamPokemon({
    required this.speciesId,
    this.nickname,
    List<int>? ivs,
    List<int>? evs,
    List<int>? moves,
    this.itemId,
    this.abilityId,
  })  : ivs = ivs ?? [0, 0, 0, 0, 0, 0],
        evs = evs ?? [0, 0, 0, 0, 0, 0],
        moves = moves ?? [];

  int totalEvs() => evs.fold(0, (a, b) => a + b);

  bool evsValid() => totalEvs() <= 510;

  factory TeamPokemon.fromJson(Map<String, dynamic> json) => _$TeamPokemonFromJson(json);
  Map<String, dynamic> toJson() => _$TeamPokemonToJson(this);
}

@JsonSerializable(explicitToJson: true)
class Team {
  int? id;
  String name;
  final List<TeamPokemon> pokemons;
  final DateTime createdAt;

  Team({
    this.id,
    required this.name,
    required this.pokemons,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isValid => pokemons.length <= 6 && pokemons.every((p) => p.evsValid());

  factory Team.fromJson(Map<String, dynamic> json) => _$TeamFromJson(json);
  Map<String, dynamic> toJson() => _$TeamToJson(this);
}
