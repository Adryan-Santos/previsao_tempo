import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ===================== MODELS =====================
class City {
  final String name;
  final String? state;
  final String country;
  final double latitude;
  final double longitude;

  const City({
    required this.name,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String,
      state: json['admin1'] as String?,
      country: (json['country'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  String get subtitle => [
        if (state != null) state!,
        if (country.isNotEmpty) country,
      ].join(', ');
}

class CurrentWeather {
  final String time;
  final double temperature;
  final double humidity;
  final double precipitation;
  final double rain;
  final double windSpeed;

  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.precipitation,
    required this.rain,
    required this.windSpeed,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: json['time'] as String,
      temperature: (json['temperature_2m'] as num).toDouble(),
      humidity: (json['relative_humidity_2m'] as num).toDouble(),
      precipitation: (json['precipitation'] as num).toDouble(),
      rain: (json['rain'] as num).toDouble(),
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
    );
  }
}

class HourlyWeather {
  final String time;
  final double temperature;
  final int precipitationProbability;
  final double precipitation;

  const HourlyWeather({
    required this.time,
    required this.temperature,
    required this.precipitationProbability,
    required this.precipitation,
  });
}

class DailyWeather {
  final String date;
  final double tempMax;
  final double tempMin;
  final double precipitationSum;
  final int precipitationProbabilityMax;

  const DailyWeather({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.precipitationSum,
    required this.precipitationProbabilityMax,
  });
}

class Forecast {
  final CurrentWeather current;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;

  const Forecast({
    required this.current,
    required this.hourly,
    required this.daily,
  });

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final current = CurrentWeather.fromJson(
      json['current'] as Map<String, dynamic>,
    );

    // Os dados horários vêm como listas paralelas
    final h = json['hourly'] as Map<String, dynamic>;
    final hTimes = h['time'] as List<dynamic>;
    final hTemps = h['temperature_2m'] as List<dynamic>;
    final hProb = h['precipitation_probability'] as List<dynamic>;
    final hPrecip = h['precipitation'] as List<dynamic>;

    final hourly = <HourlyWeather>[
      for (var i = 0; i < hTimes.length; i++)
        HourlyWeather(
          time: hTimes[i] as String,
          temperature: ((hTemps[i] ?? 0) as num).toDouble(),
          precipitationProbability: ((hProb[i] ?? 0) as num).toInt(),
          precipitation: ((hPrecip[i] ?? 0) as num).toDouble(),
        ),
    ];

    // Os dados diários também
    final d = json['daily'] as Map<String, dynamic>;
    final dTimes = d['time'] as List<dynamic>;
    final dMax = d['temperature_2m_max'] as List<dynamic>;
    final dMin = d['temperature_2m_min'] as List<dynamic>;
    final dSum = d['precipitation_sum'] as List<dynamic>;
    final dProb = d['precipitation_probability_max'] as List<dynamic>;

    final daily = <DailyWeather>[
      for (var i = 0; i < dTimes.length; i++)
        DailyWeather(
          date: dTimes[i] as String,
          tempMax: ((dMax[i] ?? 0) as num).toDouble(),
          tempMin: ((dMin[i] ?? 0) as num).toDouble(),
          precipitationSum: ((dSum[i] ?? 0) as num).toDouble(),
          precipitationProbabilityMax: ((dProb[i] ?? 0) as num).toInt(),
        ),
    ];

    return Forecast(current: current, hourly: hourly, daily: daily);
  }

  /// Próximas 24 horas a partir da hora atual.
  List<HourlyWeather> get next24Hours {
    // "2026-11-30T14:15" -> "2026-11-30T14:00"
    final agora = '${current.time.substring(0, 13)}:00';
    final inicio = hourly.indexWhere((h) => h.time.compareTo(agora) >= 0);
    if (inicio == -1) return [];
    return hourly.skip(inicio).take(24).toList();
  }
}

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

// ===================== APP =====================
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Previsão do Tempo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const BuscaCidadeScreen(),
    );
  }
}

// ===================== SCREEN: BUSCA =====================
class BuscaCidadeScreen extends StatefulWidget {
  const BuscaCidadeScreen({super.key});

  @override
  State<BuscaCidadeScreen> createState() => _BuscaCidadeScreenState();
}

class _BuscaCidadeScreenState extends State<BuscaCidadeScreen> {
  final _controller = TextEditingController();

