import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CriarLook extends StatefulWidget {
  const CriarLook({super.key});

  @override
  State<CriarLook> createState() => _CriarLookState();
}

class _CriarLookState extends State<CriarLook> {
  final TextEditingController _nomeController = TextEditingController(
    text: "Look casual",
  );
  final TextEditingController _ocasiaoController = TextEditingController(
    text: "Casual",
  );
  final TextEditingController _anotacoesController = TextEditingController(
    text: "Confortável e perfeito para dias frios",
  );

  final List<Map<String, dynamic>> categoriasDeSelecao = [
    {'nome': 'Blusas', 'chave': 'blusa', 'icone': Icons.checkroom_outlined},
    {
      'nome': 'Calças',
      'chave': 'calca',
      'icone': Icons.accessibility_new_outlined,
    },
    {
      'nome': 'Calçados',
      'chave': 'calcado',
      'icone': Icons.directions_walk_outlined,
    },
    {'nome': 'Acessórios', 'chave': 'bolsa', 'icone': Icons.watch_outlined},
  ];

  final Map<String, Map<String, String>> lookSelecionado = {
    'blusa': {'tipo': 'asset', 'valor': 'assets/imgs/blusa_bege.jpg'},
    'calca': {'tipo': 'asset', 'valor': 'assets/imgs/jaqueta_azul.jpg'},
    'bolsa': {'tipo': 'asset', 'valor': 'assets/imgs/bolsa_marrom.jpg'},
    'calcado': {'tipo': 'asset', 'valor': 'assets/imgs/tenis_branco.jpg'},
  };

  List<Map<String, dynamic>> pecasDoCloset = [];

  @override
  void initState() {
    super.initState();
    _carregarPecasDoCloset();
  }

  Future<void> _carregarPecasDoCloset() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> listaSalva =
        prefs.getStringList('lista_pecas_closet') ?? <String>[];

