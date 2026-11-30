import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/forecast.dart';

// ===================== SERVICE =====================
Future<List<City>> searchCities(String name) async {
  final url = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
    'name': name,
    'count': '10',
    'language': 'pt',
    'format': 'json',
  });

  final response = await http.get(url).timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw Exception('Erro ${response.statusCode} ao buscar a cidade');
  }

  final body = jsonDecode(utf8.decode(response.bodyBytes))
      as Map<String, dynamic>;

  // Quando nada é encontrado, a chave "results" não existe
  final results = body['results'] as List<dynamic>?;
  if (results == null) return [];

  return results
      .map((item) => City.fromJson(item as Map<String, dynamic>))
      .toList();
}

Future<Forecast> fetchForecast(City city) async {
  final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': city.latitude.toString(),
    'longitude': city.longitude.toString(),
    'current':
        'temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m',
    'hourly': 'temperature_2m,precipitation_probability,precipitation,rain',
    'daily':
        'temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max',
    'timezone': 'America/Sao_Paulo',
  });

  final response = await http.get(url).timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw Exception('Erro ${response.statusCode} ao buscar a previsão');
  }

  final json = jsonDecode(utf8.decode(response.bodyBytes))
      as Map<String, dynamic>;
  return Forecast.fromJson(json);
}
