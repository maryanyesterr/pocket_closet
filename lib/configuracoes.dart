import 'package:flutter/material.dart';
import 'package:pocket_closet/clima_localizacao.dart';

// ============================================================================
// 1. CONTROLADOR DE TEMA (INTEGRADO)
// ============================================================================
class TemaController extends ChangeNotifier {
  ThemeMode temaAtual = ThemeMode.light;

  void alterarTema(String modo) {
    switch (modo) {
      case 'escuro':
        temaAtual = ThemeMode.dark;
        break;
      case 'sistema':
        temaAtual = ThemeMode.system;
        break;
      default:
        temaAtual = ThemeMode.light;
    }
    notifyListeners();
  }
}

final temaController = TemaController();

// ============================================================================
// 2. TELA PRINCIPAL DE CONFIGURAÇÕES
// ============================================================================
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

    _temaSelecionado = switch (temaController.temaAtual) {
      ThemeMode.light => 'claro',
      ThemeMode.dark => 'escuro',
      ThemeMode.system => 'sistema',
    };
  }

  @override
  Widget build(BuildContext context) {
    // ==================================================
    // CORES DOS TEMAS
    // ==================================================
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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================================
              // TOPO
              // ==================================================
              Align(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  "assets/logo/logo.png",
                  width: 60,
                  height: 60,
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
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  Text(
                    'Configurações',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: corTexto,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: Icon(Icons.tune, size: 22, color: corTexto),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 48),

              // ==================================================
              // SEÇÃO DE TEMA
              // ==================================================
              Text(
                'Tema',
                style: TextStyle(
                  fontSize: 20,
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
                    _opcaoTema(
                      label: "Claro",
                      valor: 'claro',
                      corAmarelo: corAmarelo,
                      corSelecao: corSelecao,
                      corTexto: corTexto,
                    ),
                    _opcaoTema(
                      label: "Escuro",
                      valor: 'escuro',
                      corAmarelo: corAmarelo,
                      corSelecao: corSelecao,
                      corTexto: corTexto,
                    ),
                    _opcaoTema(
                      label: "Sistema",
                      valor: 'sistema',
                      corAmarelo: corAmarelo,
                      corSelecao: corSelecao,
                      corTexto: corTexto,
                    ),
                  ],
                ),
              ),

              // ==================================================
              // SEÇÃO DE OPÇÕES (MENU)
              // ==================================================
              const SizedBox(height: 32),

              // 1. ITEM: PERFIL
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.person_outline, color: corRoxo, size: 24),
                title: Text(
                  'Perfil',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: corRoxo,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: corAmarelo),
                onTap: () {},
              ),
              Divider(color: corDivisor, height: 1, thickness: 1),

              // 2. ITEM: PREFERÊNCIAS
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.settings_outlined,
                  color: corRoxo,
                  size: 24,
                ),
                title: Text(
                  'Preferências',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: corRoxo,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: corAmarelo),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Preferencias(),
                    ),
                  );
                },
              ),
              Divider(color: corDivisor, height: 1, thickness: 1),

              // 3. ITEM: CLIMA E LOCALIZAÇÃO
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.map_outlined, color: corRoxo, size: 24),
                title: Text(
                  'Clima e Localização',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: corRoxo,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: corAmarelo),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ClimaLocalizacao(),
                    ),
                  );
                },
              ),
              Divider(color: corDivisor, height: 1, thickness: 1),

              // 4. ITEM: BACKUP E SINCRONIZAÇÃO
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.cloud_upload_outlined,
                  color: corRoxo,
                  size: 24,
                ),
                title: Text(
                  'Backup e Sincronização',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: corRoxo,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: corAmarelo),
                onTap: () {},
              ),
              Divider(color: corDivisor, height: 1, thickness: 1),

              // 5. ITEM: NOTIFICAÇÕES
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.notifications_outlined,
                  color: corRoxo,
                  size: 24,
                ),
                title: Text(
                  'Notificações',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: corRoxo,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: corAmarelo),
                onTap: () {},
              ),
              Divider(color: corDivisor, height: 1, thickness: 1),

              // 6. ITEM: PRIVACIDADE
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.privacy_tip_outlined,
                  color: corRoxo,
                  size: 24,
                ),
                title: Text(
                  'Privacidade',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: corRoxo,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: corAmarelo),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Privacidade(),
                    ),
                  );
                },
              ),
              Divider(color: corDivisor, height: 1, thickness: 1),
              // 7. ITEM: SOBRE O APP
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.info_outline, color: corRoxo, size: 24),
                title: Text(
                  'Sobre o App',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: corRoxo,
                  ),
                ),
                subtitle: Text(
                  'Versão 1.0.0',
                  style: TextStyle(fontSize: 13, color: corRoxo),
                ),
                trailing: const Icon(Icons.chevron_right, color: corAmarelo),
                onTap: () {},
              ),
              Divider(color: corDivisor, height: 1, thickness: 1),
              // 8. ITEM: SAIR DO APP
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout, color: corSair, size: 24),
                title: const Text(
                  'Sair do App',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: corSair,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: corSair),
                onTap: () {},
              ),
              Divider(color: corDivisor, height: 1, thickness: 1),
              const SizedBox(height: 16),
              // ==================================================
              // TERMOS DE USO
              // ==================================================
              SizedBox(
                width: double.infinity,
                child: Text(
                  "Consulte nossos termos de uso",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: corTexto),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _opcaoTema({
    required String label,
    required String valor,
    required Color corAmarelo,
    required Color corSelecao,
    required Color corTexto,
  }) {
    final bool selecionado = _temaSelecionado == valor;
    return GestureDetector(
      onTap: () {
        setState(() {
          _temaSelecionado = valor;
        });
        temaController.alterarTema(valor);
      },
      child: Container(
        width: 104,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: Border.all(color: corAmarelo, width: 1.5),
          borderRadius: BorderRadius.circular(8),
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
            Text(label, style: TextStyle(fontSize: 14, color: corTexto)),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 3. TELA DE PREFERÊNCIAS (INTEGRADA)
// ============================================================================
class Preferencias extends StatefulWidget {
  const Preferencias({super.key});
  @override
  State createState() => _PreferenciasState();
}

class _PreferenciasState extends State {
  bool _sugestoesClima = true;
  bool _lembreteLookDiario = false;
  @override
  Widget build(BuildContext context) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    final Color corRoxo = temaEscuro
        ? const Color.fromRGBO(153, 90, 217, 1)
        : const Color.fromRGBO(45, 0, 92, 1);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Preferências',
          style: TextStyle(color: corRoxo, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: corRoxo),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Sugestões baseadas no clima',
              style: TextStyle(color: corRoxo, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Adaptar looks automaticamente à temperatura do dia',
            ),
            value: _sugestoesClima,
            activeTrackColor: corRoxo,
            onChanged: (v) => setState(() => _sugestoesClima = v),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Lembrete de look diário',
              style: TextStyle(color: corRoxo, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Receber aviso matinal para planejar sua roupa',
            ),
            value: _lembreteLookDiario,
            activeTrackColor: corRoxo,
            onChanged: (v) => setState(() => _lembreteLookDiario = v),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 4. TELA DE PRIVACIDADE (INTEGRADA)
// ============================================================================
class Privacidade extends StatefulWidget {
  const Privacidade({super.key});
  @override
  State createState() => _PrivacidadeState();
}

class _PrivacidadeState extends State {
  bool _perfilPrivado = true;
  @override
  Widget build(BuildContext context) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    final Color corRoxo = temaEscuro
        ? const Color.fromRGBO(153, 90, 217, 1)
        : const Color.fromRGBO(45, 0, 92, 1);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Privacidade',
          style: TextStyle(color: corRoxo, fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: corRoxo),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Guarda-roupa privado',
              style: TextStyle(color: corRoxo, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Apenas você pode visualizar suas peças e combinações',
            ),
            value: _perfilPrivado,
            activeTrackColor: corRoxo,
            onChanged: (v) => setState(() => _perfilPrivado = v),
          ),
        ],
      ),
    );
  }
}