    final List<Map<String, dynamic>> carregadas = [];
    for (final itemJson in listaSalva) {
      try {
        final map = jsonDecode(itemJson) as Map<String, dynamic>;
        carregadas.add(map);
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      pecasDoCloset = carregadas;
    });
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _ocasiaoController.dispose();
    _anotacoesController.dispose();
    super.dispose();
  }

  String _obterDataAtual() {
    final agora = DateTime.now();
    final dia = agora.day.toString().padLeft(2, '0');
    final mes = agora.month.toString().padLeft(2, '0');
    return '$dia/$mes/${agora.year}';
  }

  void _abrirSeletorDePeca(String nomeCategoria, String chaveSlot) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    const Color dourado = Color(0xFFF7CF43);

    showModalBottomSheet(
      context: context,
      backgroundColor: temaEscuro ? const Color(0xFF1F1A2C) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selecionar $nomeCategoria',
                style: TextStyle(
                  fontFamily: 'AbrilFatface',
                  fontSize: 20,
                  color: temaEscuro ? Colors.white : const Color(0xFF2D005C),
                ),
              ),
              const SizedBox(height: 12),
              if (pecasDoCloset.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.0),
                  child: Center(
                    child: Text(
                      'Nenhuma peça salva no guarda-roupa ainda.\nUsando peças padrão do app.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 220,
                  child: GridView.builder(
                    itemCount: pecasDoCloset.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                    itemBuilder: (context, index) {
                      final peca = pecasDoCloset[index];
                      final String base64Str = (peca['fotoBase64'] ?? '')
                          .toString();
                      final String caminhoAsset = (peca['imagem'] ?? '')
                          .toString();

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (base64Str.isNotEmpty) {
                              lookSelecionado[chaveSlot] = {
                                'tipo': 'base64',
                                'valor': base64Str,
                              };
                            } else if (caminhoAsset.isNotEmpty) {
                              lookSelecionado[chaveSlot] = {
                                'tipo': 'asset',
                                'valor': caminhoAsset,
                              };
                            }
                          });
                          Navigator.pop(context);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: temaEscuro
                                ? const Color(0xFF14101D)
                                : const Color(0xFFFAF6EE),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: dourado.withValues(alpha: 0.7),
                            ),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            children: [
                              Expanded(
                                child: base64Str.isNotEmpty
                                    ? Image.memory(
                                        base64Decode(base64Str),
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                              Icons.checkroom,
                                              color: Colors.grey,
                                            ),
                                      )
                                    : Image.asset(
                                        caminhoAsset,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                              Icons.checkroom,
                                              color: Colors.grey,
                                            ),
                                      ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                (peca['nome'] ?? 'Peça').toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _salvarLook() {
    final String nomeLook = _nomeController.text.trim().isEmpty
        ? 'Look sem nome'
        : _nomeController.text.trim();
    final String ocasiaoLook = _ocasiaoController.text.trim().isEmpty
        ? 'Casual'
        : _ocasiaoController.text.trim();
    final String anotacoesLook = _anotacoesController.text.trim();

    final Map<String, dynamic> novoLook = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'titulo': nomeLook,
      'categoria': ocasiaoLook,
      'anotacoes': anotacoesLook,
      'data': _obterDataAtual(),
      'favorito': false,
      'isPeca': false,
      'pecas': [
        lookSelecionado['blusa']!,
        lookSelecionado['calca']!,
        lookSelecionado['bolsa']!,
        lookSelecionado['calcado']!,
      ],
    };

    Navigator.pop(context, novoLook);
  }

  Widget _construirItemDoLook(Map<String, String> pecaData) {
    final String tipo = pecaData['tipo'] ?? 'asset';
    final String valor = pecaData['valor'] ?? '';
    if (tipo == 'base64' && valor.isNotEmpty) {
      try {
        final Uint8List bytes = base64Decode(valor);
        return Center(
          child: Image.memory(
            bytes,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.checkroom, size: 48, color: Colors.grey);
            },
          ),
        );
      } catch (_) {
        return const Center(
          child: Icon(Icons.checkroom, size: 48, color: Colors.grey),
        );
      }
    }
    return Center(
      child: Image.asset(
        valor,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.checkroom, size: 48, color: Colors.grey);
        },
      ),
    );
  }

  Widget _construirCampoDeTexto(
    String label,
    TextEditingController controlador,
    Color corCard,
    Color corTitulo,
    Color dourado,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: corTitulo,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: corCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dourado, width: 1.5),
          ),
          child: TextField(
            controller: controlador,
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    const Color roxoPrincipal = Color(0xFF4A1A94);
    const Color dourado = Color(0xFFF7CF43);
    final Color corTitulo = temaEscuro ? Colors.white : const Color(0xFF2D005C);
    final Color corCard = temaEscuro ? const Color(0xFF1F1A2C) : Colors.white;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOPO
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: corTitulo,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    "Criar look",
                    style: TextStyle(
                      fontFamily: 'AbrilFatface',
                      fontSize: 22,
                      color: corTitulo,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 18),
              // CATEGORIAS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: categoriasDeSelecao.map((cat) {
                  return GestureDetector(
                    onTap: () => _abrirSeletorDePeca(
                      cat['nome'] as String,
                      cat['chave'] as String,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: corCard,
                            shape: BoxShape.circle,
                            border: Border.all(color: dourado, width: 1.5),
                          ),
                          child: Icon(
                            cat['icone'],
                            color: temaEscuro ? dourado : roxoPrincipal,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cat['nome'],
                          style: TextStyle(
                            fontSize: 12,
                            color: corTitulo,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              // PAINEL 2X2
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: corCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: dourado.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                ),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _construirItemDoLook(lookSelecionado['blusa']!),
                    _construirItemDoLook(lookSelecionado['calca']!),
                    _construirItemDoLook(lookSelecionado['bolsa']!),
                    _construirItemDoLook(lookSelecionado['calcado']!),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              // FORMULÁRIO
              _construirCampoDeTexto(
                "Nome do look",
                _nomeController,
                corCard,
                corTitulo,
                dourado,
              ),
              const SizedBox(height: 16),
              _construirCampoDeTexto(
                "Ocasião",
                _ocasiaoController,
                corCard,
                corTitulo,
                dourado,
              ),
              const SizedBox(height: 16),
              _construirCampoDeTexto(
                "Anotações",
                _anotacoesController,
                corCard,
                corTitulo,
                dourado,
              ),
              const SizedBox(height: 28),
              // BOTÃO SALVAR
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _salvarLook,
                  icon: const Icon(Icons.check_rounded, color: dourado),
                  label: const Text("Salvar look"),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
