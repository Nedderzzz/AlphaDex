import 'package:json_annotation/json_annotation.dart';

part 'pokemon.g.dart';

@JsonSerializable()
class Pokemon {
  final int id;
  final String name;
  final List<String> types;
  final List<AbilityRef> abilities;
  final List<MoveRef> moves;

  Pokemon({
    required this.id,
    required this.name,
    required this.types,
    required this.abilities,
    required this.moves,
  });

  String get artworkUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';

  String get spriteUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';

  factory Pokemon.fromJson(Map<String, dynamic> json) => _$PokemonFromJson(json);
  Map<String, dynamic> toJson() => _$PokemonToJson(this);
}

@JsonSerializable()
class AbilityRef {
  final int id;
  final String name;
  @JsonKey(name: 'is_hidden')
  final bool isHidden;
  AbilityRef({required this.id, required this.name, this.isHidden = false});
  factory AbilityRef.fromJson(Map<String, dynamic> json) => _$AbilityRefFromJson(json);
  Map<String, dynamic> toJson() => _$AbilityRefToJson(this);
}

@JsonSerializable()
class MoveRef {
  final int id;
  final String name;
  MoveRef({required this.id, required this.name});
  factory MoveRef.fromJson(Map<String, dynamic> json) => _$MoveRefFromJson(json);
  Map<String, dynamic> toJson() => _$MoveRefToJson(this);
}
