# Previsão do Tempo (Flutter)

Aplicativo Flutter que permite buscar uma cidade e exibir a previsão do tempo, consumindo as APIs públicas do [Open-Meteo](https://open-meteo.com/).

Trabalho da disciplina de desenvolvimento de aplicativos móveis (tema: **APIs Remotas**).

## Funcionalidades

- Busca de cidades pelo nome (Geocoding API), com até 10 resultados
- Clima atual: temperatura, umidade, vento, precipitação e chuva
- Previsão das próximas 24 horas (temperatura, probabilidade e volume de chuva)
- Previsão diária (temperatura máxima e mínima, chuva total e probabilidade máxima)
- Tratamento de estados de carregamento, erro (com botão de tentar novamente) e lista vazia

## APIs utilizadas

| API | Endpoint |
| --- | --- |
| Geocoding | `https://geocoding-api.open-meteo.com/v1/search` |
| Forecast | `https://api.open-meteo.com/v1/forecast` |

Nenhuma das duas exige chave de API.

## Estrutura do projeto

```
previsao_tempo/
├── lib/
│   └── main.dart        # models, service (chamadas HTTP) e telas
├── pubspec.yaml
└── README.md
```

O `main.dart` está organizado em seções:

1. **Models:** `City`, `CurrentWeather`, `HourlyWeather`, `DailyWeather` e `Forecast`
2. **Service:** `searchCities()` e `fetchForecast()`
3. **App:** `MyApp`
4. **Screens:** `BuscaCidadeScreen` e `PrevisaoScreen`
5. **Widgets:** cartão do clima atual, lista horária e itens da previsão diária

## Como executar

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado.

```bash
git clone https://github.com/Adryan-Santos/previsao_tempo.git
cd previsao_tempo
flutter pub get
flutter run
```

## Tecnologias

- Flutter / Dart
- Pacote [`http`](https://pub.dev/packages/http)
- Material 3

## Autor

Adryan Santos

## R.A
007194
