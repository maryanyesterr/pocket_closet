import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pocket_closet/dashboard.dart';
import 'package:pocket_closet/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Cadastro extends StatefulWidget {
  static String nomeCadastrado = '';
  static String emailCadastrado = '';
  static String senhaCadastrada = '';

  const Cadastro({super.key});

  @override
  State<Cadastro> createState() => _CadastroState();
}

class _CadastroState extends State<Cadastro> {
  // ==========================================================================
  // 1. CONTROLE DE NAVEGAÇÃO ENTRE ETAPAS (1: DADOS, 2: ESTILO, 3: MEDIDAS)
  // ==========================================================================
  final PageController _pageController = PageController();
  int _etapaAtual = 0; // 0 = Dados, 1 = Estilo, 2 = Medidas
  bool _carregando = false;

  // ==========================================================================
  // 2. CONTROLADORES E ESTADOS DA ETAPA 1 (DADOS DA CONTA)
  // ==========================================================================
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _sobrenomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _idadeController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  bool _ocultarSenha = true;
  bool _ocultarConfirmarSenha = true;
  bool _aceitouTermos = false;
  bool _mostrarErroTermos = false;

  bool _nomeEmFoco = false;
  bool _sobrenomeEmFoco = false;
  bool _emailEmFoco = false;
  bool _idadeEmFoco = false;
  bool _senhaEmFoco = false;
  bool _confirmarSenhaEmFoco = false;
  int _forcaSenha = 0;

  // ==========================================================================
  // 3. DADOS DA ETAPA 2 (ESTILO E OBJETIVOS)
  // ==========================================================================
  final Set<String> _selectedStyles = {'Casual', 'Minimalista'};
  final Set<String> _selectedObjectives = {'👗 Montar looks'};

  final List<String> _styles = [
    'Casual',
    'Elegante',
    'Streetwear',
    'Minimalista',
    'Colorido',
    'Romântico',
    'Esportivo',
    'Boho',
    'Gótico',
    'Grunge',
  ];

  final List<String> _objectives = [
    '💸 Economizar',
    '🎀 Organizar',
    '👗 Montar looks',
    '♻️ Sustentabilidade',
    '✈️ Viagens',
    '💼 Trabalho/Faculdade',
  ];

  // ==========================================================================
  // 4. DADOS DA ETAPA 3 (MEDIDAS E TAMANHOS)
  // ==========================================================================
  String _selectedSize = 'M';
  final List<String> _sizes = ['PP', 'P', 'M', 'G', 'GG', 'XGG'];

  final TextEditingController _bustoCtrl = TextEditingController(text: '90');
  final TextEditingController _cinturaCtrl = TextEditingController(text: '80');
  final TextEditingController _quadrilCtrl = TextEditingController(text: '98');
  final TextEditingController _alturaCtrl = TextEditingController(text: '1,68');

  // ==========================================================================
  // 5. PALETA DE CORES (POCKET CLOSET)
  // ==========================================================================
  static const Color roxoProfundo = Color(0xFF3B0A75);
  static const Color roxoPrincipal = Color(0xFF5A189A);
  static const Color roxoVibrante = Color(0xFF7B2CBF);
  static const Color fundoCampo = Color(0xFFF7F5FA);
  static const Color douradoSuave = Color(0xFFF6D655);
  static const Color textoEscuro = Color(0xFF181523);
  static const Color textoSecundario = Color(0xFF6C687A);

  // ==========================================================================
  // 6. CICLO DE VIDA DO WIDGET (INIT E DISPOSE)
  // ==========================================================================
  @override
  void initState() {
    super.initState();
    _senhaController.addListener(_calcularForcaSenha);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _senhaController.removeListener(_calcularForcaSenha);
    _nomeController.dispose();
    _sobrenomeController.dispose();
    _emailController.dispose();
    _idadeController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    _bustoCtrl.dispose();
    _cinturaCtrl.dispose();
    _quadrilCtrl.dispose();
    _alturaCtrl.dispose();
    super.dispose();
  }

