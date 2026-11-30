# Previsão do Tempo (Flutter)

Aplicativo Flutter que permite buscar uma cidade e exibir a previsão do tempo, consumindo as APIs públicas do [Open-Meteo](https://open-meteo.com/).

Atividade avaliativa da disciplina **Desenvolvimento de software para dispositivos móveis II** (Aula 09: Consumindo APIs remotas em Flutter).

## Funcionalidades

- Busca de cidades pelo nome (Geocoding API), com até 10 resultados
- Clima atual: temperatura, umidade, vento, precipitação e chuva
- Previsão das próximas 24 horas (temperatura, probabilidade e volume de chuva)
- Previsão diária (temperatura máxima e mínima, chuva total e probabilidade máxima)
- Tratamento dos três estados da tela: carregando, erro (com botão "Tentar novamente") e dados, incluindo lista vazia

## Telas

![Tela de busca](screenshots/search.png)
![Tela de busca_resultado](screenshots/search_result.png)
![Tela de previsão](screenshots/result.png)

## APIs utilizadas

| API | Endpoint |
| --- | --- |
| Geocoding | `https://geocoding-api.open-meteo.com/v1/search` |
| Forecast | `https://api.open-meteo.com/v1/forecast` |

Nenhuma das duas exige cadastro ou chave de API.

## Estrutura do projeto

O código está organizado em camadas (model, service e screen):

```
previsao_tempo/
├── lib/
│   ├── main.dart                         # ponto de entrada e MaterialApp
│   ├── models/
│   │   ├── city.dart                     # City (resultado do geocoding)
│   │   └── forecast.dart                 # Forecast, CurrentWeather, HourlyWeather, DailyWeather
│   ├── services/
│   │   └── weather_service.dart          # searchCities() e fetchForecast()
│   └── screens/
│       ├── busca_cidade_screen.dart      # busca e lista de cidades
│       └── previsao_screen.dart          # previsão atual, horária e diária
├── screenshots/
├── pubspec.yaml
└── README.md
```

| Camada | Responsabilidade |
| --- | --- |
| Model | Classes com `fromJson`, que convertem o JSON em objetos Dart |
| Service | Faz as requisições HTTP (com timeout e verificação do status) e converte a resposta |
| Screen | Widgets e estados da tela (`FutureBuilder`); não conhece HTTP nem JSON |

## Como executar

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado.

```bash
git clone https://github.com/Adryan-Santos/previsao_tempo.git
cd previsao_tempo
flutter pub get
flutter run
```

A permissão `INTERNET` já está configurada em `android/app/src/main/AndroidManifest.xml`.

## Tecnologias

- Flutter / Dart
- Pacote [`http`](https://pub.dev/packages/http)
- Material 3

## Autor

Adryan Santos

## R.A

007194
