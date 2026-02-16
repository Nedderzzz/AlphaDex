import 'package:isar/isar.dart';

part 'isar_models.g.dart';

@embedded
class TeamPokemonEmbedded {
  late int speciesId;
  String? nickname;
  late List<int> ivs; // length 6
  late List<int> evs; // length 6
  late List<int> moves;
  int? itemId;
  int? abilityId;

  TeamPokemonEmbedded({
    int speciesId = 0,
    this.nickname,
    List<int> ivs = const [0, 0, 0, 0, 0, 0],
    List<int> evs = const [0, 0, 0, 0, 0, 0],
    List<int> moves = const [],
    this.itemId,
    this.abilityId,
  }) {
    this.speciesId = speciesId;
    this.ivs = List<int>.from(ivs);
    this.evs = List<int>.from(evs);
    this.moves = List<int>.from(moves);
  }

  int totalEvs() => evs.fold(0, (a, b) => a + b);
}

@Collection()
class PokemonCache {
  Id id = Isar.autoIncrement;
  late int speciesId;
  late String payloadJson; // raw JSON from API
  late DateTime lastAccessed;
  int? approxSize;
}

@Collection()
class TeamStore {
  Id id = Isar.autoIncrement;
  late String name;
  late String payloadJson; // serialized Team JSON
  late DateTime createdAt;
  late DateTime updatedAt;
}
