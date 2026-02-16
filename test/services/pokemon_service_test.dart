import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:AlphaDex/services/pokemon_service.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  group('PokemonService', () {
    late PokemonService pokemonService;
    late MockHttpClient mockHttpClient;

    setUp(() {
      mockHttpClient = MockHttpClient();
      pokemonService = PokemonService(httpClient: mockHttpClient);
    });

    test('fetchPokemon returns a Pokemon object when the response is successful', () async {
      // Arrange
      final response = '{"id": 1, "name": "Bulbasaur", "types": ["Grass", "Poison"]}';
      when(mockHttpClient.get(any)).thenAnswer((_) async => http.Response(response, 200));

      // Act
      final pokemon = await pokemonService.fetchPokemon(1);

      // Assert
      expect(pokemon.id, 1);
      expect(pokemon.name, 'Bulbasaur');
      expect(pokemon.types, ['Grass', 'Poison']);
    });

    test('fetchPokemon throws an exception when the response is an error', () async {
      // Arrange
      when(mockHttpClient.get(any)).thenAnswer((_) async => http.Response('Not Found', 404));

      // Act & Assert
      expect(() async => await pokemonService.fetchPokemon(999), throwsException);
    });
  });
}