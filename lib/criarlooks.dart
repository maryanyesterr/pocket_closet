import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Widget Stateful porque gerencia campos de texto preenchíveis e estados de seleção
class CriarLook extends StatefulWidget {
  const CriarLook({super.key});

  @override
  State<CriarLook> createState() => _CriarLookState();
}

class _CriarLookState extends State<CriarLook> {
  // Controladores para capturar e automatizar os textos digitados nos formulários
  final TextEditingController _nomeController = TextEditingController(
    text: "Look casual",
  );
  final TextEditingController _ocasiaoController = TextEditingController(
    text: "Casual",
  );
  final TextEditingController _anotacoesController = TextEditingController(
    text: "Confortável e perfeito para dias frios",
  );

  // Lista que gera os botões redondos de categorias superiores automaticamente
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

  // Map armazenando as peças selecionadas atualmente para compor o look central.
  // Cada slot aceita caminho de asset ('asset') ou foto real salva no closet ('base64').
  final Map<String, Map<String, String>> lookSelecionado = {
    'blusa': {'tipo': 'asset', 'valor': 'assets/img/blusa_bege.png'},
    'calca': {'tipo': 'asset', 'valor': 'assets/img/calca_jeans.png'},
    'bolsa': {'tipo': 'asset', 'valor': 'assets/img/bolsa_marrom.png'},
    'calcado': {'tipo': 'asset', 'valor': 'assets/img/tenis_branco.png'},
  };

  // Peças carregadas do guarda-roupa do usuário (SharedPreferences)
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
    // Descarta os controladores ao fechar a tela para evitar vazamento de memória (memory leak)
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

  // Abre um modal inferior para escolher uma peça do guarda-roupa para o quadrante clicado
  void _abrirSeletorDePeca(String nomeCategoria, String chaveSlot) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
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
                            color: const Color(0xFFF7F4F0),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.shade200),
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

    // Cria o mapa completo do look para ser enviado de volta à tela MeusLooks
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

    debugPrint('Salvando Look: $nomeLook | $ocasiaoLook | $anotacoesLook');

    // Retorna para a tela MeusLooks enviando o novo card criado
    Navigator.pop(context, novoLook);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.white, // Define o fundo branco limpo conforme o protótipo
      body: SafeArea(
        // Impede que o conteúdo suma sob entalhes de tela (notch da câmera)
        child: SingleChildScrollView(
          // Permite rolar a tela se os campos ou o teclado ocuparem muito espaço
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 10.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ==================================================
                // TOPO: BOTÃO VOLTAR E TÍTULO PRINCIPAL
                // ==================================================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.purple,
                        size: 20,
                      ),
                      onPressed: () {
                        Navigator.pop(
                          context,
                        ); // Comando para retornar à tela anterior
                      },
                    ),
                    const Text(
                      "Criar look",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 40), // Espaçador para manter o título centralizado por simetria
                  ],
                ),
                const SizedBox(height: 20),
                // ==================================================
                // BARRA HORIZONTAL DE SELEÇÃO DE CATEGORIAS
                // ==================================================
                Row(
                  mainAxisAlignment: MainAxisAlignment
                      .spaceAround, // Distribui igualmente os botões redondos
                  children: categoriasDeSelecao.map((cat) {
                    return GestureDetector(
                      onTap: () => _abrirSeletorDePeca(
                        cat['nome'] as String,
                        cat['chave'] as String,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.grey.shade300,
                                width: 1,
                              ), // Contorno cinza suave
                            ),
                            child: Icon(
                              cat['icone'],
                              color: Colors.purple,
                              size: 24,
                            ), // Ícone representativo
                          ),
                          const SizedBox(height: 6),
                          Text(
                            cat['nome'],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 25),
                // ==================================================
                // PAINEL CENTRAL DE VISUALIZAÇÃO DO LOOK (Quadrante 2x2)
                // ==================================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFFF7F4F0,
                    ), // Cor bege/cinza suave de fundo idêntica à imagem
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: GridView.count(
                    shrinkWrap: true, // Força o GridView a usar apenas o espaço necessário do conteúdo
                    physics: const NeverScrollableScrollPhysics(), // Desativa a rolagem interna do Grid
                    crossAxisCount: 2, // Define a divisão em 2 colunas
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      // Renderização automatizada de cada pedaço do look
                      _construirItemDoLook(lookSelecionado['blusa']!),
                      _construirItemDoLook(lookSelecionado['calca']!),
                      _construirItemDoLook(lookSelecionado['bolsa']!),
                      _construirItemDoLook(lookSelecionado['calcado']!),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                // ==================================================
                // FORMULÁRIO: CAMPOS DE TEXTO AUTOMATIZADOS (TextFields)
                // ==================================================
                _construirCampoDeTexto("Nome do look", _nomeController),
                const SizedBox(height: 16),
                _construirCampoDeTexto("Ocasião", _ocasiaoController),
                const SizedBox(height: 16),
                _construirCampoDeTexto("Anotações", _anotacoesController),
                const SizedBox(height: 30),
                // ==================================================
                // BOTÃO INFERIOR ROXO: SALVAR LOOK
                // ==================================================
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(
                        81,
                        17,
                        147,
                        1,
                      ), // Roxo escuro do layout original
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          25,
                        ), // Bordas arredondadas e ovais
                      ),
                    ),
                    onPressed: _salvarLook,
                    child: const Text(
                      "Salvar look",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Função auxiliar para criar os blocos de imagem internos do painel central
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
        // Fallback: se a imagem física não existir na pasta assets, coloca um cabide cinza para o app não quebrar
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.checkroom, size: 48, color: Colors.grey);
        },
      ),
    );
  }

  // Função auxiliar para construir e padronizar as caixas de digitação (formulários)
  Widget _construirCampoDeTexto(
    String label,
    TextEditingController controlador,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.amber.shade200,
              width: 1.5,
            ), // Borda fina amarela do design original
          ),
          child: TextField(
            controller: controlador, // Vincula o controlador dinâmico
            style: const TextStyle(fontSize: 14, color: Colors.black),
            decoration: const InputDecoration(
              border:
                  InputBorder.none, // Oculta a linha padrão inferior do Flutter
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ), // Alinhamento interno do texto
            ),
          ),
        ),
      ],
    );
  }
}
