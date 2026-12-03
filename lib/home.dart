import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pocket_closet/cadastro.dart';
import 'package:pocket_closet/clima_localizacao.dart';
import 'package:pocket_closet/configuracoes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String nomeUsuario = "Visitante";
  String cidade = "Carregando...";
  int? tempCelsiusAtual;
  String condicao = "Buscando clima...";
  String condicaoSlug = "cloud";

  bool carregando = true;
  bool favorito = false;

  final String apiKey = "d10fa021";
  Timer? timerClima;

  @override
  void initState() {
    super.initState();
    if (Cadastro.nomeCadastrado.isNotEmpty) {
      nomeUsuario = Cadastro.nomeCadastrado;
    }
    _carregarNomeUsuario();
    buscarClimaAoVivo();

    temaController.addListener(_atualizarConfiguracoes);

    timerClima = Timer.periodic(const Duration(minutes: 30), (timer) {
      buscarClimaAoVivo();
    });
  }

  @override
  void dispose() {
    temaController.removeListener(_atualizarConfiguracoes);
    timerClima?.cancel();
    super.dispose();
  }

  void _atualizarConfiguracoes() {
    if (mounted) setState(() {});
  }

  String get temperaturaFormatada {
    if (tempCelsiusAtual == null) return "--°C";
    if (temaController.temperatura == 'Fahrenheit') {
      final f = ((tempCelsiusAtual! * 9 / 5) + 32).round();
      return "$f°F";
    }
    return "$tempCelsiusAtual°C";
  }

  Future<void> _carregarNomeUsuario() async {
    if (Cadastro.nomeCadastrado.isNotEmpty && mounted) {
      setState(() => nomeUsuario = Cadastro.nomeCadastrado);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final nomeSalvo = prefs.getString('usuario_nome');
      if (nomeSalvo != null && nomeSalvo.trim().isNotEmpty && mounted) {
        setState(() => nomeUsuario = nomeSalvo.trim());
      }
    } catch (_) {}
  }

  Future<void> buscarClimaAoVivo() async {
    if (!mounted) return;
    setState(() => carregando = true);

    try {
      // Coordenadas padrão (Belo Horizonte - MG)
      double latitude = -19.9167;
      double longitude = -43.9345;
      String nomeLocal = 'Belo Horizonte, MG';

      final bool usarLocalizacao =
          await ClimaLocalizacaoService.localizacaoAtivada();

      if (usarLocalizacao) {
        try {
          final posicao = await ClimaLocalizacaoService.obterLocalizacao(
            solicitarPermissao: true,
          );
          latitude = posicao.latitude;
          longitude = posicao.longitude;
          nomeLocal = 'Minha Localização';
        } catch (e) {
          debugPrint('Usando localização padrão: $e');
        }
      }

      final url = Uri.https('://open-meteo.com', '/v1/forecast', {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current': 'temperature_2m,weather_code,is_day',
        'timezone': 'auto',
      });

      final resposta = await http.get(url);

      if (resposta.statusCode == 200) {
        final dados = jsonDecode(resposta.body);
        final atual = dados['current'];
        final int code = atual['weather_code'] ?? 0;
        final bool isDia = (atual['is_day'] ?? 1) == 1;

        if (!mounted) return;
        setState(() {
          cidade = nomeLocal;
          tempCelsiusAtual = (atual['temperature_2m'] as num).round();
          condicao = _traduzirCodigoClima(code);
          condicaoSlug = _mapearIconeOpenMeteo(code, isDia);
          carregando = false;
        });
      } else {
        throw Exception('Erro HTTP ${resposta.statusCode}');
      }
    } catch (e) {
      debugPrint('Erro ao buscar clima: $e');
      if (!mounted) return;
      setState(() {
        cidade = "Belo Horizonte, MG";
        tempCelsiusAtual = 24;
        condicao = "Parcialmente nublado";
        condicaoSlug = "cloudly_day";
        carregando = false;
      });
    }
  }

  String _traduzirCodigoClima(int code) {
    if (code == 0) return 'Céu limpo';
    if (code <= 3) return 'Parcialmente nublado';
    if (code == 45 || code == 48) return 'Neblina';
    if (code >= 51 && code <= 67) return 'Chuva passageira';
    if (code >= 71 && code <= 77) return 'Neve';
    if (code >= 80 && code <= 82) return 'Pancadas de chuva';
    if (code >= 95) return 'Tempestade';
    return 'Nublado';
  }

  String _mapearIconeOpenMeteo(int code, bool isDia) {
    if (code == 0) return isDia ? 'clear_day' : 'clear_night';
    if (code <= 3) return isDia ? 'cloudly_day' : 'cloud';
    if (code == 45 || code == 48) return 'fog';
    if (code >= 51 && code <= 82) return 'rain';
    if (code >= 95) return 'storm';
    return 'cloud';
  }

  IconData getIconeClima() {
    switch (condicaoSlug) {
      case 'clear_day':
        return Icons.wb_sunny;
      case 'clear_night':
        return Icons.nightlight_round;
      case 'rain':
        return Icons.water_drop;
      case 'storm':
        return Icons.thunderstorm;
      case 'cloud':
        return Icons.cloud;
      case 'cloudly_day':
        return Icons.cloud_queue;
      case 'fog':
        return Icons.foggy;
      default:
        return Icons.cloud;
    }
  }

  String ajustarDescricaoClima(String descricao) {
    switch (descricao.toLowerCase().trim()) {
      case 'chuvas esparsas':
        return 'Chuva passageira';
      case 'chuva':
        return 'Chuvoso';
      case 'pancadas de chuva':
        return 'Pancadas de chuva';
      case 'tempo nublado':
        return 'Nublado';
      case 'parcialmente nublado':
        return 'Parcialmente nublado';
      case 'tempo limpo':
        return 'Céu limpo';
      case 'ensolarado':
        return 'Ensolarado';
      case 'tempestade':
        return 'Tempestade';
      case 'neblina':
        return 'Neblina';
      default:
        return descricao;
    }
  }

  void _abrirDetalhesLookDoDia(bool temaEscuro) {
    showModalBottomSheet(
      context: context,
      backgroundColor: temaEscuro ? const Color(0xFF1F1A2C) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Sugestão Inteligente do Dia",
                style: TextStyle(fontFamily: 'AbrilFatface', fontSize: 22),
              ),
              const SizedBox(height: 12),
              Text(
                "Clima atual em $cidade: $temperaturaFormatada ($condicao).",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "• Parte superior: Blusa leve e confortável\n"
                "• Parte inferior: Calça jeans ou alfaiataria\n"
                "• Calçado: Tênis casual branco\n"
                "• Dica: Leve uma terceira peça caso esfrie à noite.",
                style: TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Entendi"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    const Color roxoPrincipal = Color(0xFF4A1A94);
    const Color dourado = Color(0xFFF7CF43);
    final Color corTitulo = temaEscuro ? Colors.white : const Color(0xFF2D005C);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOPO
              Row(
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: Image.asset(
                      "assets/imgs/logo.png",
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Olá, $nomeUsuario!",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: "AbrilFatface",
                            fontSize: 23,
                            color: corTitulo,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Vamos escolher seu look para hoje?",
                          style: TextStyle(
                            fontSize: 13.5,
                            color: temaEscuro ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.settings_outlined,
                      color: corTitulo,
                      size: 26,
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Configuracoes(),
                        ),
                      );
                      if (!mounted) return;
                      _carregarNomeUsuario();
                      buscarClimaAoVivo();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 22),
              // CARTÃO DE CLIMA
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 155),
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B0A75), Color(0xFF6A1B9A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: dourado, width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cidade,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            temperaturaFormatada,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            condicao,
                            style: const TextStyle(
                              color: dourado,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: carregando
                          ? const Center(
                              child: CircularProgressIndicator(color: dourado),
                            )
                          : Icon(getIconeClima(), size: 64, color: dourado),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: carregando ? null : buscarClimaAoVivo,
                  icon: Icon(Icons.refresh, size: 18, color: corTitulo),
                  label: Text(
                    "Atualizar clima",
                    style: TextStyle(
                      color: corTitulo,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // LOOK DO DIA
              if (temaController.sugestoesLooks) ...[
                Text(
                  "Look do dia",
                  style: TextStyle(
                    fontFamily: "AbrilFatface",
                    fontSize: 20,
                    color: corTitulo,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 250,
                  decoration: BoxDecoration(
                    color: temaEscuro ? const Color(0xFF1F1A2C) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: dourado.withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Image.asset(
                            'assets/imgs/Roupas-TelaHome.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.checkroom_rounded,
                                    size: 64,
                                    color: roxoPrincipal.withValues(alpha: 0.4),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Seu look sugerido aparecerá aqui',
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: IconButton(
                          onPressed: () => setState(() => favorito = !favorito),
                          icon: Icon(
                            favorito ? Icons.favorite : Icons.favorite_border,
                            color: favorito ? roxoPrincipal : dourado,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _abrirDetalhesLookDoDia(temaEscuro),
                    child: const Text("Ver detalhes do look"),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
