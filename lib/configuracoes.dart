import 'package:flutter/material.dart';
import 'package:pocket_closet/clima_localizacao.dart';
import 'package:pocket_closet/home.dart';
import 'package:pocket_closet/inicio.dart';

// ==================================================
// CONTROLE DE TEMA E CONFIGURAÇÕES GLOBAIS
// ==================================================
class ConfiguracoesController extends ChangeNotifier {
  ThemeMode _temaAtual = ThemeMode.light;
  String _visualizacao = 'Grade';
  String _ordenacao = 'Mais recentes';
  String _temperatura = 'Celsius';
  String _visibilidadePerfil = 'Privado';

  bool _sugestoesLooks = true;
  bool _dicasEstilo = true;
  bool _animacoes = true;
  bool _autenticacaoDuasEtapas = false;
  bool _notificacoesAtivas = true;

  ThemeMode get temaAtual => _temaAtual;
  String get visualizacao => _visualizacao;
  String get ordenacao => _ordenacao;
  String get temperatura => _temperatura;
  String get visibilidadePerfil => _visibilidadePerfil;

  bool get sugestoesLooks => _sugestoesLooks;
  bool get dicasEstilo => _dicasEstilo;
  bool get animacoes => _animacoes;
  bool get autenticacaoDuasEtapas => _autenticacaoDuasEtapas;
  bool get notificacoesAtivas => _notificacoesAtivas;

  void alterarTema(String tema) {
    switch (tema) {
      case 'claro':
        _temaAtual = ThemeMode.light;
        break;
      case 'escuro':
        _temaAtual = ThemeMode.dark;
        break;
      case 'sistema':
        _temaAtual = ThemeMode.system;
        break;
      default:
        return;
    }
    notifyListeners();
  }

  void alterarVisualizacao(String valor) {
    _visualizacao = valor;
    notifyListeners();
  }

  void alterarOrdenacao(String valor) {
    _ordenacao = valor;
    notifyListeners();
  }

  void alterarTemperatura(String valor) {
    _temperatura = valor;
    notifyListeners();
  }

  void alterarVisibilidade(String valor) {
    _visibilidadePerfil = valor;
    notifyListeners();
  }

  void alternarSugestoesLooks(bool valor) {
    _sugestoesLooks = valor;
    notifyListeners();
  }

  void alternarDicasEstilo(bool valor) {
    _dicasEstilo = valor;
    notifyListeners();
  }

  void alternarAnimacoes(bool valor) {
    _animacoes = valor;
    notifyListeners();
  }

  void alternarAutenticacao(bool valor) {
    _autenticacaoDuasEtapas = valor;
    notifyListeners();
  }

  void alternarNotificacoes(bool valor) {
    _notificacoesAtivas = valor;
    notifyListeners();
  }
}

final ConfiguracoesController temaController = ConfiguracoesController();

// ==================================================
// TELA DE CONFIGURAÇÕES COMPLETA E DINÂMICA
// ==================================================
class Configuracoes extends StatefulWidget {
  const Configuracoes({super.key});

  @override
  State<Configuracoes> createState() => _ConfiguracoesState();
}

class _ConfiguracoesState extends State<Configuracoes> {
  String _temaSelecionado = 'claro';

  @override
  void initState() {
    super.initState();
    _sincronizarTema();
    temaController.addListener(_atualizarTela);
  }

  @override
  void dispose() {
    temaController.removeListener(_atualizarTela);
    super.dispose();
  }

  void _atualizarTela() {
    if (mounted) {
      _sincronizarTema();
      setState(() {});
    }
  }

  void _sincronizarTema() {
    _temaSelecionado = switch (temaController.temaAtual) {
      ThemeMode.light => 'claro',
      ThemeMode.dark => 'escuro',
      ThemeMode.system => 'sistema',
    };
  }

