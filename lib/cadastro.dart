import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pocket_closet/dashboard.dart';
import 'package:pocket_closet/login.dart';

class Cadastro extends StatefulWidget {
  const Cadastro({super.key});

  @override
  State<Cadastro> createState() => _CadastroState();
}

class _CadastroState extends State<Cadastro> {
  // ==========================================================================
  // 1. CONTROLADORES E ESTADOS DA TELA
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
  bool _carregando = false;

  // Estados de foco para efeito dinâmico nos campos
  bool _nomeEmFoco = false;
  bool _sobrenomeEmFoco = false;
  bool _emailEmFoco = false;
  bool _idadeEmFoco = false;
  bool _senhaEmFoco = false;
  bool _confirmarSenhaEmFoco = false;

  // Indicador dinâmico de força da senha (0 a 3)
  int _forcaSenha = 0;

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
    _senhaController.addListener(_calcularForcaSenha);
  }

  @override
  void dispose() {
    _senhaController.removeListener(_calcularForcaSenha);
    _nomeController.dispose();
    _sobrenomeController.dispose();
    _emailController.dispose();
    _idadeController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  // ==========================================================================
  // 4. LÓGICA DINÂMICA DE FORÇA DE SENHA, TERMOS E CADASTRO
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
                'Ao utilizar o Pocket Closet, seus dados de cadastro e peças salvas são armazenados com segurança para organizar seu guarda-roupa e sugerir combinações de looks personalizadas. Você pode editar ou excluir sua conta a qualquer momento.',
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

  Future<void> _concluirCadastro() async {
    FocusScope.of(context).unfocus();

    final formularioValido = _formKey.currentState!.validate();
    if (!_aceitouTermos) {
      setState(() => _mostrarErroTermos = true);
    }

    if (!formularioValido || !_aceitouTermos) return;

    setState(() => _carregando = true);

    // Simulação de criação de conta (substituir pela sua API/Firebase)
    await Future.delayed(const Duration(seconds: 2));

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
                'Conta criada com sucesso! Bem-vinda(o).',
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

    // Navega para o Dashboard e limpa o histórico de telas anteriores
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Dashboard()),
      (route) => false,
    );
  }

  // ==========================================================================
  // 5. ESTILO PADRONIZADO DOS CAMPOS DE TEXTO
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
        borderSide: const BorderSide(
          color: douradoSuave,
          width: 2.0, // Borda amarela ao clicar
        ),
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

  // Helper para envolver cada campo com sombra dinâmica ao focar
  Widget _campoComFoco({
    required bool emFoco,
    required ValueChanged<bool> onFocusChange,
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
  // 6. CONSTRUÇÃO PRINCIPAL DA INTERFACE (BUILD)
  // ==========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fundo uniforme contínuo com o cabeçalho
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
                  // Detalhe circular decorativo no canto superior direito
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
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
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
                          height: 60,
                          width: 60,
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
                    top: BorderSide(
                      color: douradoSuave,
                      width: 4.0, // Espessura da borda amarela
                    ),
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
                    padding: const EdgeInsets.fromLTRB(26, 28, 26, 28),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // --------------------------------------------------
                          // SUB-BLOCO B1: TÍTULO E SUBTÍTULO CENTRALIZADOS
                          // --------------------------------------------------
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
                          const SizedBox(height: 24),
                          // --------------------------------------------------
                          // SUB-BLOCO B2: NOME E SOBRENOME (LADO A LADO)
                          // --------------------------------------------------
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Campo Nome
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
                                      onFocusChange: (focado) =>
                                          setState(() => _nomeEmFoco = focado),
                                      child: TextFormField(
                                        controller: _nomeController,
                                        textCapitalization:
                                            TextCapitalization.words,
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
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Obrigatório';
                                          }
                                          if (value.trim().length < 2) {
                                            return 'Muito curto';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Campo Sobrenome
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
                                      onFocusChange: (focado) => setState(
                                        () => _sobrenomeEmFoco = focado,
                                      ),
                                      child: TextFormField(
                                        controller: _sobrenomeController,
                                        textCapitalization:
                                            TextCapitalization.words,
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
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Obrigatório';
                                          }
                                          if (value.trim().length < 2) {
                                            return 'Muito curto';
                                          }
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
                          // --------------------------------------------------
                          // SUB-BLOCO B3: CAMPO DE E-MAIL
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
                          _campoComFoco(
                            emFoco: _emailEmFoco,
                            onFocusChange: (focado) =>
                                setState(() => _emailEmFoco = focado),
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
                          const SizedBox(height: 16),
                          // --------------------------------------------------
                          // SUB-BLOCO B4: CAMPO DE IDADE (LIVRE PARA TODAS AS IDADES)
                          // --------------------------------------------------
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
                            onFocusChange: (focado) =>
                                setState(() => _idadeEmFoco = focado),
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
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Informe sua idade';
                                }
                                final idade = int.tryParse(value.trim());
                                if (idade == null ||
                                    idade <= 0 ||
                                    idade > 130) {
                                  return 'Digite uma idade válida';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          // --------------------------------------------------
                          // SUB-BLOCO B5: CAMPO DE SENHA + MEDIDOR DINÂMICO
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
                          _campoComFoco(
                            emFoco: _senhaEmFoco,
                            onFocusChange: (focado) =>
                                setState(() => _senhaEmFoco = focado),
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
                                  onPressed: () {
                                    setState(
                                      () => _ocultarSenha = !_ocultarSenha,
                                    );
                                  },
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Crie uma senha para proteger sua conta';
                                }
                                if (value.length < 8) {
                                  return 'A senha deve ter no mínimo 8 caracteres';
                                }
                                return null;
                              },
                            ),
                          ),
                          // Barra dinâmica de força da senha (aparece ao digitar)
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
                                          : (_forcaSenha == 2
                                                ? Colors.orange
                                                : Colors.green),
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
                                        : (_forcaSenha == 2
                                              ? Colors.orange
                                              : Colors.green),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                          // --------------------------------------------------
                          // SUB-BLOCO B6: CAMPO DE CONFIRMAR SENHA
                          // --------------------------------------------------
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
                            onFocusChange: (focado) =>
                                setState(() => _confirmarSenhaEmFoco = focado),
                            child: TextFormField(
                              controller: _confirmarSenhaController,
                              obscureText: _ocultarConfirmarSenha,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _concluirCadastro(),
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
                                  onPressed: () {
                                    setState(
                                      () => _ocultarConfirmarSenha =
                                          !_ocultarConfirmarSenha,
                                    );
                                  },
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Confirme sua senha para continuar';
                                }
                                if (value != _senhaController.text) {
                                  return 'As senhas não coincidem';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 18),
                          // --------------------------------------------------
                          // SUB-BLOCO B7: CHECKBOX TERMOS DE USO E PRIVACIDADE
                          // --------------------------------------------------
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
                                      if (_aceitouTermos) {
                                        _mostrarErroTermos = false;
                                      }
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
                                      const TextSpan(
                                        text: "Li e concordo com os ",
                                      ),
                                      TextSpan(
                                        text: "Termos de Uso",
                                        style: const TextStyle(
                                          color: roxoPrincipal,
                                          fontWeight: FontWeight.w700,
                                          decoration: TextDecoration.underline,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () => _abrirModalTermos(
                                            "Termos de Uso",
                                          ),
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
                                          ..onTap = () => _abrirModalTermos(
                                            "Política de Privacidade",
                                          ),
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
                          const SizedBox(height: 24),
                          // --------------------------------------------------
                          // SUB-BLOCO B8: BOTÃO PRINCIPAL (PRÓXIMO)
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
                              onPressed: _carregando ? null : _concluirCadastro,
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
                                      "Próximo",
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // --------------------------------------------------
                          // SUB-BLOCO B9: RODAPÉ DE NAVEGAÇÃO PARA LOGIN
                          // --------------------------------------------------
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
