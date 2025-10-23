import 'package:dio/dio.dart';
import 'package:pokecard_dex/pokemon_cards/data/models/pokemon_card_model.dart';
import 'package:pokecard_dex/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokecard_dex/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

import 'package:pokecard_dex/api_key.dart';

class PokemonCardRepositoryImpl implements PokemonCardRepository {
  PokemonCardRepositoryImpl({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options.headers['X-Api-Key'] = pokemonTcgApiKey;
  }

  final Dio _dio;
  final String _baseUrl = 'https://api.pokemontcg.io/v2';

  @override
  Future<List<PokemonCard>> getCards({
    required int page,
    int pageSize = 20,
    Set<String> types = const {},
  }) async {
    try {
      final queryParameters = {
        'page': page,
        'pageSize': pageSize,
        'orderBy': 'name',
      };

      if (types.isNotEmpty) {
        queryParameters['q'] = 'types:(${types.join(' OR ')})';
      }

      final response = await _dio.get(
        '$_baseUrl/cards',
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['data'] as List;
        final cards = results
            .map(
              (cardData) => PokemonCardModel.fromJson(
                cardData as Map<String, dynamic>,
              ).toEntity(),
            )
            .toList();
        return cards;
      } else {
        throw Exception('Failed to load Pokémon cards');
      }
    } on DioException catch (e) {
      // Manejar errores específicos de Dio (ej. problemas de red)
      print(e);
      throw Exception('Failed to load Pokémon cards: ${e.message}');
    }
  }

  @override
  Future<List<PokemonCard>> searchCards({
    required String name,
    required int page,
  }) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/cards',
        queryParameters: {
          'q': 'name:${name}*',
          'page': page,
          'pageSize': 20,
          'orderBy': 'name',
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['data'] as List;
        final cards = results
            .map(
              (cardData) => PokemonCardModel.fromJson(
                cardData as Map<String, dynamic>,
              ).toEntity(),
            )
            .toList();
        return cards;
      } else {
        throw Exception('Failed to load Pokémon cards');
      }
    } on DioException catch (e) {
      print(e);
      throw Exception('Failed to load Pokémon cards: ${e.message}');
    }
  }
}
