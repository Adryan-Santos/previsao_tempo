import 'package:flutter/material.dart';

import '../models/city.dart';
import '../services/weather_service.dart';
import 'previsao_screen.dart';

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