  Future<List<City>>? _futureCities;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _buscar() {
    final texto = _controller.text.trim();
    if (texto.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _futureCities = searchCities(texto);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Previsão do Tempo')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _buscar(),
              decoration: InputDecoration(
                labelText: 'Digite o nome da cidade',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: _buscar,
                  icon: const Icon(Icons.search),
                  tooltip: 'Buscar',
                ),
              ),
            ),
          ),
          Expanded(child: _buildResultados()),
        ],
      ),
    );
  }

  Widget _buildResultados() {
    // Ainda não pesquisou nada
    if (_futureCities == null) {
      return const Center(
        child: Text('Pesquise uma cidade para ver a previsão.'),
      );
    }

    return FutureBuilder<List<City>>(
      future: _futureCities,
      builder: (context, snapshot) {
        // 1) Carregando
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 2) Erro
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Erro: ${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _buscar,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }

        // 3) Dados
        final cities = snapshot.data ?? [];
        if (cities.isEmpty) {
          return const Center(child: Text('Nenhuma cidade encontrada.'));
        }

        return ListView.separated(
          itemCount: cities.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final city = cities[index];
            return ListTile(
              leading: const Icon(Icons.location_city),
              title: Text(city.name),
              subtitle: Text(city.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PrevisaoScreen(city: city),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// ===================== SCREEN: PREVISÃO =====================
class PrevisaoScreen extends StatefulWidget {
  final City city;

  const PrevisaoScreen({super.key, required this.city});

  @override
  State<PrevisaoScreen> createState() => _PrevisaoScreenState();
}

class _PrevisaoScreenState extends State<PrevisaoScreen> {
  late Future<Forecast> _futureForecast;

  @override
  void initState() {
    super.initState();
    _futureForecast = fetchForecast(widget.city); // chamado uma única vez
  }

  void _recarregar() {
    setState(() {
      _futureForecast = fetchForecast(widget.city);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.city.name),
        actions: [
          IconButton(
            onPressed: _recarregar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Recarregar',
          ),
        ],
      ),
      body: FutureBuilder<Forecast>(
        future: _futureForecast,
        builder: (context, snapshot) {
          // 1) Carregando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) Erro
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Erro: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _recarregar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3) Dados
          final forecast = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _CurrentCard(city: widget.city, current: forecast.current),
              const SizedBox(height: 24),
              Text(
                'Próximas 24 horas',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _HourlyList(hours: forecast.next24Hours),
              const SizedBox(height: 24),
              Text(
                'Próximos dias',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...forecast.daily.map((d) => _DailyTile(day: d)),
            ],
          );
        },
      ),
    );
  }
}

// ===================== WIDGETS =====================
class _CurrentCard extends StatelessWidget {
  final City city;
  final CurrentWeather current;

  const _CurrentCard({required this.city, required this.current});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Card(
      color: cores.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(city.subtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              '${current.temperature.toStringAsFixed(1)} °C',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Info(
                  icon: Icons.water_drop,
                  label: 'Umidade',
                  value: '${current.humidity.toStringAsFixed(0)}%',
                ),
                _Info(
                  icon: Icons.air,
                  label: 'Vento',
                  value: '${current.windSpeed.toStringAsFixed(1)} km/h',
                ),
                _Info(
                  icon: Icons.umbrella,
                  label: 'Precipitação',
                  value: '${current.precipitation.toStringAsFixed(1)} mm',
                ),
                _Info(
                  icon: Icons.grain,
                  label: 'Chuva',
                  value: '${current.rain.toStringAsFixed(1)} mm',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Info({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _HourlyList extends StatelessWidget {
  final List<HourlyWeather> hours;

  const _HourlyList({required this.hours});

  @override
  Widget build(BuildContext context) {
    if (hours.isEmpty) {
      return const Text('Sem dados horários.');
    }

    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hours.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final h = hours[index];
          // "2026-11-30T14:00" -> "14:00"
          final hora = h.time.substring(11, 16);
          return Card(
            child: Container(
              width: 80,
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(hora, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('${h.temperature.toStringAsFixed(1)}°'),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.water_drop, size: 14),
                      Text('${h.precipitationProbability}%'),
                    ],
                  ),
                  Text(
                    '${h.precipitation.toStringAsFixed(1)} mm',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DailyTile extends StatelessWidget {
  final DailyWeather day;

  const _DailyTile({required this.day});

  static const _dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

  @override
  Widget build(BuildContext context) {
    final data = DateTime.parse(day.date);
    final diaSemana = _dias[data.weekday - 1];
    final dd = data.day.toString().padLeft(2, '0');
    final mm = data.month.toString().padLeft(2, '0');

    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(diaSemana)),
        title: Text('$dd/$mm'),
        subtitle: Text(
          'Chuva: ${day.precipitationSum.toStringAsFixed(1)} mm'
          ' • Prob. máx.: ${day.precipitationProbabilityMax}%',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${day.tempMax.toStringAsFixed(0)}°',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            Text(
              '${day.tempMin.toStringAsFixed(0)}°',
              style: const TextStyle(color: Colors.blue),
            ),
          ],
        ),
      ),
    );
  }
}