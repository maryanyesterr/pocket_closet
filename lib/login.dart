import 'package:flutter/material.dart';
import 'package:pocket_closet/cadastro.dart';
import 'package:pocket_closet/dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  // ==========================================================================
  // 1. CONTROLADORES E ESTADOS DA TELA
  // ==========================================================================
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  bool _ocultarSenha = true;
  bool _carregando = false;
  bool _emailEmFoco = false;
  bool _senhaEmFoco = false;
  bool _formularioValido = false;

  // ==========================================================================
  // 2. PALETA DE CORES (POCKET CLOSET)
  // ==========================================================================
  static const Color roxoProfundo = Color(0xFF3B0A75);
  static const Color roxoPrincipal = Color(0xFF5A189A);
  static const Color roxoVibrante = Color(0xFF7B2CBF);
  static const Color fundoCampo = Color(0xFFF7F5FA);
  static const Color douradoSuave = Color(0xFFF6D655);
  static const Color textoEscuro = Color(0xFF181523);
  static const Color textoSecundario = Color(0xFF6C687A);

  // ==========================================================================
  // 3. CICLO DE VIDA DO WIDGET (INIT E DISPOSE)
  // ==========================================================================
  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validarFormularioDinamicamente);
    _senhaController.addListener(_validarFormularioDinamicamente);
    _carregarEmailCadastrado();
  }

  Future<void> _carregarEmailCadastrado() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final emailSalvo = prefs.getString('usuario_email') ?? Cadastro.emailCadastrado;
      final senhaSalva = prefs.getString('usuario_senha') ?? Cadastro.senhaCadastrada;
      final nomeSalvo = prefs.getString('usuario_nome') ?? Cadastro.nomeCadastrado;

      if (emailSalvo.isNotEmpty) Cadastro.emailCadastrado = emailSalvo;
      if (senhaSalva.isNotEmpty) Cadastro.senhaCadastrada = senhaSalva;
      if (nomeSalvo.isNotEmpty) Cadastro.nomeCadastrado = nomeSalvo;

      if (emailSalvo.isNotEmpty && mounted) {
        setState(() {
          _emailController.text = emailSalvo;
        });
      }
      debugPrint('DADOS CARREGADOS NO LOGIN: $emailSalvo');
    } catch (e) {
      debugPrint('ERRO AO CARREGAR NO LOGIN: $e');
    }
  }


  @override
  void dispose() {
    _emailController.removeListener(_validarFormularioDinamicamente);
    _senhaController.removeListener(_validarFormularioDinamicamente);
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  // ==========================================================================
  // 4. LÓGICA DE VALIDAÇÃO E AUTENTICAÇÃO
  // ==========================================================================
  void _validarFormularioDinamicamente() {
    final email = _emailController.text.trim();
    final senha = _senhaController.text;
    final emailRegex = RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$');

    final valido = emailRegex.hasMatch(email) && senha.length >= 6;
    if (valido != _formularioValido) {
      setState(() {
        _formularioValido = valido;
      });
    }
  }

  Future<void> _fazerLogin() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _carregando = true);

    String emailSalvo = Cadastro.emailCadastrado;
    String senhaSalva = Cadastro.senhaCadastrada;

    // Busca no armazenamento local caso o app tenha sido fechado e reaberto
    if (emailSalvo.isEmpty || senhaSalva.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        emailSalvo = prefs.getString('usuario_email') ?? '';
        senhaSalva = prefs.getString('usuario_senha') ?? '';

        final nomeSalvo = prefs.getString('usuario_nome') ?? '';
        if (nomeSalvo.isNotEmpty) {
          Cadastro.nomeCadastrado = nomeSalvo;
        }
      } catch (e) {
        debugPrint('Erro ao ler dados salvos: $e');
      }
    }

    final emailDigitado = _emailController.text.trim();
    final senhaDigitada = _senhaController.text;

    // 1. Verifica se alguma conta já foi criada
    if (emailSalvo.isEmpty || senhaSalva.isEmpty) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Nenhuma conta encontrada. Crie uma conta primeiro.',
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    // 2. Valida se o e-mail e a senha digitados conferem com o cadastro
    if (emailDigitado.toLowerCase() != emailSalvo.toLowerCase() ||
        senhaDigitada != senhaSalva) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('E-mail ou senha incorretos.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _carregando = false);

    // 3. Tudo válido: entra no Dashboard
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Dashboard()),
      (route) => false,
    );
  }

  // ==========================================================================
  // 5. MODAL DE RECUPERAÇÃO DE SENHA
  // ==========================================================================
  void _abrirRecuperacaoSenha() {
    final formRecuperacaoKey = GlobalKey<FormState>();
    final emailRecuperacaoController = TextEditingController(
      text: _emailController.text,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 14,
            bottom: MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          child: Form(
            key: formRecuperacaoKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 22),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const Text(
                  'Redefinir senha',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: textoEscuro,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Digite seu e-mail cadastrado e enviaremos um link seguro para você criar uma nova senha.',
                  style: TextStyle(
                    fontSize: 14,
                    color: textoSecundario,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: emailRecuperacaoController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe seu e-mail cadastrado';
                    }
                    final emailRegex = RegExp(
                      r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$',
                    );
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Digite um e-mail válido';
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'seuemail@exemplo.com',
                    filled: true,
                    fillColor: fundoCampo,
                    prefixIcon: const Icon(
                      Icons.mail_outline_rounded,
                      color: roxoPrincipal,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: roxoPrincipal,
                        width: 1.8,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Colors.redAccent,
                        width: 1.2,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Colors.redAccent,
                        width: 1.8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: roxoPrincipal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      if (!formRecuperacaoKey.currentState!.validate()) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Link de recuperação enviado!'),
                          backgroundColor: roxoProfundo,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Enviar link de recuperação',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================================================
  // 6. ESTILO PADRONIZADO DOS CAMPOS DE TEXTO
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

  //==========================================================================
  // 7. CONSTRUÇÃO PRINCIPAL DA INTERFACE (BUILD)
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
                    padding: const EdgeInsets.fromLTRB(20, 34, 20, 34),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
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
                          height: 65,
                          width: 65,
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
                child: TweenAnimationBuilder(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 16 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(26, 30, 26, 24),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.disabled,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // --------------------------------------------------
                          // SUB-BLOCO B1: TÍTULO E BOAS-VINDAS
                          // --------------------------------------------------
                          const Text(
                            "Bem-vinda(o) de volta!",
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              color: textoEscuro,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Entre na sua conta para acessar seus looks e organizar seu guarda-roupa.",
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: textoSecundario,
                            ),
                          ),
                          const SizedBox(height: 26),
                          // --------------------------------------------------
                          // SUB-BLOCO B2: CAMPO DE E-MAIL
                          // --------------------------------------------------
                          const Text(
                            "E-mail",
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: textoEscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Focus(
                            onFocusChange: (focado) {
                              setState(() => _emailEmFoco = focado);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: _emailEmFoco
                                    ? [
                                        BoxShadow(
                                          color: roxoPrincipal.withOpacity(
                                            0.12,
                                          ),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : [],
                              ),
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
                                  hint: "seuemail@exemplo.com",
                                  icone: Icons.mail_outline_rounded,
                                  emFoco: _emailEmFoco,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Informe seu e-mail para continuar';
                                  }
                                  final emailRegex = RegExp(
                                    r'^[\w-.]+@([\w-]+.)+[\w-]{2,4}$',
                                  );
                                  if (!emailRegex.hasMatch(value.trim())) {
                                    return 'Digite um endereço de e-mail válido';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          // --------------------------------------------------
                          // SUB-BLOCO B3: CAMPO DE SENHA E ESQUECI MINHA SENHA
                          // --------------------------------------------------
                          const Text(
                            "Senha",
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: textoEscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Focus(
                            onFocusChange: (focado) {
                              setState(() => _senhaEmFoco = focado);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: _senhaEmFoco
                                    ? [
                                        BoxShadow(
                                          color: roxoPrincipal.withOpacity(
                                            0.12,
                                          ),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: TextFormField(
                                controller: _senhaController,
                                obscureText: _ocultarSenha,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _fazerLogin(),
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: textoEscuro,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: _estiloCampo(
                                  hint: "••••••••",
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
                                    onPressed: () {
                                      setState(
                                        () => _ocultarSenha = !_ocultarSenha,
                                      );
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor, digite sua senha';
                                  }
                                  if (value.length < 6) {
                                    return 'A senha deve ter no mínimo 6 caracteres';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: _abrirRecuperacaoSenha,
                              child: const Text(
                                "Esqueci minha senha",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: roxoPrincipal,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // --------------------------------------------------
                          // SUB-BLOCO B4: BOTÃO PRINCIPAL (CONTINUAR)
                          // --------------------------------------------------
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
                              onPressed: _carregando ? null : _fazerLogin,
                              child: _carregando
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text(
                                      "Continuar",
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // --------------------------------------------------
                          // SUB-BLOCO B5: DIVISOR E BOTÃO GOOGLE
                          // --------------------------------------------------
                          Row(
                            children: [
                              Expanded(
                                child: Divider(color: Colors.grey.shade200),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                child: Text(
                                  "ou continue com",
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(color: Colors.grey.shade200),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: textoEscuro,
                                side: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Conectando com conta Google...',
                                    ),
                                    backgroundColor: textoEscuro,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                "Continuar com o Google",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: textoEscuro,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          // --------------------------------------------------
                          // SUB-BLOCO B6: RODAPÉ DE NAVEGAÇÃO PARA CADASTRO
                          // --------------------------------------------------
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "Ainda não tem uma conta? ",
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
                                      builder: (_) => const Cadastro(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Criar conta grátis",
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
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
