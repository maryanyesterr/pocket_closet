import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pocket_closet/adicionar_peca.dart';
import 'package:pocket_closet/informacoes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GuardaRoupa extends StatefulWidget {
  const GuardaRoupa({super.key});

  @override
  State<GuardaRoupa> createState() => _GuardaRoupaState();
}

class _GuardaRoupaState extends State<GuardaRoupa> {
  String categoriaSelecionada = 'Todos';
  String termoBusca = '';
  final TextEditingController _buscaController = TextEditingController();

  final List<String> categorias = [
    'Todos',
    'Blusas',
    'Calças',
    'Vestidos',
    'Casacos',
    'Calçados',
    'Acessórios',
  ];

  // Lista inicial com suas peças de exemplo
  final List<Map<String, dynamic>> _pecasIniciais = [
    {
      'nome': 'Blusa bege',
      'imagem': 'assets/imgs/blusa_bege.jpg',
      'favorito': true,
      'categoria': 'Blusas',
    },
    {
      'nome': 'Jaqueta azul',
      'imagem': 'assets/imgs/jaqueta_azul.jpg',
      'favorito': false,
      'categoria': 'Casacos',
    },
    {
      'nome': 'Casaco bege',
      'imagem': 'assets/imgs/casaco_bege.jpg',
      'favorito': false,
      'categoria': 'Casacos',
    },
    {
      'nome': 'Vestido preto',
      'imagem': 'assets/imgs/vestido_preto.jpg',
      'favorito': false,
      'categoria': 'Vestidos',
    },
    {
      'nome': 'Tênis branco',
      'imagem': 'assets/imgs/tenis_branco.jpg',
      'favorito': true,
      'categoria': 'Calçados',
    },
    {
      'nome': 'Bolsa marrom',
      'imagem': 'assets/imgs/bolsa_marrom.jpg',
      'favorito': false,
      'categoria': 'Acessórios',
    },
    {
      'nome': 'Óculos escuros',
      'imagem': 'assets/imgs/oculos_escuros.jpg',
      'favorito': false,
      'categoria': 'Acessórios',
    },
  ];

  List<Map<String, dynamic>> minhasPecas = [];

  @override
  void initState() {
    super.initState();
    _carregarPecas();
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregarPecas() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listaSalva =
        prefs.getStringList('lista_pecas_closet') ?? [];

    // Busca a lista de exemplos que o usuário já excluiu anteriormente
    final List<String> exemplosExcluidos =
        prefs.getStringList('exemplos_excluidos') ?? [];

    final List<Map<String, dynamic>> pecasDoUsuario = listaSalva.map((
      itemJson,
    ) {
      final map = jsonDecode(itemJson) as Map<String, dynamic>;
      final foto = map['fotoBase64'];
      if (foto is String && foto.isNotEmpty) {
        try {
          final decoded = base64Decode(foto);
          if (decoded.isNotEmpty) {
            map['bytes'] = decoded;
          }
        } catch (_) {}
      }
      return map;
    }).toList();
    // Filtra para mostrar apenas os exemplos que NÃO estão na lista de excluídos
    final exemplosVisiveis = _pecasIniciais
        .where((exemplo) => !exemplosExcluidos.contains(exemplo['imagem']))
        .toList();

    if (!mounted) return;
    setState(() {
      minhasPecas = [...pecasDoUsuario, ...exemplosVisiveis];
    });
  }

  Future<void> _excluirExemplo(Map<String, dynamic> item) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> exemplosExcluidos =
        prefs.getStringList('exemplos_excluidos') ?? [];

    final String identificador = item['imagem'];

    if (!exemplosExcluidos.contains(identificador)) {
      exemplosExcluidos.add(identificador);
      await prefs.setStringList('exemplos_excluidos', exemplosExcluidos);
    }

