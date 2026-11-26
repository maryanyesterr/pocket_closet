import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pocket_closet/cadastro.dart';
import 'package:pocket_closet/login.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Controlador da animação da logo (duração de 1.5 segundos)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Efeito suave de crescimento (zoom-in elegante)
    _scaleAnimation = Tween<double>(
      begin: 0.75,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    // Efeito suave de aparição (fade-in)
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    // Inicia a animação
    _controller.forward();

    // Aguarda 3 segundos e navega para a tela de apresentação/login
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const TelaBoasVindas(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE5DCFF), // Lilás bem claro no topo
              Color(0xFF9F8CE8), // Lilás intermediário
              Color(0xFF5E43B8), // Roxo vibrante na base
            ],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Image.asset(
                'assets/imgs/logo.png',
                width: 300,
                height: 300,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// TELA DE BOAS-VINDAS / OPÇÕES DE ACESSO
// ============================================================================

class TelaBoasVindas extends StatelessWidget {
  const TelaBoasVindas({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> recursos = [
      {'icon': Icons.style, 'label': 'IA de looks'},
      {'icon': Icons.calendar_today, 'label': 'Planejador'},
      {'icon': Icons.eco, 'label': 'Sustentável'},
      {'icon': Icons.wb_sunny, 'label': 'Clima'},
      {'icon': Icons.people, 'label': 'Comunidade'},
    ];

    const Color roxoPrincipal = Color.fromRGBO(81, 17, 147, 1);
    const Color roxoDestaque = Color(0xFF6A1B9A);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Logo com o texto "ocket Closet" aparecendo e desaparecendo
            const _AnimatedPocketLogo(),

            const SizedBox(height: 8),
            Text(
              "Seu estilo, organizado",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                "Guarda-roupa virtual inteligente com IA para montar looks incríveis todos os dias.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black87),
              ),
            ),

            // Área central com os cards um embaixo do outro pulsando
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(recursos.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _FloatingFeatureCard(
                          icon: recursos[index]['icon'],
                          label: recursos[index]['label'],
                          index: index,
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),

            // Botões inferiores
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: roxoDestaque,
                      elevation: 3,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const Login()),
                      );
                    },

                    child: const Text(
                      "Já tenho conta",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: roxoPrincipal,
                      side: const BorderSide(color: roxoPrincipal, width: 1.8),
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const Cadastro()),
                      );
                    },
                    child: const Text(
                      "Criar conta grátis",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// WIDGET DA LOGO COM O TEXTO APARECENDO E DESAPARECENDO SEM CORTAR O "O"
// ============================================================================

class _AnimatedPocketLogo extends StatefulWidget {
  const _AnimatedPocketLogo();

  @override
  State<_AnimatedPocketLogo> createState() => _AnimatedPocketLogoState();
}

class _AnimatedPocketLogoState extends State<_AnimatedPocketLogo> {
  bool _showText = true;

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  void _startLoop() async {
    while (mounted) {
      await Future.delayed(const Duration(milliseconds: 2600));
      if (!mounted) return;
      setState(() => _showText = false);

      await Future.delayed(const Duration(milliseconds: 1600));
      if (!mounted) return;
      setState(() => _showText = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color roxoPrincipal = Color.fromRGBO(81, 17, 147, 1);

    return SizedBox(
      height: 64,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Image.asset('assets/imgs/logo.png', height: 60, fit: BoxFit.contain),

          // Usa TweenAnimationBuilder no widthFactor para abrir/fechar sem cortar o texto
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 1.0, end: _showText ? 1.0 : 0.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
            builder: (context, factor, child) {
              return Opacity(
                opacity: factor.clamp(0.0, 1.0),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  widthFactor: factor,
                  child: child,
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(bottom: 1), // Altura na base
              child: Transform.translate(
                offset: const Offset(-12, 0),
                child: const Text(
                  "ocket Closet",
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                    color: roxoPrincipal,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET DOS CARDS COM EFEITO DE PULSAÇÃO CONTÍNUA
// ============================================================================

class _FloatingFeatureCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final int index;
  const _FloatingFeatureCard({
    required this.icon,
    required this.label,
    required this.index,
  });
  @override
  State<_FloatingFeatureCard> createState() => _FloatingFeatureCardState();
}

class _FloatingFeatureCardState extends State<_FloatingFeatureCard> {
  double _targetScale = 1.04;
  bool _started = false;
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.index * 220), () {
      if (mounted) {
        setState(() {
          _started = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.97, end: _started ? _targetScale : 0.97),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeInOut,
      onEnd: () {
        if (mounted && _started) {
          setState(() {
            _targetScale = _targetScale == 1.04 ? 0.97 : 1.04;
          });
        }
      },
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: 240,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color.fromRGBO(246, 214, 85, 1),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color.fromRGBO(81, 17, 147, 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.icon,
              size: 20,
              color: const Color.fromRGBO(81, 17, 147, 1),
            ),
            const SizedBox(width: 10),
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color.fromRGBO(81, 17, 147, 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
