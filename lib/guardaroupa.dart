import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pocket_closet/adicionar_peca.dart';
import 'package:pocket_closet/configuracoes.dart';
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
    'Favoritos',
    'Blusas',
    'Calças',
    'Vestidos',
    'Casacos',
    'Calçados',
    'Acessórios',
  ];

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
    temaController.addListener(_atualizarConfiguracoes);
  }

  @override
  void dispose() {
    temaController.removeListener(_atualizarConfiguracoes);
    _buscaController.dispose();
    super.dispose();
  }

  void _atualizarConfiguracoes() {
    if (mounted) setState(() {});
  }

  Future<void> _carregarPecas() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listaSalva =
        prefs.getStringList('lista_pecas_closet') ?? [];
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
          if (decoded.isNotEmpty) map['bytes'] = decoded;
        } catch (_) {}
      }
      return map;
    }).toList();

    final exemplosVisiveis = _pecasIniciais
        .where((exemplo) => !exemplosExcluidos.contains(exemplo['imagem']))
        .toList();

    if (!mounted) return;
    setState(() {
      minhasPecas = [...pecasDoUsuario.reversed, ...exemplosVisiveis];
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
  }

  void _confirmarExclusaoExemplo(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Peça de exemplo'),
        content: Text('Deseja remover "${item['nome']}" do seu guarda-roupa?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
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
    setState(() => item['favorito'] = !(item['favorito'] == true));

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

   List<Map<String, dynamic>> _aplicarFiltrosEOrdenacao() {
    final filtradas = minhasPecas.where((peca) {
      final bool bateCategoria;
      if (categoriaSelecionada == 'Todos') {
        bateCategoria = true;
      } else if (categoriaSelecionada == 'Favoritos') {
        bateCategoria = peca['favorito'] == true;
      } else {
        bateCategoria = peca['categoria'] == categoriaSelecionada;
      }

      final String nomePeca = (peca['nome'] ?? '').toString().toLowerCase();
      final bool bateBusca =
          termoBusca.isEmpty || nomePeca.contains(termoBusca.toLowerCase());
      return bateCategoria && bateBusca;
    }).toList();
    // ... resto da ordenação continua igual


    switch (temaController.ordenacao) {
      case 'Nome (A-Z)':
        filtradas.sort(
          (a, b) => (a['nome'] ?? '').toString().toLowerCase().compareTo(
            (b['nome'] ?? '').toString().toLowerCase(),
          ),
        );
        break;
      case 'Nome (Z-A)':
        filtradas.sort(
          (a, b) => (b['nome'] ?? '').toString().toLowerCase().compareTo(
            (a['nome'] ?? '').toString().toLowerCase(),
          ),
        );
        break;
      case 'Mais antigas':
        return filtradas.reversed.toList();
      case 'Mais recentes':
      default:
        break;
    }
    return filtradas;
  }

  @override
  Widget build(BuildContext context) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    const Color roxoPrincipal = Color(0xFF4A1A94);
    const Color dourado = Color(0xFFF7CF43);
    final Color corTitulo = temaEscuro ? Colors.white : const Color(0xFF2D005C);
    final Color corCard = temaEscuro ? const Color(0xFF1F1A2C) : Colors.white;

    final pecasFiltradas = _aplicarFiltrosEOrdenacao();
    final bool modoLista = temaController.visualizacao == 'Lista';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOPO
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: Image.asset("assets/imgs/logo.png"),
                  ),
                  Text(
                    "Guarda-roupa",
                    style: TextStyle(
                      fontFamily: 'AbrilFatface',
                      fontSize: 22,
                      color: corTitulo,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.settings_outlined, color: corTitulo),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Configuracoes(),
                        ),
                      );
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // BARRA DE PESQUISA
              Container(
                decoration: BoxDecoration(
                  color: corCard,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: dourado, width: 1.5),
                ),
                child: TextField(
                  controller: _buscaController,
                  onChanged: (valor) =>
                      setState(() => termoBusca = valor.trim()),
                  decoration: InputDecoration(
                    hintText: "Buscar peças",
                    prefixIcon: const Icon(Icons.search, color: roxoPrincipal),
                    suffixIcon: termoBusca.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _buscaController.clear();
                              setState(() => termoBusca = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // CATEGORIAS
              SizedBox(
                height: 36,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categorias.length,
                  itemBuilder: (context, index) {
                    final cat = categorias[index];
                    final bool isSelected = cat == categoriaSelecionada;

                    return GestureDetector(
                      onTap: () => setState(() => categoriaSelecionada = cat),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? roxoPrincipal
                              : roxoPrincipal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (temaEscuro ? Colors.white70 : roxoPrincipal),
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
              const SizedBox(height: 16),
              // EXIBIÇÃO DINÂMICA (GRADE OU LISTA)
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
                        ),
                      )
                    : modoLista
                    ? ListView.separated(
                        itemCount: pecasFiltradas.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = pecasFiltradas[index];
                          final bool isExemplo = item['id'] == null;
                          return ListTile(
                            onTap: () async {
                              if (!isExemplo) {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Informacoes(
                                      pecaExistente: Peca.fromMap(item),
                                    ),
                                  ),
                                );
                                _carregarPecas();
                              } else {
                                _confirmarExclusaoExemplo(item);
                              }
                            },
                            tileColor: corCard,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: dourado.withValues(alpha: 0.6),
                              ),
                            ),
                            leading: SizedBox(
                              width: 48,
                              height: 48,
                              child: _imagemPeca(item),
                            ),
                            title: Text(
                              item['nome'] ?? 'Peça',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(item['categoria'] ?? ''),
                            trailing: IconButton(
                              icon: Icon(
                                item['favorito'] == true
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: item['favorito'] == true
                                    ? roxoPrincipal
                                    : dourado,
                              ),
                              onPressed: () => _alternarFavorito(item),
                            ),
                          );
                        },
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
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Informacoes(
                                      pecaExistente: Peca.fromMap(item),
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
                                color: corCard,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: dourado.withValues(alpha: 0.7),
                                  width: 1.2,
                                ),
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
                                            child: _imagemPeca(item),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item['nome'] ?? 'Peça',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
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
                                            ? roxoPrincipal
                                            : dourado,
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
              // BOTÃO PADRONIZADO ADICIONAR PEÇA
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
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
                    icon: const Icon(
                      Icons.add_a_photo_outlined,
                      color: dourado,
                    ),
                    label: const Text("Adicionar peça"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // GARANTA QUE ESTA FUNÇÃO ESTEJA AQUI DENTRO DA CLASSE _GuardaRoupaState
  Widget _imagemPeca(Map<String, dynamic> item) {
    if (item['bytes'] != null && (item['bytes'] as Uint8List).isNotEmpty) {
      return Image.memory(
        item['bytes'],
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.checkroom, size: 36, color: Colors.grey),
      );
    }
    return Image.asset(
      item['imagem'] ?? '',
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.checkroom, size: 36, color: Colors.grey),
    );
  }
} // <-- Última chave da classe