  void mostrarFeedback(String mensagem, {bool erro = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro
            ? Colors.redAccent
            : const Color.fromRGBO(45, 0, 92, 1),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ==================================================
  // MODAIS E DIÁLOGOS INTERATIVOS
  // ==================================================

  void mostrarSeletorOpcoes({
    required String titulo,
    required List<String> opcoes,
    required String selecionada,
    required ValueChanged<String> aoSelecionar,
  }) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    final Color corRoxo = temaEscuro
        ? const Color.fromRGBO(153, 90, 217, 1)
        : const Color.fromRGBO(45, 0, 92, 1);

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 16),
                ...opcoes.map(
                  (opcao) => RadioListTile<String>(
                    title: Text(opcao, style: TextStyle(color: corRoxo)),
                    value: opcao,
                    groupValue: selecionada,
                    activeColor: corRoxo,
                    onChanged: (valor) {
                      if (valor != null) {
                        aoSelecionar(valor);
                        Navigator.pop(context);
                        mostrarFeedback('$titulo alterado para $valor');
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void abrirModalAlterarSenha(Color corRoxo) {
    final senhaAtualCtrl = TextEditingController();
    final novaSenhaCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alterar Senha',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: corRoxo,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: senhaAtualCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Senha atual',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: novaSenhaCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Nova senha',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (senhaAtualCtrl.text.isEmpty ||
                        novaSenhaCtrl.text.length < 6) {
                      Navigator.pop(context);
                      mostrarFeedback(
                        'Preencha a senha atual e use ao menos 6 caracteres.',
                        erro: true,
                      );
                      return;
                    }
                    Navigator.pop(context);
                    mostrarFeedback('Senha atualizada com sucesso!');
                  },
                  child: const Text('Salvar nova senha'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void abrirDialogoConfirmacao({
    required String titulo,
    required String descricao,
    required String textoConfirmar,
    required VoidCallback aoConfirmar,
    Color corBotao = Colors.redAccent,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(descricao),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: corBotao,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              aoConfirmar();
            },
            child: Text(textoConfirmar),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // COMPONENTES VISUAIS REUTILIZÁVEIS
  // ==================================================

  Widget construirItemMenu({
    required String titulo,
    String? subtitulo,
    required IconData icone,
    required Color corRoxo,
    required Color corAmarelo,
    required Color corDivisor,
    Color? corEspecial,
    required VoidCallback aoClicar,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icone, color: corEspecial ?? corRoxo, size: 24),
          title: Text(
            titulo,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: corEspecial ?? corRoxo,
            ),
          ),
          subtitle: subtitulo != null
              ? Text(
                  subtitulo,
                  style: TextStyle(
                    fontSize: 12,
                    color: (corEspecial ?? corRoxo).withValues(alpha: 0.75),
                  ),
                )
              : null,
          trailing: Icon(Icons.chevron_right, color: corEspecial ?? corAmarelo),
          onTap: aoClicar,
        ),
        Divider(color: corDivisor, height: 1, thickness: 1),
      ],
    );
  }

  Widget construirInterruptor({
    required String titulo,
    String? subtitulo,
    required IconData icone,
    required bool valor,
    required ValueChanged aoAlterar,
    required Color corRoxo,
    required Color corDivisor,
  }) {
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(icone, color: corRoxo, size: 24),
          title: Text(
            titulo,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: corRoxo,
            ),
          ),
          subtitle: subtitulo != null
              ? Text(
                  subtitulo,
                  style: TextStyle(
                    fontSize: 12,
                    color: corRoxo.withValues(alpha: 0.75),
                  ),
                )
              : null,
          value: valor,
          activeTrackColor: corRoxo,
          activeThumbColor: Colors.white,
          onChanged: aoAlterar,
        ),
        Divider(color: corDivisor, height: 1, thickness: 1),
      ],
    );
  }

  Widget construirBotaoTema({
    required String label,
    required String valorTema,
    required Color corAmarelo,
    required Color corSelecao,
    required Color corTexto,
  }) {
    final bool selecionado = _temaSelecionado == valorTema;
    return GestureDetector(
      onTap: () {
        temaController.alterarTema(valorTema);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 104,
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selecionado
              ? corAmarelo.withValues(alpha: 0.18)
              : Colors.transparent,
          border: Border.all(color: corAmarelo, width: selecionado ? 2.0 : 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: corSelecao, width: 2),
                color: selecionado ? corSelecao : Colors.transparent,
              ),
              child: selecionado
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selecionado ? FontWeight.bold : FontWeight.normal,
                color: corTexto,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget construirSecaoExpansivel({
    required String titulo,
    required IconData iconeSecao,
    required Color corTexto,
    required Color corRoxo,
    required Color corAmarelo,
    required List<Widget> filhos,
    bool inicialmenteAberta = false,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: inicialmenteAberta,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 12),
        iconColor: corAmarelo,
        collapsedIconColor: corRoxo,
        leading: Icon(iconeSecao, color: corTexto, size: 22),
        title: Text(
          titulo,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: corTexto,
          ),
        ),
        children: filhos,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    final Color corRoxo = temaEscuro
        ? const Color.fromRGBO(153, 90, 217, 1)
        : const Color.fromRGBO(45, 0, 92, 1);
    final Color corTexto = temaEscuro
        ? Colors.white
        : const Color.fromRGBO(45, 0, 92, 1);
    const Color corAmarelo = Color.fromRGBO(247, 207, 67, 1);
    const Color corAmareloNeon = Color.fromRGBO(234, 255, 0, 1);
    const Color corSair = Color.fromRGBO(219, 176, 0, 1);
    final Color corSelecao = temaEscuro ? corAmareloNeon : corRoxo;
    final Color corDivisor = temaEscuro ? Colors.white24 : Colors.black12;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 20.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOPO
                Align(
                  alignment: Alignment.centerLeft,
                  child: Image.asset(
                    "assets/imgs/logo.png",
                    width: 56,
                    height: 56,
                  ),
                ),
                const SizedBox(height: 8),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: corTexto,
                        ),
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Home(),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    Text(
                      'Configurações',
                      style: TextStyle(
                        fontFamily: 'AbrilFatface',
                        fontSize: 22,
                        color: corTexto,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: Icon(Icons.refresh, size: 22, color: corTexto),
                        tooltip: 'Restaurar padrões',
                        onPressed: () {
                          abrirDialogoConfirmacao(
                            titulo: 'Restaurar padrões',
                            descricao: 'Deseja redefinir todas as preferências para o padrão inicial?',
                            textoConfirmar: 'Restaurar',
                            corBotao: corRoxo,
                            aoConfirmar: () {
                              temaController.alterarTema('claro');
                              temaController.alterarVisualizacao('Grade');
                              temaController.alterarOrdenacao('Mais recentes');
                              temaController.alterarTemperatura('Celsius');
                              temaController.alternarSugestoesLooks(true);
                              temaController.alternarDicasEstilo(true);
                              temaController.alternarAnimacoes(true);
                              mostrarFeedback('Configurações restauradas!');
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // 1. TEMA
                Text(
                  'Tema',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: corTexto,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      construirBotaoTema(
                        label: "Claro",
                        valorTema: 'claro',
                        corAmarelo: corAmarelo,
                        corSelecao: corSelecao,
                        corTexto: corTexto,
                      ),
                      construirBotaoTema(
                        label: "Escuro",
                        valorTema: 'escuro',
                        corAmarelo: corAmarelo,
                        corSelecao: corSelecao,
                        corTexto: corTexto,
                      ),
                      construirBotaoTema(
                        label: "Sistema",
                        valorTema: 'sistema',
                        corAmarelo: corAmarelo,
                        corSelecao: corSelecao,
                        corTexto: corTexto,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Divider(color: corDivisor, thickness: 1),
                // 2. CONTA E GERAL
                construirSecaoExpansivel(
                  titulo: 'Conta e Geral',
                  iconeSecao: Icons.account_circle_outlined,
                  corTexto: corTexto,
                  corRoxo: corRoxo,
                  corAmarelo: corAmarelo,
                  inicialmenteAberta: true,
                  filhos: [
                    construirItemMenu(
                      titulo: 'Perfil e Dados Pessoais',
                      subtitulo: 'Editar nome, foto e informações básicas',
                      icone: Icons.person_outline,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () =>
                          mostrarFeedback('Abrindo editor de perfil...'),
                    ),
                    construirItemMenu(
                      titulo: 'Clima e Localização',
                      subtitulo: 'Gerenciar cidade e previsão para looks',
                      icone: Icons.map_outlined,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ClimaLocalizacao(),
                          ),
                        );
                      },
                    ),
                    construirItemMenu(
                      titulo: 'Backup e Sincronização',
                      subtitulo: 'Último backup: Hoje',
                      icone: Icons.cloud_upload_outlined,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () => mostrarFeedback(
                        'Sincronizando guarda-roupa na nuvem...',
                      ),
                    ),
                    construirInterruptor(
                      titulo: 'Notificações',
                      subtitulo: 'Lembretes diários de looks e clima',
                      icone: Icons.notifications_outlined,
                      valor: temaController.notificacoesAtivas,
                      corRoxo: corRoxo,
                      corDivisor: corDivisor,
                      aoAlterar: (valor) {
                        temaController.alternarNotificacoes(valor);
                        mostrarFeedback(
                          valor
                              ? 'Notificações ativadas'
                              : 'Notificações silenciadas',
                        );
                      },
                    ),
                  ],
                ),
                Divider(color: corDivisor, thickness: 1),
                // 3. PREFERÊNCIAS
                construirSecaoExpansivel(
                  titulo: 'Preferências',
                  iconeSecao: Icons.tune_outlined,
                  corTexto: corTexto,
                  corRoxo: corRoxo,
                  corAmarelo: corAmarelo,
                  inicialmenteAberta: true,
                  filhos: [
                    construirItemMenu(
                      titulo: 'Estilo de visualização',
                      subtitulo: temaController.visualizacao,
                      icone: Icons.grid_view_outlined,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () {
                        mostrarSeletorOpcoes(
                          titulo: 'Estilo de visualização',
                          opcoes: ['Grade', 'Lista'],
                          selecionada: temaController.visualizacao,
                          aoSelecionar: temaController.alterarVisualizacao,
                        );
                      },
                    ),
                    construirItemMenu(
                      titulo: 'Ordenação das roupas',
                      subtitulo: temaController.ordenacao,
                      icone: Icons.sort,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () {
                        mostrarSeletorOpcoes(
                          titulo: 'Ordenação das roupas',
                          opcoes: [
                            'Mais recentes',
                            'Mais antigas',
                            'Nome (A-Z)',
                            'Nome (Z-A)',
                          ],
                          selecionada: temaController.ordenacao,
                          aoSelecionar: temaController.alterarOrdenacao,
                        );
                      },
                    ),
                    construirItemMenu(
                      titulo: 'Unidade de temperatura',
                      subtitulo: temaController.temperatura,
                      icone: Icons.thermostat_outlined,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () {
                        mostrarSeletorOpcoes(
                          titulo: 'Unidade de temperatura',
                          opcoes: ['Celsius', 'Fahrenheit'],
                          selecionada: temaController.temperatura,
                          aoSelecionar: temaController.alterarTemperatura,
                        );
                      },
                    ),
                    construirInterruptor(
                      titulo: 'Sugestões de looks',
                      icone: Icons.checkroom_outlined,
                      valor: temaController.sugestoesLooks,
                      corRoxo: corRoxo,
                      corDivisor: corDivisor,
                      aoAlterar: (valor) =>
                          temaController.alternarSugestoesLooks(valor),
                    ),
                    construirInterruptor(
                      titulo: 'Dicas de estilo',
                      icone: Icons.lightbulb_outline,
                      valor: temaController.dicasEstilo,
                      corRoxo: corRoxo,
                      corDivisor: corDivisor,
                      aoAlterar: (valor) =>
                          temaController.alternarDicasEstilo(valor),
                    ),
                    construirInterruptor(
                      titulo: 'Animações',
                      icone: Icons.animation_outlined,
                      valor: temaController.animacoes,
                      corRoxo: corRoxo,
                      corDivisor: corDivisor,
                      aoAlterar: (valor) =>
                          temaController.alternarAnimacoes(valor),
                    ),
                  ],
                ),
                Divider(color: corDivisor, thickness: 1),
                // 4. PRIVACIDADE E SEGURANÇA
                construirSecaoExpansivel(
                  titulo: 'Privacidade e Segurança',
                  iconeSecao: Icons.shield_outlined,
                  corTexto: corTexto,
                  corRoxo: corRoxo,
                  corAmarelo: corAmarelo,
                  filhos: [
                    construirItemMenu(
                      titulo: 'Visibilidade do perfil',
                      subtitulo: temaController.visibilidadePerfil,
                      icone: Icons.visibility_outlined,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () {
                        mostrarSeletorOpcoes(
                          titulo: 'Visibilidade do perfil',
                          opcoes: ['Público', 'Apenas amigos', 'Privado'],
                          selecionada: temaController.visibilidadePerfil,
                          aoSelecionar: temaController.alterarVisibilidade,
                        );
                      },
                    ),
                    construirItemMenu(
                      titulo: 'Permissões do aplicativo',
                      subtitulo: 'Câmera, galeria e localização',
                      icone: Icons.layers_outlined,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () => mostrarFeedback(
                        'Todas as permissões essenciais estão ativas.',
                      ),
                    ),
                    construirItemMenu(
                      titulo: 'Alterar senha',
                      icone: Icons.lock_outline,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () => abrirModalAlterarSenha(corRoxo),
                    ),
                    construirInterruptor(
                      titulo: 'Autenticação em duas etapas',
                      subtitulo: 'Camada extra de proteção no login',
                      icone: Icons.verified_user_outlined,
                      valor: temaController.autenticacaoDuasEtapas,
                      corRoxo: corRoxo,
                      corDivisor: corDivisor,
                      aoAlterar: (valor) {
                        temaController.alternarAutenticacao(valor);
                        mostrarFeedback(
                          valor
                              ? 'Autenticação em 2 etapas ativada!'
                              : 'Autenticação em 2 etapas desativada.',
                        );
                      },
                    ),
                    construirItemMenu(
                      titulo: 'Gerenciar dados e cache',
                      subtitulo: 'Limpar imagens temporárias',
                      icone: Icons.storage_outlined,
                      corRoxo: corRoxo,
                      corAmarelo: corAmarelo,
                      corDivisor: corDivisor,
                      aoClicar: () {
                        abrirDialogoConfirmacao(
                          titulo: 'Limpar cache',
                          descricao: 'Isso removerá apenas arquivos temporários sem apagar suas roupas salvas.',
                          textoConfirmar: 'Limpar',
                          corBotao: corRoxo,
                          aoConfirmar: () =>
                              mostrarFeedback('Cache limpo com sucesso!'),
                        );
                      },
                    ),
                  ],
                ),
                Divider(color: corDivisor, thickness: 1),
                // 5. SOBRE E AÇÕES DA CONTA
                const SizedBox(height: 16),
                construirItemMenu(
                  titulo: 'Sobre o App',
                  subtitulo: 'Pocket Closet • Versão 1.0.0',
                  icone: Icons.info_outline,
                  corRoxo: corRoxo,
                  corAmarelo: corAmarelo,
                  corDivisor: corDivisor,
                  aoClicar: () => mostrarFeedback(
                    'Pocket Closet v1.0.0 - Todos os direitos reservados.',
                  ),
                ),
                construirItemMenu(
                  titulo: 'Excluir minha conta',
                  icone: Icons.delete_outline,
                  corRoxo: corRoxo,
                  corAmarelo: corAmarelo,
                  corDivisor: corDivisor,
                  corEspecial: Colors.redAccent,
                  aoClicar: () {
                    abrirDialogoConfirmacao(
                      titulo: 'Excluir conta permanentemente',
                      descricao: 'Tem certeza? Todos os seus looks e peças cadastradas serão apagados sem possibilidade de recuperação.',
                      textoConfirmar: 'Excluir',
                      aoConfirmar: () => mostrarFeedback(
                        'Solicitação de exclusão enviada.',
                        erro: true,
                      ),
                    );
                  },
                ),
                construirItemMenu(
                  titulo: 'Sair do App',
                  icone: Icons.logout,
                  corRoxo: corRoxo,
                  corAmarelo: corAmarelo,
                  corDivisor: corDivisor,
                  corEspecial: corSair,
                  aoClicar: () {
                    abrirDialogoConfirmacao(
                      titulo: 'Sair da conta',
                      descricao: 'Deseja realmente encerrar sua sessão no Pocket Closet?',
                      textoConfirmar: 'Sair',
                      corBotao: corSair,
                      aoConfirmar: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TelaBoasVindas(),
                          ),
                          (route) => false,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 32),
                // RODAPÉ
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    'Personalize sua experiência. Seus dados, suas escolhas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: corTexto),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => mostrarFeedback(
                          'Abrindo Política de Privacidade...',
                        ),
                        child: Text(
                          'Política de Privacidade',
                          style: TextStyle(fontSize: 12, color: corRoxo),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            mostrarFeedback('Abrindo Termos de Uso...'),
                        child: Text(
                          'Termos de Uso',
                          style: TextStyle(fontSize: 12, color: corRoxo),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
