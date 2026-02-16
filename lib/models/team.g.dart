// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamPokemon _$TeamPokemonFromJson(Map<String, dynamic> json) => TeamPokemon(
      speciesId: (json['speciesId'] as num).toInt(),
      nickname: json['nickname'] as String?,
      ivs: (json['ivs'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      evs: (json['evs'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      moves: (json['moves'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      itemId: (json['itemId'] as num?)?.toInt(),
      abilityId: (json['abilityId'] as num?)?.toInt(),
    );

Map<String, dynamic> _$TeamPokemonToJson(TeamPokemon instance) =>
    <String, dynamic>{
      'speciesId': instance.speciesId,
      'nickname': instance.nickname,
      'ivs': instance.ivs,
      'evs': instance.evs,
      'moves': instance.moves,
      'itemId': instance.itemId,
      'abilityId': instance.abilityId,
    };

Team _$TeamFromJson(Map<String, dynamic> json) => Team(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String,
      pokemons: (json['pokemons'] as List<dynamic>)
          .map((e) => TeamPokemon.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$TeamToJson(Team instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'pokemons': instance.pokemons.map((e) => e.toJson()).toList(),
      'createdAt': instance.createdAt.toIso8601String(),
    };
