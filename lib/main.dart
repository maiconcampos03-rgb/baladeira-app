import 'package:flutter/material.dart';

void main() {
  runApp(const BaladeiraApp());
}

class BaladeiraApp extends StatelessWidget {
  const BaladeiraApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brandGreen = Color(0xFF176B3A);
    return MaterialApp(
      title: 'Baladeira',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brandGreen),
        scaffoldBackgroundColor: const Color(0xFFF7F8F6),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.sports_handball, size: 76, color: Color(0xFF176B3A)),
                  const SizedBox(height: 18),
                  Text(
                    'BALADEIRA',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'O esporte, os confrontos e os palpites.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 28),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: const [
                          Icon(Icons.emoji_events_outlined, size: 36),
                          SizedBox(height: 10),
                          Text(
                            'A primeira versão está sendo preparada.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Os palpites usarão somente pontos virtuais, sem compra, saque ou conversão em dinheiro.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
