import 'package:flutter/material.dart';

import 'screens/busca_cidade_screen.dart';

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
