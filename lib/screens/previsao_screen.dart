import 'package:flutter/material.dart';

import '../models/city.dart';
import '../models/forecast.dart';
import '../services/weather_service.dart';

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
