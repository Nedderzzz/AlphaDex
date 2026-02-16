import 'package:flutter_test/flutter_test.dart';
import 'package:AlphaDex/models/pokemon.dart';

void main() {
  group('Pokemon Model', () {
    test('fromJson should create a Pokemon instance from JSON', () {
      final json = {
        'id': 1,
        'name': 'Bulbasaur',
        'types': ['Grass', 'Poison'],
        'abilities': ['Overgrow', 'Chlorophyll'],
      };

      final pokemon = Pokemon.fromJson(json);

      expect(pokemon.id, 1);
      expect(pokemon.name, 'Bulbasaur');
      expect(pokemon.types, ['Grass', 'Poison']);
      expect(pokemon.abilities, ['Overgrow', 'Chlorophyll']);
    });

    test('toJson should convert a Pokemon instance to JSON', () {
      final pokemon = Pokemon(
        id: 1,
        name: 'Bulbasaur',
        types: ['Grass', 'Poison'],
        abilities: ['Overgrow', 'Chlorophyll'],
      );

      final json = pokemon.toJson();

      expect(json['id'], 1);
      expect(json['name'], 'Bulbasaur');
      expect(json['types'], ['Grass', 'Poison']);
      expect(json['abilities'], ['Overgrow', 'Chlorophyll']);
    });
  });
}