  // ==========================================================================
  // 7. LÓGICAS DE VALIDAÇÃO, NAVEGAÇÃO E FINALIZAÇÃO
  // ==========================================================================
  void _calcularForcaSenha() {
    final senha = _senhaController.text;
    int pontos = 0;

    if (senha.length >= 8) pontos++;
    if (RegExp(r'[A-Z]').hasMatch(senha) && RegExp(r'[a-z]').hasMatch(senha)) {
      pontos++;
    }
    if (RegExp(r'[0-9!@#\$&*~]').hasMatch(senha)) pontos++;

    if (pontos != _forcaSenha) {
      setState(() => _forcaSenha = pontos);
    }
  }

    Future<void> _salvarDadosUsuario() async {
    final nomeFormatado = _nomeController.text.trim();
    final emailFormatado = _emailController.text.trim();
    final senhaFormatada = _senhaController.text;

    if (nomeFormatado.isNotEmpty) {
      Cadastro.nomeCadastrado = nomeFormatado;
    }
    if (emailFormatado.isNotEmpty) {
      Cadastro.emailCadastrado = emailFormatado;
    }
    if (senhaFormatada.isNotEmpty) {
      Cadastro.senhaCadastrada = senhaFormatada;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('usuario_nome', Cadastro.nomeCadastrado);
      await prefs.setString('usuario_email', Cadastro.emailCadastrado);
      await prefs.setString('usuario_senha', Cadastro.senhaCadastrada);
      debugPrint('SUCESSO AO SALVAR: ${Cadastro.emailCadastrado}');
    } catch (e) {
      debugPrint('ERRO AO SALVAR NO DISPOSITIVO: $e');
    }
  }


