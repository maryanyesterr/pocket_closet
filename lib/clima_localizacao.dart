import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// 1. SERVIÇO DE LOCALIZAÇÃO E PREFERÊNCIAS
// ============================================================================
class ClimaLocalizacaoService {
  static const String _chaveLocalizacao = 'pocket_closet_usar_localizacao';

  static final SharedPreferencesAsync _preferencias = SharedPreferencesAsync();

  static Future<bool> localizacaoAtivada() async {
    return await _preferencias.getBool(_chaveLocalizacao) ?? false;
  }

  static Future<void> salvarLocalizacao(bool ativada) async {
    await _preferencias.setBool(_chaveLocalizacao, ativada);
  }

  static Future<LocationPermission> verificarPermissao() async {
    return Geolocator.checkPermission();
  }

  static Future<Position> obterLocalizacao({
    bool solicitarPermissao = false,
  }) async {
    final bool servicoAtivo = await Geolocator.isLocationServiceEnabled();

    if (!servicoAtivo) {
      throw Exception('Ative o serviço de localização do dispositivo.');
    }

    LocationPermission permissao = await Geolocator.checkPermission();

    if (permissao == LocationPermission.denied && solicitarPermissao) {
      permissao = await Geolocator.requestPermission();
    }

    if (permissao == LocationPermission.denied) {
      throw Exception('Permissão de localização não concedida.');
    }

    if (permissao == LocationPermission.deniedForever) {
      throw Exception(
        'Permissão bloqueada. Altere nas configurações do dispositivo.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }
}

// ============================================================================
// 2. TELA DE CLIMA E LOCALIZAÇÃO
// ============================================================================
class ClimaLocalizacao extends StatefulWidget {
  const ClimaLocalizacao({super.key});

  @override
  State<ClimaLocalizacao> createState() => _ClimaLocalizacaoState();
}

class _ClimaLocalizacaoState extends State<ClimaLocalizacao> {
  bool usarLocalizacao = false;
  bool carregando = true;
  String statusPermissao = 'Verificando...';
  String statusLocalizacao = 'Localização desativada';

  @override
  void initState() {
    super.initState();
    carregarConfiguracoes();
  }

  Future<void> carregarConfiguracoes() async {
    try {
      final bool ativada = await ClimaLocalizacaoService.localizacaoAtivada();

      final permissao = await ClimaLocalizacaoService.verificarPermissao();

      if (!mounted) return;

      setState(() {
        usarLocalizacao = ativada;
        statusPermissao = descricaoPermissao(permissao);
        statusLocalizacao = ativada
            ? 'Localização automática ativada'
            : 'Usando cidade padrão';
      });
    } catch (e) {
      debugPrint('Erro ao carregar localização: $e');

      if (!mounted) return;

      setState(() {
        statusPermissao = 'Não foi possível verificar a permissão';
        statusLocalizacao = 'Verifique as configurações';
      });
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });
      }
    }
  }

  String descricaoPermissao(LocationPermission permissao) {
    switch (permissao) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return 'Permissão concedida';

      case LocationPermission.denied:
        return 'Permissão não concedida';

      case LocationPermission.deniedForever:
        return 'Permissão bloqueada';

      default:
        return 'Permissão indisponível';
    }
  }

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> alterarLocalizacao(bool ativar) async {
    if (carregando) return;

    setState(() {
      carregando = true;
    });

    try {
      if (ativar) {
        await ClimaLocalizacaoService.obterLocalizacao(
          solicitarPermissao: true,
        );
      }

      await ClimaLocalizacaoService.salvarLocalizacao(ativar);

      if (!mounted) return;

      setState(() {
        usarLocalizacao = ativar;
        statusLocalizacao = ativar
            ? 'Localização automática ativada'
            : 'Usando cidade padrão';
      });

      mostrarMensagem(
        ativar ? 'Localização ativada com sucesso!' : 'Localização desativada.',
      );
    } catch (e) {
      if (!mounted) return;

      mostrarMensagem(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });
        await carregarConfiguracoes();
      }
    }
  }

  Future<void> atualizarLocalizacao() async {
    if (!usarLocalizacao || carregando) {
      mostrarMensagem('Ative a localização primeiro.');
      return;
    }

    setState(() {
      carregando = true;
    });

    try {
      await ClimaLocalizacaoService.obterLocalizacao(solicitarPermissao: true);

      if (!mounted) return;

      mostrarMensagem('Localização atualizada!');
    } catch (e) {
      if (!mounted) return;

      mostrarMensagem(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });

        await carregarConfiguracoes();
      }
    }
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

    final Color corDivisor = temaEscuro ? Colors.white24 : Colors.black12;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Image.asset(
                    "Assets/logo/logo.png",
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
                      'Clima e Localização',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: corTexto,
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Icon(Icons.more_horiz, size: 24, color: corTexto),
                    ),
                  ],
                ),

                const SizedBox(height: 48),

                Text(
                  'Localização',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: corTexto,
                  ),
                ),

                const SizedBox(height: 16),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    Icons.location_on_outlined,
                    color: corRoxo,
                    size: 24,
                  ),
                  title: Text(
                    'Usar minha localização',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: corRoxo,
                    ),
                  ),
                  subtitle: Text(
                    'Mostrar o clima da minha região',
                    style: TextStyle(
                      fontSize: 12,
                      color: corRoxo.withValues(alpha: 0.75),
                    ),
                  ),
                  value: usarLocalizacao,
                  activeTrackColor: corRoxo,
                  activeThumbColor: Colors.white,
                  onChanged: carregando ? null : alterarLocalizacao,
                ),

                Divider(color: corDivisor, height: 1, thickness: 1),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.shield_outlined,
                    color: corRoxo,
                    size: 24,
                  ),
                  title: Text(
                    'Permissão de localização',
                    style: TextStyle(fontSize: 16, color: corRoxo),
                  ),
                  subtitle: Text(
                    statusPermissao,
                    style: TextStyle(
                      fontSize: 12,
                      color: corRoxo.withValues(alpha: 0.75),
                    ),
                  ),
                  trailing: Icon(Icons.info_outline, color: corAmarelo),
                ),
                Divider(color: corDivisor, height: 1, thickness: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.refresh, color: corRoxo, size: 24),
                  title: Text(
                    'Atualizar localização',
                    style: TextStyle(fontSize: 16, color: corRoxo),
                  ),
                  trailing: Icon(Icons.chevron_right, color: corAmarelo),
                  onTap: carregando ? null : atualizarLocalizacao,
                ),
                Divider(color: corDivisor, height: 1, thickness: 1),
                const SizedBox(height: 48),
                Text(
                  'Informações do clima',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: corTexto,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.cloud_outlined, color: corRoxo, size: 24),
                  title: Text(
                    'Clima na tela inicial',
                    style: TextStyle(fontSize: 16, color: corRoxo),
                  ),
                  subtitle: Text(
                    statusLocalizacao,
                    style: TextStyle(
                      fontSize: 12,
                      color: corRoxo.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                Divider(color: corDivisor, height: 1, thickness: 1),
                const SizedBox(height: 48),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: corRoxo.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Sua localização será utilizada apenas para '
                    'consultar o clima da sua região. '
                    'Você pode desativar essa opção quando quiser.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: corTexto),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
