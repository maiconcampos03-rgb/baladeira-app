import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'services/google_auth_service.dart';
import 'services/user_profile_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } on FirebaseException {
    // O app continua abrindo em modo de demonstração até a configuração
    // privada do Firebase ser adicionada ao processo de compilação.
  } catch (_) {
    // Não impedir a navegação visual por falta de configuração externa.
  }
  runApp(BaladeiraApp(firebaseReady: firebaseReady));
}

const brand = Color(0xFF176B3A);
const ink = Color(0xFF17231B);
const muted = Color(0xFF66736A);
const canvas = Color(0xFFF4F6F3);

class BaladeiraApp extends StatelessWidget {
  final bool firebaseReady;
  const BaladeiraApp({super.key, required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Baladeira',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: brand),
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE7ECE7)),
          ),
        ),
      ),
      home: MainNavigation(firebaseReady: firebaseReady),
    );
  }
}

class MainNavigation extends StatefulWidget {
  final bool firebaseReady;
  const MainNavigation({super.key, required this.firebaseReady});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      const MatchesPage(),
      const RankingPage(),
      ProfilePage(firebaseReady: widget.firebaseReady),
    ];
    return Scaffold(
      body: IndexedStack(index: selected, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCEBDD),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.sports), selectedIcon: Icon(Icons.sports), label: 'Confrontos'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: 'Ranking'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.sports_handball, color: Colors.white, size: 27),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('BALADEIRA', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: ink)),
                  Text('Esporte • Confrontos • Palpites', style: TextStyle(fontSize: 12, color: muted)),
                ]),
              ),
              IconButton(onPressed: () => _notice(context, 'As notificações estarão disponíveis nas próximas etapas.'), icon: const Icon(Icons.notifications_none_rounded)),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF145B32), Color(0xFF23834B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('BEM-VINDO AO JOGO', style: TextStyle(color: Color(0xFFD5EBDD), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 10),
              const Text('Mira firme.\nRespeito sempre.', style: TextStyle(color: Colors.white, fontSize: 28, height: 1.12, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              const Text('Acompanhe os confrontos e participe com pontos virtuais.', style: TextStyle(color: Colors.white, fontSize: 14)),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)),
                onPressed: () => _notice(context, 'A área de confrontos será conectada ao banco de dados na próxima etapa.'),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Explorar confrontos'),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          const SectionHeading(title: 'Seu resumo', subtitle: 'Sua conta será ativada no primeiro acesso.'),
          const SizedBox(height: 10),
          Row(children: const [
            Expanded(child: SummaryCard(icon: Icons.account_balance_wallet_outlined, label: 'Saldo inicial', value: '1.000', suffix: 'pontos')),
            SizedBox(width: 10),
            Expanded(child: SummaryCard(icon: Icons.military_tech_outlined, label: 'Rating inicial', value: '1.000', suffix: 'pontos')),
          ]),
          const SizedBox(height: 22),
          const SectionHeading(title: 'Em destaque', subtitle: 'Exemplo visual de como os confrontos serão apresentados.'),
          const SizedBox(height: 10),
          const MatchPreviewCard(),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: const Color(0xFFEAF1E9), borderRadius: BorderRadius.circular(16)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline, color: brand),
              SizedBox(width: 10),
              Expanded(child: Text('O Baladeira usa apenas pontos fictícios. Não há compra, saque ou conversão em dinheiro.', style: TextStyle(color: Color(0xFF35523D), fontSize: 12, height: 1.4))),
            ]),
          ),
        ],
      ),
    );
  }
}

class MatchesPage extends StatelessWidget {
  const MatchesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      const PageTitle(title: 'Confrontos', subtitle: 'Acompanhe os duelos e seus resultados.'),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: const Row(children: [
        Icon(Icons.filter_list, color: brand),
        SizedBox(width: 10),
        Expanded(child: Text('Todos os confrontos', style: TextStyle(fontWeight: FontWeight.w700, color: ink))),
        Icon(Icons.keyboard_arrow_down, color: muted),
      ])),
      const SizedBox(height: 14),
      const MatchPreviewCard(),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: const [
        Icon(Icons.event_available_outlined, size: 34, color: muted),
        SizedBox(height: 8),
        Text('Mais confrontos em breve', style: TextStyle(fontWeight: FontWeight.bold, color: ink)),
        SizedBox(height: 4),
        Text('Os duelos reais aparecerão aqui quando o moderador cadastrar a programação.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
      ]))),
    ]));
  }
}

class RankingPage extends StatelessWidget {
  const RankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      const PageTitle(title: 'Ranking', subtitle: 'Destaque para desempenho e regularidade.'),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('RANKING DE JOGADORES', style: TextStyle(color: Color(0xFFD8EADD), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
        SizedBox(height: 8),
        Text('Os melhores da baladeira', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        SizedBox(height: 5),
        Text('A classificação será calculada pelo rating dos confrontos confirmados.', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ])),
      const SizedBox(height: 14),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: const [
        Icon(Icons.leaderboard_outlined, size: 38, color: muted),
        SizedBox(height: 8),
        Text('Ranking ainda sem jogadores', style: TextStyle(fontWeight: FontWeight.bold, color: ink)),
        SizedBox(height: 5),
        Text('Quando os jogadores forem cadastrados, a classificação aparecerá aqui.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 12)),
      ]))),
    ]));
  }
}

class ProfilePage extends StatefulWidget {
  final bool firebaseReady;
  const ProfilePage({super.key, required this.firebaseReady});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool signingIn = false;
  String? signedInEmail;
  String? signedInName;