  Future<void> _avancarEtapa() async {
    FocusScope.of(context).unfocus();

    // Validação específica da Etapa 1 (Dados da conta)
    if (_etapaAtual == 0) {
      final formularioValido = _formKey.currentState!.validate();
      if (!_aceitouTermos) {
        setState(() => _mostrarErroTermos = true);
      }
      if (!formularioValido || !_aceitouTermos) return;

      await _salvarDadosUsuario();

      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
    // Avança da Etapa 2 (Estilo) para Etapa 3 (Medidas)
    else if (_etapaAtual == 1) {
      if (_selectedStyles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Selecione pelo menos 1 estilo para continuar.',
            ),
            backgroundColor: roxoProfundo,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        return;
      }
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
    // Finaliza o cadastro na Etapa 3
    else {
      _finalizarCadastroCompleto();
    }
  }

  void _voltarEtapa() {
    if (_etapaAtual > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _finalizarCadastroCompleto() async {
    setState(() => _carregando = true);

    await _salvarDadosUsuario();

    if (!mounted) return;
    setState(() => _carregando = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: douradoSuave),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Conta criada!',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: roxoProfundo,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );

    // Direciona direto para a tela de Login
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Dashboard()),
      (route) => false,
    );
  }

  void _abrirModalTermos(String titulo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textoEscuro,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Ao utilizar o Pocket Closet, seus dados de cadastro, medidas e peças salvas são armazenados com segurança para organizar seu guarda-roupa e sugerir combinações de looks personalizadas.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: textoSecundario,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: roxoPrincipal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      _aceitouTermos = true;
                      _mostrarErroTermos = false;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Li e concordo',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================================================
  // 8. ESTILO PADRONIZADO DOS CAMPOS DE TEXTO
  // ==========================================================================
  InputDecoration _estiloCampo({
    required String hint,
    required IconData icone,
    required bool emFoco,
    Widget? sufixo,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14.5),
      filled: true,
      fillColor: emFoco ? Colors.white : fundoCampo,
      prefixIcon: Icon(
        icone,
        color: emFoco ? roxoPrincipal : textoSecundario,
        size: 21,
      ),
      suffixIcon: sufixo,
      contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: douradoSuave, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.8),
      ),
    );
  }

  Widget _campoComFoco({
    required bool emFoco,
    required ValueChanged onFocusChange,
    required Widget child,
  }) {
    return Focus(
      onFocusChange: onFocusChange,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: emFoco
              ? [
                  BoxShadow(
                    color: roxoPrincipal.withOpacity(0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: child,
      ),
    );
  }

  // ==========================================================================
  // 9. CONSTRUÇÃO PRINCIPAL DA INTERFACE (BUILD)
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.centerRight,
            colors: [roxoProfundo, roxoPrincipal, roxoVibrante],
          ),
        ),
        child: Column(
          children: [
            // ----------------------------------------------------------------
            // BLOCO A: CABEÇALHO SUPERIOR COM A LOGO EM DESTAQUE
            // ----------------------------------------------------------------
            SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Positioned(
                    right: -35,
                    top: -25,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/imgs/logo.png',
                          height: 54,
                          width: 54,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ----------------------------------------------------------------
            // BLOCO B: CARTÃO BRANCO PRINCIPAL COM BORDA AMARELA NO TOPO
            // ----------------------------------------------------------------
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  border: Border(
                    top: BorderSide(color: douradoSuave, width: 4.0),
                  ),
                ),
                child: Column(
                  children: [
                    // --------------------------------------------------------
                    // SUB-BLOCO B1: BARRA DE PROGRESSO E BOTÃO VOLTAR ETAPA
                    // --------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(26, 20, 26, 6),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (_etapaAtual > 0)
                                GestureDetector(
                                  onTap: _voltarEtapa,
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        size: 16,
                                        color: roxoPrincipal,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Voltar',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: roxoPrincipal,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                const SizedBox(width: 50),
                              Text(
                                'Passo ${_etapaAtual + 1} de 3',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: textoSecundario,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: TweenAnimationBuilder(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                              tween: Tween(
                                begin: 0.33,
                                end: (_etapaAtual + 1) / 3,
                              ),
                              builder: (context, value, _) {
                                return Container(
                                  height: 6,
                                  width: double.infinity,
                                  color: const Color(0xFFFFF8DC),
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: value,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        gradient: const LinearGradient(
                                          colors: [
                                            roxoPrincipal,
                                            roxoVibrante,
                                            Color(0xFFF5B800),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    // --------------------------------------------------------
                    // SUB-BLOCO B2: CONTEÚDO DAS 3 ETAPAS (PAGEVIEW)
                    // --------------------------------------------------------
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        onPageChanged: (index) {
                          setState(() => _etapaAtual = index);
                        },
                        children: [
                          _buildEtapaDados(),
                          _buildEtapaEstilo(),
                          _buildEtapaMedidas(),
                        ],
                      ),
                    ),
                    // --------------------------------------------------------
                    // SUB-BLOCO B3: BOTÃO FIXO NO RODAPÉ E LINK PARA LOGIN
                    // --------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(26, 8, 26, 20),
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 55,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF4C0D8A), Color(0xFF7B1FA2)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF4C0D8A)
                                      .withOpacity(0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: _carregando ? null : _avancarEtapa,
                              child: _carregando
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Text(
                                      _etapaAtual < 2
                                          ? "Próximo"
                                          : "Pronto, criar conta",
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                            ),
                          ),
                          if (_etapaAtual == 0) ...[
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "Já tem uma conta? ",
                                  style: TextStyle(
                                    color: textoSecundario,
                                    fontSize: 14,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const Login(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    "Entrar agora",
                                    style: TextStyle(
                                      color: roxoPrincipal,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // ETAPA 1: DADOS BÁSICOS DE CADASTRO
  // ==========================================================================
  Widget _buildEtapaDados() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 12, 26, 16),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Column(
                children: [
                  Text(
                    "Criar conta",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: textoEscuro,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    "Comece grátis! O seu estilo organizado nunca esteve tão fácil.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            // Nome e Sobrenome
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Nome",
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: textoEscuro,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _campoComFoco(
                        emFoco: _nomeEmFoco,
                        onFocusChange: (f) => setState(() => _nomeEmFoco = f),
                        child: TextFormField(
                          controller: _nomeController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(
                            fontSize: 15,
                            color: textoEscuro,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: _estiloCampo(
                            hint: "Ana",
                            icone: Icons.person_outline_rounded,
                            emFoco: _nomeEmFoco,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Obrigatório';
                            }
                            if (v.trim().length < 2) return 'Muito curto';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Sobrenome",
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: textoEscuro,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _campoComFoco(
                        emFoco: _sobrenomeEmFoco,
                        onFocusChange: (f) =>
                            setState(() => _sobrenomeEmFoco = f),
                        child: TextFormField(
                          controller: _sobrenomeController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(
                            fontSize: 15,
                            color: textoEscuro,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: _estiloCampo(
                            hint: "Silva",
                            icone: Icons.badge_outlined,
                            emFoco: _sobrenomeEmFoco,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Obrigatório';
                            }
                            if (v.trim().length < 2) return 'Muito curto';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // E-mail
            const Text(
              "E-mail",
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: textoEscuro,
              ),
            ),
            const SizedBox(height: 8),
            _campoComFoco(
              emFoco: _emailEmFoco,
              onFocusChange: (f) => setState(() => _emailEmFoco = f),
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                style: const TextStyle(
                  fontSize: 15,
                  color: textoEscuro,
                  fontWeight: FontWeight.w500,
                ),
                decoration: _estiloCampo(
                  hint: "seuemail@dominio.com",
                  icone: Icons.mail_outline_rounded,
                  emFoco: _emailEmFoco,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Informe seu e-mail para continuar';
                  }
                  final emailRegex = RegExp(r'^[\w-.]+@([\w-]+.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(v.trim())) {
                    return 'Digite um endereço de e-mail válido';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 16),
            // Idade
            const Text(
              "Idade",
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: textoEscuro,
              ),
            ),
            const SizedBox(height: 8),
            _campoComFoco(
              emFoco: _idadeEmFoco,
              onFocusChange: (f) => setState(() => _idadeEmFoco = f),
              child: TextFormField(
                controller: _idadeController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                style: const TextStyle(
                  fontSize: 15,
                  color: textoEscuro,
                  fontWeight: FontWeight.w500,
                ),
                decoration: _estiloCampo(
                  hint: "21",
                  icone: Icons.cake_outlined,
                  emFoco: _idadeEmFoco,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Informe sua idade';
                  }
                  final idade = int.tryParse(v.trim());
                  if (idade == null || idade <= 0 || idade > 130) {
                    return 'Digite uma idade válida';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 16),
            // Senha
            const Text(
              "Senha",
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: textoEscuro,
              ),
            ),
            const SizedBox(height: 8),
            _campoComFoco(
              emFoco: _senhaEmFoco,
              onFocusChange: (f) => setState(() => _senhaEmFoco = f),
              child: TextFormField(
                controller: _senhaController,
                obscureText: _ocultarSenha,
                textInputAction: TextInputAction.next,
                style: const TextStyle(
                  fontSize: 15,
                  color: textoEscuro,
                  fontWeight: FontWeight.w500,
                ),
                decoration: _estiloCampo(
                  hint: "mínimo de 8 caracteres",
                  icone: Icons.lock_outline_rounded,
                  emFoco: _senhaEmFoco,
                  sufixo: IconButton(
                    icon: Icon(
                      _ocultarSenha
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: textoSecundario,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _ocultarSenha = !_ocultarSenha),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Crie uma senha para proteger sua conta';
                  }
                  if (v.length < 8) {
                    return 'A senha deve ter no mínimo 8 caracteres';
                  }
                  return null;
                },
              ),
            ),
            if (_senhaController.text.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _forcaSenha / 3,
                        minHeight: 5,
                        backgroundColor: Colors.grey.shade200,
                        color: _forcaSenha == 1
                            ? Colors.redAccent
                            : (_forcaSenha == 2 ? Colors.orange : Colors.green),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _forcaSenha <= 1
                        ? "Fraca"
                        : (_forcaSenha == 2 ? "Média" : "Forte"),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _forcaSenha <= 1
                          ? Colors.redAccent
                          : (_forcaSenha == 2 ? Colors.orange : Colors.green),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            // Confirmar senha
            const Text(
              "Confirmar senha",
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: textoEscuro,
              ),
            ),
            const SizedBox(height: 8),
            _campoComFoco(
              emFoco: _confirmarSenhaEmFoco,
              onFocusChange: (f) => setState(() => _confirmarSenhaEmFoco = f),
              child: TextFormField(
                controller: _confirmarSenhaController,
                obscureText: _ocultarConfirmarSenha,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _avancarEtapa(),
                style: const TextStyle(
                  fontSize: 15,
                  color: textoEscuro,
                  fontWeight: FontWeight.w500,
                ),
                decoration: _estiloCampo(
                  hint: "digite a senha novamente",
                  icone: Icons.lock_reset_rounded,
                  emFoco: _confirmarSenhaEmFoco,
                  sufixo: IconButton(
                    icon: Icon(
                      _ocultarConfirmarSenha
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: textoSecundario,
                      size: 20,
                    ),
                    onPressed: () => setState(
                      () => _ocultarConfirmarSenha = !_ocultarConfirmarSenha,
                    ),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Confirme sua senha para continuar';
                  }
                  if (v != _senhaController.text) {
                    return 'As senhas não coincidem';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 18),
            // Termos de uso e privacidade
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _aceitouTermos,
                    activeColor: roxoPrincipal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    side: BorderSide(
                      color: _mostrarErroTermos
                          ? Colors.redAccent
                          : Colors.grey.shade400,
                      width: 1.5,
                    ),
                    onChanged: (valor) {
                      setState(() {
                        _aceitouTermos = valor ?? false;
                        if (_aceitouTermos) _mostrarErroTermos = false;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 13,
                        color: textoSecundario,
                        height: 1.35,
                      ),
                      children: [
                        const TextSpan(text: "Li e concordo com os "),
                        TextSpan(
                          text: "Termos de Uso",
                          style: const TextStyle(
                            color: roxoPrincipal,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => _abrirModalTermos("Termos de Uso"),
                        ),
                        const TextSpan(text: " e a "),
                        TextSpan(
                          text: "Política de Privacidade",
                          style: const TextStyle(
                            color: roxoPrincipal,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () =>
                                _abrirModalTermos("Política de Privacidade"),
                        ),
                        const TextSpan(text: "."),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_mostrarErroTermos) ...[
              const SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Text(
                  'Você precisa aceitar os Termos de Uso e Privacidade para continuar.',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // ETAPA 2: SEU ESTILO E OBJETIVOS
  // ==========================================================================
  Widget _buildEtapaEstilo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 12, 26, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Seu estilo',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: textoEscuro,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Quais estilos predominam na sua rotina?',
            style: TextStyle(
              fontSize: 14,
              color: textoSecundario,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: _styles.map((style) {
              final isSelected = _selectedStyles.contains(style);
              return _SelectablePill(
                text: style,
                isSelected: isSelected,
                onTap: () {
                  setState(() {
                    isSelected
                        ? _selectedStyles.remove(style)
                        : _selectedStyles.add(style);
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 30),
          const Text(
            'Seus objetivos',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: textoEscuro,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'O que você busca melhorar no seu guarda-roupa?',
            style: TextStyle(fontSize: 13.5, color: textoSecundario),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: _objectives.map((objective) {
              final isSelected = _selectedObjectives.contains(objective);
              return _SelectablePill(
                text: objective,
                isSelected: isSelected,
                onTap: () {
                  setState(() {
                    isSelected
                        ? _selectedObjectives.remove(objective)
                        : _selectedObjectives.add(objective);
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // ETAPA 3: SUAS MEDIDAS E TAMANHO
  // ==========================================================================
  Widget _buildEtapaMedidas() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 12, 26, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suas medidas',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: textoEscuro,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Para sugestões mais precisas de combinações e caimento.',
            style: TextStyle(
              fontSize: 14,
              color: textoSecundario,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _MeasureCard(
                  title: 'Busto',
                  unit: 'cm',
                  controller: _bustoCtrl,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _MeasureCard(
                  title: 'Cintura',
                  unit: 'cm',
                  controller: _cinturaCtrl,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MeasureCard(
                  title: 'Quadril',
                  unit: 'cm',
                  controller: _quadrilCtrl,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _MeasureCard(
                  title: 'Altura',
                  unit: 'm',
                  controller: _alturaCtrl,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'Tamanho padrão',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: textoEscuro,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _sizes.map((size) {
              final isSelected = _selectedSize == size;
              return GestureDetector(
                onTap: () => setState(() => _selectedSize = size),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? roxoPrincipal : const Color(0xFFF4EAFF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? douradoSuave : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    size,
                    style: TextStyle(
                      color: isSelected ? Colors.white : roxoPrincipal,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGETS AUXILIARES (CHIPS E CARDS DE MEDIDAS)
// ============================================================================
class _SelectablePill extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;
  const _SelectablePill({
    required this.text,
    required this.isSelected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEDE2FA) : const Color(0xFFF6F2FA),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFFF5B800) : Colors.transparent,
            width: isSelected ? 2.0 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFF6D655).withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: const Color(0xFF5A189A),
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}

class _MeasureCard extends StatelessWidget {
  final String title;
  final String unit;
  final TextEditingController controller;
  const _MeasureCard({
    required this.title,
    required this.unit,
    required this.controller,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F5FA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF6C687A),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      color: Color(0xFF5A189A),
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                unit,
                style: const TextStyle(
                  color: Color(0xFF5A189A),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
