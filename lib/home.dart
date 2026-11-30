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
  State<Home> createState() => _GuardaRoupaState();
}

class _GuardaRoupaState extends State<Home> {
  // ============================================================
  // DADOS DO USUÁRIO E DO CLIMA
  // ============================================================
  String nomeUsuario = "Visitante";

  String cidade = "Carregando...";
  String temperatura = "--°C";
  String condicao = "Buscando clima...";
  String condicaoSlug = "cloud";

  bool carregando = true;

  // ============================================================
  // CONTROLE DE FAVORITO
  // ============================================================
  bool favorito = false;

  final String apiKey = "d10fa021";

  // ============================================================
  // TIMER PARA ATUALIZAÇÃO AUTOMÁTICA
  // ============================================================
  Timer? timerClima;

  @override
  void initState() {
    super.initState();

    // Pega imediatamente da memória se acabou de cadastrar/logar
    if (Cadastro.nomeCadastrado.isNotEmpty) {
      nomeUsuario = Cadastro.nomeCadastrado;
    }

    // Carrega do armazenamento local caso o app tenha sido reaberto
    _carregarNomeUsuario();

    // Busca o clima assim que a tela abre
    buscarClimaAoVivo();

    // Atualiza automaticamente a cada 30 minutos
    timerClima = Timer.periodic(const Duration(minutes: 30), (timer) {
      buscarClimaAoVivo();
    });
  }

  @override
  void dispose() {
    timerClima?.cancel();
    super.dispose();
  }

  // ============================================================
  // CARREGAR NOME DO USUÁRIO SALVO
  // ============================================================
  Future<void> _carregarNomeUsuario() async {
    if (Cadastro.nomeCadastrado.isNotEmpty && mounted) {
      setState(() {
        nomeUsuario = Cadastro.nomeCadastrado;
      });
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final nomeSalvo = prefs.getString('usuario_nome');

      if (nomeSalvo != null && nomeSalvo.trim().isNotEmpty && mounted) {
        setState(() {
          nomeUsuario = nomeSalvo.trim();
        });
      }
    } catch (_) {}
  }

  // ============================================================
  // BUSCAR CLIMA NA API DA HG BRASIL
  // ============================================================
  Future<void> buscarClimaAoVivo() async {
    if (!mounted) return;

    setState(() {
      carregando = true;
    });

    try {
      final parametros = <String, String>{
        'key': apiKey,
        'format': 'json-cors',
        'locale': 'pt',
      };

      final bool usarLocalizacao =
          await ClimaLocalizacaoService.localizacaoAtivada();

      if (usarLocalizacao) {
        try {
          final posicao = await ClimaLocalizacaoService.obterLocalizacao();
          parametros['lat'] = posicao.latitude.toString();
          parametros['lon'] = posicao.longitude.toString();
        } catch (e) {
          debugPrint('Localização indisponível: $e');
          parametros['city_name'] = 'Belo Horizonte,MG';
        }
      } else {
        parametros['city_name'] = 'Belo Horizonte,MG';
      }

      final url = Uri.https('api.hgbrasil.com', '/weather', parametros);

      final resposta = await http.get(url);

      if (resposta.statusCode == 200) {
        final dados = jsonDecode(resposta.body);

        if (dados['valid_key'] != true) {
          if (!mounted) return;
          setState(() {
            cidade = "Erro";
            temperatura = "--°C";
            condicao = "Chave da API inválida";
            carregando = false;
          });
          return;
        }

        final resultados = dados['results'];

        if (!mounted) return;
        setState(() {
          cidade = resultados['city'] ?? 'Belo Horizonte, MG';
          temperatura = '${resultados['temp'] ?? '--'}°C';
          condicao = ajustarDescricaoClima(
            resultados['description'] ?? 'Sem informação sobre o clima',
          );
          condicaoSlug = resultados['condition_slug'] ?? 'cloud';
          carregando = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          cidade = "Erro";
          temperatura = "--°C";
          condicao = "Erro ao consultar o servidor (${resposta.statusCode})";
          carregando = false;
        });
      }
    } catch (e) {
      debugPrint('Erro ao buscar clima: $e');
      if (!mounted) return;
      setState(() {
        cidade = "Sem conexão";
        temperatura = "--°C";
        condicao = "Não foi possível carregar o clima";
        carregando = false;
      });
    }
  }

  // ============================================================
  // ÍCONE DE ACORDO COM O CLIMA
  // ============================================================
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
      case 'cloudly_night':
        return Icons.cloud;
      case 'fog':
        return Icons.foggy;
      default:
        return Icons.cloud;
    }
  }

  // ============================================================
  // AJUSTAR DESCRIÇÃO DO CLIMA
  // ============================================================
  String ajustarDescricaoClima(String descricao) {
    final texto = descricao.toLowerCase().trim();

    switch (texto) {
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

  // ============================================================
  // TELA
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================================
              // TOPO (NOME DINÂMICO E ÍCONE DE TRÊS BOLINHAS)
              // ==================================================
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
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
                          style: const TextStyle(
                            fontFamily: "YoungSerif",
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Vamos escolher seu look para hoje?",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(
                      Icons.more_vert,
                      color: Color.fromRGBO(45, 0, 92, 1),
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

              const SizedBox(height: 24),

              // ==================================================
              // BLOCO ROXO DO CLIMA (ALTURA FLEXÍVEL SEM OVERFLOW)
              // ==================================================
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 160),
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(81, 17, 147, 1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            cidade,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            temperatura,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            condicao,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 85,
                      height: 90,
                      child: carregando
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              getIconeClima(),
                              size: 68,
                              color: Colors.white,
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // ==================================================
              // ATUALIZAR CLIMA
              // ==================================================
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: carregando ? null : buscarClimaAoVivo,
                  icon: const Icon(
                    Icons.refresh,
                    size: 18,
                    color: Color.fromRGBO(81, 17, 147, 1),
                  ),
                  label: const Text(
                    "Atualizar clima",
                    style: TextStyle(
                      color: Color.fromRGBO(81, 17, 147, 1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // ==================================================
              // LOOK DO DIA
              // ==================================================
              const Text(
                "Look do dia",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                height: 260,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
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
                                  color: Colors.purple.shade200,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Seu look sugerido aparecerá aqui',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 6,
                      child: IconButton(
                        onPressed: () {
                          setState(() {
                            favorito = !favorito;
                          });
                        },
                        icon: Icon(
                          favorito ? Icons.favorite : Icons.favorite_border,
                          color: favorito
                              ? Colors.purple 
                              : Colors.amber,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // ==================================================
              // VER DETALHES
              // ==================================================
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromRGBO(81, 17, 147, 1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text(
                    "Ver detalhes do look",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