  Future<void> _signIn() async {
    if (!widget.firebaseReady) {
      _notice(context, 'Firebase ainda não foi configurado nesta versão.');
      return;
    }
    setState(() => signingIn = true);
    try {
      final user = await GoogleAuthService.signIn();
      if (user == null) return;
      final profile = await UserProfileService.ensureProfile(user);
      if (!mounted) return;
      setState(() {
        signedInEmail = user.email;
        signedInName = (profile['displayName'] as String?) ?? user.displayName;
      });
      _notice(context, 'Bem-vindo ao Baladeira! Seu perfil está pronto com 1.000 pontos virtuais.');
    } catch (error) {
      if (mounted) _notice(context, 'Não foi possível entrar com Google. Verifique a configuração do Firebase.');
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      const PageTitle(title: 'Meu perfil', subtitle: 'Sua identidade dentro do Baladeira.'),
      const SizedBox(height: 22),
      Center(child: Column(children: [
        const CircleAvatar(radius: 42, backgroundColor: Color(0xFFDCEBDD), child: Icon(Icons.person, size: 42, color: brand)),
        const SizedBox(height: 12),
        Text(signedInName ?? 'Visitante', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
        Text(signedInEmail ?? 'Perfil ainda não configurado', style: const TextStyle(color: muted, fontSize: 12)),
      ])),
      const SizedBox(height: 22),
      Card(child: Column(children: [
        ProfileRow(
          icon: Icons.login,
          title: signedInEmail == null ? 'Entrar com Google' : 'Conta conectada',
          subtitle: signingIn ? 'Conectando...' : (widget.firebaseReady ? 'Autenticação Firebase disponível' : 'Aguardando configuração Firebase'),
          onTap: signingIn ? () {} : _signIn,
        ),
        const Divider(height: 1, indent: 54),
        ProfileRow(icon: Icons.history, title: 'Meu histórico', subtitle: 'Seus palpites e resultados', onTap: () => _notice(context, 'O histórico será habilitado após a integração com o banco de dados.')),
        const Divider(height: 1, indent: 54),
        ProfileRow(icon: Icons.help_outline, title: 'Como funciona', subtitle: 'Regras dos pontos virtuais', onTap: () => showDialog(context: context, builder: (context) => AlertDialog(title: const Text('Como funciona'), content: const Text('Cada conta começa com 1.000 pontos virtuais. O limite de cada palpite é 30% do saldo disponível. Os pontos não podem ser comprados, sacados ou convertidos em dinheiro.'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendi'))]))),
      ])),
    ]));
  }
}

class PageTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const PageTitle({required this.title, required this.subtitle, super.key});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: ink)),
    const SizedBox(height: 4),
    Text(subtitle, style: const TextStyle(color: muted, fontSize: 13)),
  ]);
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  const SectionHeading({required this.title, required this.subtitle, super.key});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink)),
    const SizedBox(height: 3),
    Text(subtitle, style: const TextStyle(fontSize: 12, color: muted)),
  ]);
}

class SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String suffix;
  const SummaryCard({required this.icon, required this.label, required this.value, required this.suffix, super.key});

  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: brand),
    const SizedBox(height: 10),
    Text(label, style: const TextStyle(color: muted, fontSize: 11)),
    const SizedBox(height: 3),
    Text(value, style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 23)),
    Text(suffix, style: const TextStyle(color: muted, fontSize: 11)),
  ])));
}

class MatchPreviewCard extends StatelessWidget {
  const MatchPreviewCard({super.key});

  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
    Row(children: const [
      Icon(Icons.circle, size: 8, color: Color(0xFFD49A35)),
      SizedBox(width: 7),
      Text('MODELO DE CONFRONTO', style: TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: .8)),
      Spacer(),
      Text('50% • 50%', style: TextStyle(color: brand, fontWeight: FontWeight.w800, fontSize: 12)),
    ]),
    const SizedBox(height: 16),
    Row(children: const [
      Expanded(child: PlayerName(name: 'Jogador A', initials: 'A')),
      Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('VS', style: TextStyle(color: muted, fontWeight: FontWeight.w900))),
      Expanded(child: PlayerName(name: 'Jogador B', initials: 'B', alignEnd: true)),
    ]),
    const SizedBox(height: 16),
    const Divider(height: 1),
    const SizedBox(height: 12),
    const Row(children: [
      Icon(Icons.lock_outline, size: 15, color: muted),
      SizedBox(width: 6),
      Expanded(child: Text('Exemplo visual • palpites ainda indisponíveis', style: TextStyle(color: muted, fontSize: 11))),
      Text('Detalhes', style: TextStyle(color: brand, fontWeight: FontWeight.bold, fontSize: 11)),
    ]),
  ])));
}

class PlayerName extends StatelessWidget {
  final String name;
  final String initials;
  final bool alignEnd;
  const PlayerName({required this.name, required this.initials, this.alignEnd = false, super.key});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
    CircleAvatar(radius: 22, backgroundColor: const Color(0xFFE5EEE6), child: Text(initials, style: const TextStyle(color: brand, fontWeight: FontWeight.w900))),
    const SizedBox(height: 7),
    Text(name, style: const TextStyle(color: ink, fontWeight: FontWeight.bold, fontSize: 13)),
    const Text('Rating 1.000', style: TextStyle(color: muted, fontSize: 10)),
  ]);
}

class ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const ProfileRow({required this.icon, required this.title, required this.subtitle, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: brand),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: ink, fontSize: 14)),
    subtitle: Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
    trailing: const Icon(Icons.chevron_right, color: muted),
    onTap: onTap,
  );
}

void _notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}
