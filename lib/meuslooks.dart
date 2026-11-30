import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pocket_closet/criarlooks.dart';
import 'package:pocket_closet/informacoes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MeusLooks extends StatefulWidget {
  const MeusLooks({super.key});

  @override
  State<MeusLooks> createState() => _MeusLooksState();
}

class _MeusLooksState extends State<MeusLooks> {
  // Categoria selecionada que inicia ativa no aplicativo
  String categoriaSelecionada = 'Todos';

  // Texto digitado na barra de pesquisa
  String termoPesquisa = '';

  // Lista dinâmica que gera o menu horizontal superior de filtros
  final List<String> categorias = [
    'Todos',
    'Favoritos',
    'Casual',
    'Trabalho',
    'Praia',
  ];

  // Lista de looks montados
  List<Map<String, dynamic>> listaDeLooks = [];

  // Lista de peças que foram favoritadas no Guarda-roupa / Detalhes
  List<Map<String, dynamic>> pecasFavoritas = [];

  @override
  void initState() {
    super.initState();
    _carregarLooks();
    _carregarFavoritos();
  }

  // Carrega todos os looks salvos no SharedPreferences
  Future<void> _carregarLooks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> looksSalvos =
        prefs.getStringList('lista_looks_salvos') ?? <String>[];

    final List<Map<String, dynamic>> carregados = [];
    for (final itemJson in looksSalvos) {
      try {
        final map = jsonDecode(itemJson) as Map<String, dynamic>;
        carregados.add(map);
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      listaDeLooks = carregados;
    });
  }

  // Persiste a lista de looks no SharedPreferences
  Future<void> _salvarLooks() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> looksJson = listaDeLooks
        .map((look) => jsonEncode(look))
        .toList();
    await prefs.setStringList('lista_looks_salvos', looksJson);
  }

  // Busca no SharedPreferences todas as peças marcadas com 'favorito': true
  Future<void> _carregarFavoritos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listaSalva = List<String>.of(
      prefs.getStringList('lista_pecas_closet') ?? <String>[],
    );

    final List<Map<String, dynamic>> favoritas = [];

    for (final itemJson in listaSalva) {
      final map = jsonDecode(itemJson) as Map<String, dynamic>;
      if (map['favorito'] == true) {
        if (map['fotoBase64'] != null &&
            (map['fotoBase64'] as String).isNotEmpty) {
          map['bytes'] = base64Decode(map['fotoBase64']);
        }
        // Padroniza os campos para exibição no card de MeusLooks
        map['titulo'] = map['nome'] ?? 'Peça favorita';
        map['data'] = map['adicionadaEm'] ?? '';
        map['isPeca'] = true;
        favoritas.add(map);
      }
    }

    if (!mounted) return;
    setState(() {
      pecasFavoritas = favoritas;
    });
  }

  // Alterna o favorito tanto para looks quanto para peças vindas do Guarda-roupa
  Future<void> _alternarFavoritoItem(Map<String, dynamic> item) async {
    if (item['isPeca'] == true && item['id'] != null) {
      final prefs = await SharedPreferences.getInstance();
      final List<String> listaSalva = List<String>.of(
        prefs.getStringList('lista_pecas_closet') ?? <String>[],
      );

      final int index = listaSalva.indexWhere(
        (jsonStr) => jsonDecode(jsonStr)['id'] == item['id'],
      );

      if (index != -1) {
        final mapSalvo = jsonDecode(listaSalva[index]) as Map<String, dynamic>;
        mapSalvo['favorito'] = false;
        listaSalva[index] = jsonEncode(mapSalvo);
        await prefs.setStringList('lista_pecas_closet', listaSalva);
      }

      // Recarrega a lista para remover a peça desfavoritada da aba Favoritos
      _carregarFavoritos();
    } else {
      setState(() {
        item['favorito'] = !(item['favorito'] == true);
      });
      await _salvarLooks();
    }
  }

  // Navega para a tela CriarLook e recebe o novo card montado
  Future<void> _navegarParaCriarLook() async {
    final resultado = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const CriarLook()),
    );

    if (resultado != null) {
      setState(() {
        listaDeLooks.insert(0, resultado);
        categoriaSelecionada = 'Todos';
      });
      await _salvarLooks();
    }
  }

  // Mostra detalhes do look montado ao clicar no card (e permite excluir)
  void _mostrarDetalhesDoLook(Map<String, dynamic> look) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            look['titulo'] ?? 'Look',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 180,
                width: 180,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F4F0),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: _construirVisualDoCard(look),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Ocasião: ${look['categoria'] ?? 'Não informada'}',
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              if ((look['anotacoes'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Anotações: ${look['anotacoes']}',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                setState(() {
                  listaDeLooks.removeWhere((item) => item['id'] == look['id']);
                });
                await _salvarLooks();
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Excluir', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Fechar',
                style: TextStyle(color: Colors.purple),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Se a aba 'Favoritos' estiver selecionada, une os looks favoritados com as peças favoritadas
    final List<Map<String, dynamic>> itensPorCategoria =
        categoriaSelecionada == 'Favoritos'
        ? [
            ...listaDeLooks.where((look) => look['favorito'] == true),
            ...pecasFavoritas,
          ]
        : listaDeLooks.where((look) {
            if (categoriaSelecionada == 'Todos') return true;
            return (look['categoria'] ?? '').toString().toLowerCase() ==
                categoriaSelecionada.toLowerCase();
          }).toList();

    // Filtra também pelo texto digitado na barra de pesquisa
    final List<Map<String, dynamic>> itensExibidos = termoPesquisa.isEmpty
        ? itensPorCategoria
        : itensPorCategoria.where((item) {
            final titulo = (item['titulo'] ?? '').toString().toLowerCase();
            return titulo.contains(termoPesquisa.toLowerCase());
          }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================================
              // TOPO: LOGO, TÍTULO CENTRAL E BOTÃO MAIS (+)
              // ==================================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: Image.asset("assets/imgs/logo.png"),
                  ),
                  const Text(
                    "Meus looks",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.purple, size: 28),
                    onPressed: _navegarParaCriarLook,
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // ==================================================
              // BARRA DE PESQUISA
              // ==================================================
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.amber.shade400, width: 1.5),
                ),
                child: TextField(
                  onChanged: (valor) {
                    setState(() {
                      termoPesquisa = valor;
                    });
                  },
                  decoration: const InputDecoration(
                    hintText: "Buscar peças ou looks",
                    hintStyle: TextStyle(color: Colors.grey),
                    prefixIcon: Icon(Icons.search, color: Colors.purple),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // ==================================================
              // ABAS FILTRADORAS HORIZONTAIS
              // ==================================================
              SizedBox(
                height: 35,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categorias.length,
                  itemBuilder: (context, index) {
                    final cat = categorias[index];
                    final bool isSelected = cat == categoriaSelecionada;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          categoriaSelecionada = cat;
                        });
                        // Atualiza os favoritos sempre que o usuário tocar na aba Favoritos
                        if (cat == 'Favoritos') {
                          _carregarFavoritos();
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 15),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.purple
                              : Colors.purple.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.purple,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 15),
              // ==================================================
              // GRID DE LOOKS E FAVORITOS (2 colunas)
              // ==================================================
              Expanded(
                child: itensExibidos.isEmpty
                    ? Center(
                        child: Text(
                          categoriaSelecionada == 'Favoritos'
                              ? 'Nenhuma peça ou look favoritado ainda.'
                              : 'Nenhum look encontrado nesta categoria.',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : GridView.builder(
                        itemCount: itensExibidos.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.8,
                            ),
                        itemBuilder: (context, index) {
                          final item = itensExibidos[index];
                          return GestureDetector(
                            onTap: () async {
                              // Se for uma peça vinda do guarda-roupa, permite abrir os detalhes dela
                              if (item['isPeca'] == true &&
                                  item['id'] != null) {
                                final peca = Peca.fromMap(item);
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        Informacoes(pecaExistente: peca),
                                  ),
                                );
                                _carregarFavoritos();
                              } else {
                                _mostrarDetalhesDoLook(item);
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7F4F0),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Stack(
                                      children: [
                                        Center(
                                          child: Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: _construirVisualDoCard(item),
                                          ),
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap: () =>
                                                _alternarFavoritoItem(item),
                                            child: Icon(
                                              item['favorito'] == true
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              size: 18,
                                              color: item['favorito'] == true
                                                  ? Colors.purple
                                                  : Colors.amber,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item['titulo'] ?? 'Look',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item['data'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Constrói o visual interno do card (grade 2x2 para looks montados ou imagem única para peças)
  Widget _construirVisualDoCard(Map<String, dynamic> item) {
    if (item['pecas'] != null && item['pecas'] is List) {
      final List pecas = item['pecas'];
      return GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        physics: const NeverScrollableScrollPhysics(),
        children: pecas.map((pecaObj) {
          if (pecaObj is Map) {
            final String tipo = (pecaObj['tipo'] ?? 'asset').toString();
            final String valor = (pecaObj['valor'] ?? '').toString();
            if (tipo == 'base64' && valor.isNotEmpty) {
              try {
                final Uint8List bytes = base64Decode(valor);
                return Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, _) =>
                      const Icon(Icons.checkroom, size: 24, color: Colors.grey),
                );
              } catch (_) {
                return const Icon(
                  Icons.checkroom,
                  size: 24,
                  color: Colors.grey,
                );
              }
            }
            return Image.asset(
              valor,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.checkroom, size: 24, color: Colors.grey),
            );
          }
          return const Icon(Icons.checkroom, size: 24, color: Colors.grey);
        }).toList(),
      );
    }
    if (item['bytes'] != null) {
      return Image.memory(
        item['bytes'],
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.dry_cleaning, size: 50, color: Colors.grey);
        },
      );
    }
    return Image.asset(
      item['imagem'] ?? '',
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.dry_cleaning, size: 50, color: Colors.grey);
      },
    );
  }
}
