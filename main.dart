import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const CoinFlipApp());

enum FlipMode { random, heads, tails }

class CoinFlipApp extends StatelessWidget {
  const CoinFlipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CoinFlip',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101014),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE7B94F),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const CoinFlipHome(),
    );
  }
}

class CoinFlipHome extends StatefulWidget {
  const CoinFlipHome({super.key});

  @override
  State<CoinFlipHome> createState() => _CoinFlipHomeState();
}

class _CoinFlipHomeState extends State<CoinFlipHome>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _turnAnimation;

  final Random _random = Random();
  final List<String> _history = [];

  FlipMode _mode = FlipMode.random;
  bool? _isHeads;
  bool _isFlipping = false;
  int _headsCount = 0;
  int _tailsCount = 0;
  int _flipNumber = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );
    _turnAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _flipCoin() async {
    if (_isFlipping) return;

    setState(() => _isFlipping = true);

    // Le mode sélectionné détermine le résultat de la démonstration.
    final bool result = switch (_mode) {
      FlipMode.random => _random.nextBool(),
      FlipMode.heads => true,
      FlipMode.tails => false,
    };

    await _controller.forward(from: 0);

    if (!mounted) return;
    setState(() {
      _isHeads = result;
      _isFlipping = false;
      _flipNumber++;
      if (result) {
        _headsCount++;
      } else {
        _tailsCount++;
      }
      _history.insert(0, '${result ? "PILE" : "FACE"}  •  Essai $_flipNumber');
      if (_history.length > 12) _history.removeLast();
    });
  }

  String get _modeLabel => switch (_mode) {
        FlipMode.random => 'ALÉATOIRE',
        FlipMode.heads => '100 % PILE',
        FlipMode.tails => '100 % FACE',
      };

  @override
  Widget build(BuildContext context) {
    final resultText = _isHeads == null
        ? 'PRÊT À LANCER'
        : (_isHeads! ? 'PILE !' : 'FACE !');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'COINFLIP',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 3),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          children: [
            const Text(
              'PILE OU FACE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFE7B94F),
                letterSpacing: 4,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'À toi de jouer.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 210,
              child: Center(
                child: AnimatedBuilder(
                  animation: _turnAnimation,
                  builder: (context, child) {
                    final turns = _isFlipping ? 5.0 : 0.0;
                    final angle = _turnAnimation.value * turns * pi;
                    final showHeads = _isHeads ?? true;
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(angle),
                      child: child,
                    );
                  },
                  child: _CoinFace(isHeads: _isHeads ?? true),
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Text(
                _isFlipping ? 'LA PIÈCE TOURNE…' : resultText,
                key: ValueKey('${_isFlipping}_$resultText'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFE7B94F),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 58,
              child: FilledButton(
                onPressed: _isFlipping ? null : _flipCoin,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFE7B94F),
                  foregroundColor: const Color(0xFF17130A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  _isFlipping ? 'EN COURS…' : 'LANCER LA PIÈCE',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            _sectionTitle('MODE DE LANCEMENT'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1B22),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                children: [
                  _modeTile(FlipMode.random, 'Aléatoire', 'Pile ou face au hasard'),
                  _modeTile(FlipMode.heads, '100 % Pile', 'Résultat de démonstration : pile'),
                  _modeTile(FlipMode.tails, '100 % Face', 'Résultat de démonstration : face'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionTitle('STATISTIQUES'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _statCard('PILE', _headsCount.toString())),
                const SizedBox(width: 12),
                Expanded(child: _statCard('FACE', _tailsCount.toString())),
                const SizedBox(width: 12),
                Expanded(child: _statCard('TOTAL', _flipNumber.toString())),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitle('HISTORIQUE'),
                TextButton(
                  onPressed: _history.isEmpty
                      ? null
                      : () => setState(() {
                            _history.clear();
                            _headsCount = 0;
                            _tailsCount = 0;
                            _flipNumber = 0;
                            _isHeads = null;
                          }),
                  child: const Text('Effacer'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (_history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  'Tes lancers apparaîtront ici.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38),
                ),
              )
            else
              ..._history.map(
                (entry) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1B22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(entry, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            const SizedBox(height: 10),
            const Text(
              'Le mode choisi est affiché ici pour les démonstrations.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white30, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeTile(FlipMode mode, String title, String subtitle) {
    final selected = _mode == mode;
    return RadioListTile<FlipMode>(
      value: mode,
      groupValue: _mode,
      onChanged: _isFlipping ? null : (value) => setState(() => _mode = value!),
      activeColor: const Color(0xFFE7B94F),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.white54)),
      dense: true,
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          letterSpacing: 2,
          color: Colors.white60,
          fontWeight: FontWeight.w800,
        ),
      );

  Widget _statCard(String label, String value) => Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1B22),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.white54, letterSpacing: 1)),
          ],
        ),
      );
}

class _CoinFace extends StatelessWidget {
  const _CoinFace({required this.isHeads});

  final bool isHeads;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 174,
      height: 174,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE6A0), Color(0xFFD49A2D), Color(0xFF8F5D13)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE7B94F).withOpacity(0.22),
            blurRadius: 35,
            spreadRadius: 5,
          ),
        ],
        border: Border.all(color: const Color(0xFFFFE8AE), width: 5),
      ),
      child: Container(
        margin: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF8F5D13), width: 2),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isHeads ? Icons.account_balance : Icons.stars_rounded,
                size: 49,
                color: const Color(0xFF69420B),
              ),
              const SizedBox(height: 5),
              Text(
                isHeads ? 'PILE' : 'FACE',
                style: const TextStyle(
                  color: Color(0xFF69420B),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 
