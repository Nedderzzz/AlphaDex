// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pokemon.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Pokemon _$PokemonFromJson(Map<String, dynamic> json) => Pokemon(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      types: (json['types'] as List<dynamic>).map((e) => e as String).toList(),
      abilities: (json['abilities'] as List<dynamic>)
          .map((e) => AbilityRef.fromJson(e as Map<String, dynamic>))
          .toList(),
      moves: (json['moves'] as List<dynamic>)
          .map((e) => MoveRef.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PokemonToJson(Pokemon instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'types': instance.types,
      'abilities': instance.abilities,
      'moves': instance.moves,
    };

AbilityRef _$AbilityRefFromJson(Map<String, dynamic> json) => AbilityRef(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      isHidden: json['is_hidden'] as bool? ?? false,
    );

Map<String, dynamic> _$AbilityRefToJson(AbilityRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'is_hidden': instance.isHidden,
    };

MoveRef _$MoveRefFromJson(Map<String, dynamic> json) => MoveRef(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
    );

Map<String, dynamic> _$MoveRefToJson(MoveRef instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
    };