    _carregarPecas();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Peça de exemplo removida.'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _confirmarExclusaoExemplo(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Peça de exemplo'),
        content: Text(
          'A peça "${item['nome']}" é apenas um exemplo e não pode ser editada. Deseja excluí-la do seu guarda-roupa?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _excluirExemplo(item);
            },
            child: const Text(
              'Excluir',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _alternarFavorito(Map<String, dynamic> item) async {
    setState(() {
      item['favorito'] = !(item['favorito'] == true);
    });

    if (item['id'] != null) {
      final prefs = await SharedPreferences.getInstance();
      final List<String> listaSalva = List<String>.of(
        prefs.getStringList('lista_pecas_closet') ?? [],
      );

      final int index = listaSalva.indexWhere(
        (jsonStr) => jsonDecode(jsonStr)['id'] == item['id'],
      );

      if (index != -1) {
        final mapSalvo = jsonDecode(listaSalva[index]) as Map<String, dynamic>;
        mapSalvo['favorito'] = item['favorito'];
        listaSalva[index] = jsonEncode(mapSalvo);
        await prefs.setStringList('lista_pecas_closet', listaSalva);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filtra por categoria E pelo texto digitado na busca
    final pecasFiltradas = minhasPecas.where((peca) {
      final bool bateCategoria =
          categoriaSelecionada == 'Todos' ||
          peca['categoria'] == categoriaSelecionada;

      final String nomePeca = (peca['nome'] ?? '').toString().toLowerCase();
      final bool bateBusca =
          termoBusca.isEmpty || nomePeca.contains(termoBusca.toLowerCase());

      return bateCategoria && bateBusca;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOPO: LOGO, TÍTULO E FILTRO
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: Image.asset("assets/imgs/logo.png"),
                  ),
                  const Text(
                    "Guarda-roupa",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.tune, color: Colors.purple),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // BARRA DE PESQUISA FUNCIONAL
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.amber.shade400, width: 1.5),
                ),
                child: TextField(
                  controller: _buscaController,
                  onChanged: (valor) {
                    setState(() {
                      termoBusca = valor.trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Buscar peças",
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, color: Colors.purple),
                    suffixIcon: termoBusca.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _buscaController.clear();
                              setState(() {
                                termoBusca = '';
                              });
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // MENU HORIZONTAL DE CATEGORIAS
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
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              // GRID DE ROUPAS (OU MENSAGEM DE VAZIO)
              Expanded(
                child: pecasFiltradas.isEmpty
                    ? Center(
                        child: Text(
                          termoBusca.isNotEmpty
                              ? 'Nenhuma peça encontrada para "$termoBusca".'
                              : 'Nenhuma peça nesta categoria.',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : GridView.builder(
                        itemCount: pecasFiltradas.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.75,
                            ),
                        itemBuilder: (context, index) {
                          final item = pecasFiltradas[index];
                          final bool isExemplo = item['id'] == null;
                          return GestureDetector(
                            onTap: () async {
                              if (!isExemplo) {
                                final pecaParaEditar = Peca.fromMap(item);
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Informacoes(
                                      pecaExistente: pecaParaEditar,
                                    ),
                                  ),
                                );
                                _carregarPecas();
                              } else {
                                _confirmarExclusaoExemplo(item);
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: Colors.amber.shade200,
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Center(
                                            child:
                                                (item['bytes'] != null &&
                                                    (item['bytes'] as Uint8List)
                                                        .isNotEmpty)
                                                ? Image.memory(
                                                    item['bytes'],
                                                    fit: BoxFit.contain,
                                                    errorBuilder:
                                                        (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) {
                                                          return const Icon(
                                                            Icons.checkroom,
                                                            size: 40,
                                                            color: Colors.grey,
                                                          );
                                                        },
                                                  )
                                                : Image.asset(
                                                    item['imagem'] ?? '',
                                                    fit: BoxFit.contain,
                                                    errorBuilder:
                                                        (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) {
                                                          return const Icon(
                                                            Icons.checkroom,
                                                            size: 40,
                                                            color: Colors.grey,
                                                          );
                                                        },
                                                  ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item['nome'] ?? 'Peça',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  // BOTÃO DE EXCLUIR (APENAS PARA EXEMPLOS)
                                  if (isExemplo)
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () =>
                                            _confirmarExclusaoExemplo(item),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.85,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline,
                                            size: 16,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ),
                                    ),
                                  // BOTÃO DE FAVORITAR
                                  Positioned(
                                    bottom: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _alternarFavorito(item),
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
                          );
                        },
                      ),
              ),
              // BOTÃO INFERIOR ROXO: ADICIONAR PEÇA
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const TirarFoto(iniciarAutomaticamente: false),
                        ),
                      );
                      _carregarPecas();
                    },
                    child: const Text(
                      "Adicionar peça",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
