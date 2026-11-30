// ===================== MODEL =====================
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
