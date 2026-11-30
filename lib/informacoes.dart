import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────
// Cores e estilos
// ─────────────────────────────────────────────────────────────

class AppColors {
  static const bg = Color(0xFFFAF6EE);
  static const ink = Color(0xFF2D0E5C);
  static const purple = Color(0xFF4A1A94);
  static const lilac = Color(0xFFEFE6FA);
  static const lilacSoft = Color(0xFFF0E8FA);
  static const lilacOff = Color(0xFFF4EEFB);
  static const border = Color(0xFFE6D9F7);
  static const chipBorder = Color(0xFFD5C2F0);
  static const dots = Color(0xFFD8C7F1);
  static const muted = Color(0xFF6B5A87);
  static const body = Color(0xFF4A3870);

  static const yellowShadow = Color(0xFFC99A00);
  static const wine = Color(0xFF9B1C46);
  static const wineBorder = Color(0xFFE3B8C6);
  static const switchOff = Color(0xFFCFC3E0);
}

TextStyle display(
  double size, {
  FontWeight weight = FontWeight.w700,
  Color color = AppColors.ink,
  double? letterSpacing,
  double? height,
}) => TextStyle(
  fontSize: size,
  fontWeight: weight,
  color: color,
  letterSpacing: letterSpacing,
  height: height,
);

TextStyle body(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.ink,
  double? letterSpacing,
  double? height,
}) => TextStyle(
  fontSize: size,
  fontWeight: weight,
  color: color,
  letterSpacing: letterSpacing,
  height: height,
);
// ─────────────────────────────────────────────────────────────
// Dados
// ─────────────────────────────────────────────────────────────

const kCategorias = [
  'Blusas',
  'Calças',
  'Vestidos',
  'Casacos',
  'Calçados',
  'Acessórios',
];
const kTecidos = [
  'Tricô',
  'Algodão',
  'Linho',
  'Jeans',
  'Couro',
  'Malha',
  'Seda',
  'Veludo',
  'Poliéster',
  'Lã',
  'Renda',
  'Viscose',
  'Cetim',
  'Nylon',
  'Camurça',
  'Chiffon',
  'Sarja',
  'Crepe',
  'Lurex',
  'Microfibra',
  'Tweed',
  'Flanela',
  'Jersey',
  'Organza',
  'Tule',
  'Denim',
  'Veludo Cotelê',
  'Moletom',
  'Ribana',
  'Jacquard',
  'Suedine',
  'Popeline',
  'Gabardine',
  'Cetim de Seda',
  'Lã Fria',
  'Lã Batida',
  'Lã Moletom',
];
const kEstacoes = ['Primavera', 'Verão', 'Outono', 'Inverno'];
const kOcasioes = [
  'Casual',
  'Trabalho',
  'Festa',
  'Esporte',
  'Formal',
  'Escola',
  'Viagem',
  'Noite',
  'Dia a dia',
  'Praia',
  'Inverno',
  'Verão',
  'Casamento',
  'Aniversário',
  'Jantar',
  'Reunião',
  'Evento',
  'Balada',
  'Show',
  'Festival',
  'Picnic',
  'Churrasco',
  'Passeio',
  'Compras',
  'Cinema',
  'Teatro',
  'Café',
  'Almoço',
  'Brunch',
  'Férias',
];

class CorOpcao {
  const CorOpcao(this.nome, this.color, this.ink);
  final String nome;
  final Color color;
  final Color ink;
}

const kCores = [
  CorOpcao('Bege', Color(0xFFD9BF98), AppColors.ink),
  CorOpcao('Preto', Color(0xFF231F2B), Colors.white),
  CorOpcao('Branco', Color(0xFFF6F2EA), AppColors.ink),
  CorOpcao('Cinza', Color(0xFFA09DA8), AppColors.ink),
  CorOpcao('Azul Escuro', Color(0xFF3E6DB4), Colors.white),
  CorOpcao('Verde', Color(0xFF4F8553), Colors.white),
  CorOpcao('Vermelho', Color(0xFFC4403F), Colors.white),
  CorOpcao('Rosa', Color(0xFFEBA9C2), AppColors.ink),
  CorOpcao('Roxo', Color(0xFF6B2FB3), Colors.white),
  CorOpcao('Amarelo', Color(0xFFF4C531), AppColors.ink),
  CorOpcao('Azul Claro', Color.fromARGB(255, 4, 163, 255), AppColors.ink),
];

CorOpcao corPorNome(String nome) =>
    kCores.firstWhere((c) => c.nome == nome, orElse: () => kCores.first);

class Peca {
  const Peca({
    this.id,
    required this.categoria,
    required this.cor,
    required this.tecido,
    required this.estacoes,
    required this.ocasiao,
    required this.favorita,
    required this.adicionadaEm,
    this.fotoBase64,
  });

  final String? id;
  final String categoria;
  final String cor;
  final String tecido;
  final List<String> estacoes;
  final String ocasiao;
  final bool favorita;
  final String adicionadaEm;
  final String? fotoBase64;

  String get titulo => '$tecido ${cor.toLowerCase()}';

  factory Peca.fromMap(Map<String, dynamic> map) {
    return Peca(
      id: map['id'],
      categoria: map['categoria'] ?? 'Blusas',
      cor: map['cor'] ?? 'Bege',
      tecido: map['tecido'] ?? 'Tricô',
      estacoes: List<String>.from(map['estacoes'] ?? []),
      ocasiao: map['ocasiao'] ?? 'Casual',
      favorita: map['favorito'] ?? false,
      adicionadaEm: map['adicionadaEm'] ?? '12/06/2026',
      fotoBase64: map['fotoBase64'],
    );
  }

  Peca copyWith({
    String? categoria,
    String? cor,
    String? tecido,
    List<String>? estacoes,
    String? ocasiao,
    bool? favorita,
  }) => Peca(
    id: id,
    categoria: categoria ?? this.categoria,
    cor: cor ?? this.cor,
    tecido: tecido ?? this.tecido,
    estacoes: estacoes ?? this.estacoes,
    ocasiao: ocasiao ?? this.ocasiao,
    favorita: favorita ?? this.favorita,
    adicionadaEm: adicionadaEm,
    fotoBase64: fotoBase64,
  );

  Map<String, dynamic> toMap(String? novaFotoBase64) => {
    'id': id ?? DateTime.now().millisecondsSinceEpoch.toString(),
    'nome': titulo,
    'categoria': categoria,
    'cor': cor,
    'tecido': tecido,
    'estacoes': estacoes,
    'ocasiao': ocasiao,
    'favorito': favorita,
    'adicionadaEm': adicionadaEm,
    'fotoBase64': novaFotoBase64 ?? fotoBase64,
  };
}

class Informacoes extends StatefulWidget {
  const Informacoes({super.key, this.pecaExistente});

  final Peca? pecaExistente;

  @override
  State<Informacoes> createState() => _InformacoesState();
}

class _InformacoesState extends State<Informacoes> {
  Peca _peca = const Peca(
    categoria: 'Blusas',
    cor: 'Bege',
    tecido: 'Tricô',
    estacoes: ['Outono', 'Inverno'],
    ocasiao: 'Casual',
    favorita: true,
    adicionadaEm: '12/06/2026',
  );

  Uint8List? _imagemBytes;
  Peca? _draft;
  bool _removida = false;
  final _scroll = ScrollController();

  bool get _editing => _draft != null;
  Peca get _c => _draft ?? _peca;

  @override
  void initState() {
    super.initState();
    if (widget.pecaExistente != null) {
      _peca = widget.pecaExistente!;
      if (_peca.fotoBase64 != null && _peca.fotoBase64!.isNotEmpty) {
        _imagemBytes = base64Decode(_peca.fotoBase64!);
      }
    } else {
      _carregarFotoDoSharedPreferences();
    }
  }

  Future<void> _carregarFotoDoSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final String? fotoBase64 = prefs.getString('foto_peca_atual');

    if (fotoBase64 != null && fotoBase64.isNotEmpty && mounted) {
      setState(() {
        _imagemBytes = base64Decode(fotoBase64);
      });
    }
  }

  Uint8List _otimizarBytes(Uint8List bytesOriginais) {
    final decoded = img.decodeImage(bytesOriginais);
    if (decoded == null) return bytesOriginais;
    final resized = decoded.width > 500
        ? img.copyResize(decoded, width: 500)
        : decoded;
    return Uint8List.fromList(img.encodeJpg(resized, quality: 75));
  }

  Future<void> _selecionarFoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final rawBytes = await image.readAsBytes();
      final optimizedBytes = _otimizarBytes(rawBytes);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('foto_peca_atual', base64Encode(optimizedBytes));

      if (mounted) {
        setState(() {
          _imagemBytes = optimizedBytes;
        });
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // ── ações ──────────────────────────────────────────────────

  void _startEdit() {
    setState(
      () => _draft = _peca.copyWith(estacoes: List<String>.of(_peca.estacoes)),
    );
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _cancelEdit() => setState(() => _draft = null);

  Future<void> _saveEdit() async {
    setState(() {
      _peca = _draft!;
      _draft = null;
    });

    final prefs = await SharedPreferences.getInstance();
    final String? fotoAtual = _imagemBytes != null
        ? base64Encode(_imagemBytes!)
        : prefs.getString('foto_peca_atual');

    final List<String> listaSalva = List<String>.of(
      prefs.getStringList('lista_pecas_closet') ?? [],
    );

    final Map<String, dynamic> mapaAtualizado = _peca.toMap(fotoAtual);
    final int index = listaSalva.indexWhere(
      (item) => jsonDecode(item)['id'] == mapaAtualizado['id'],
    );

    if (index != -1) {
      listaSalva[index] = jsonEncode(mapaAtualizado);
    } else {
      listaSalva.add(jsonEncode(mapaAtualizado));
    }

    await prefs.setStringList('lista_pecas_closet', listaSalva);

    if (mounted) {
      setState(() {
        _peca = Peca.fromMap(mapaAtualizado);
      });
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.ink,
          margin: const EdgeInsets.fromLTRB(60, 0, 60, 110),
          shape: const StadiumBorder(),
          duration: const Duration(milliseconds: 2200),
          content: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_rounded, size: 18, color: Colors.yellow),
              const SizedBox(width: 8),
              Text(
                'Peça salva no guarda-roupas!',
                style: body(14, weight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
      );
  }

  Future _toggleFav() async {
    setState(() {
      if (_editing) {
        _draft = _draft!.copyWith(favorita: !_draft!.favorita);
      } else {
        _peca = _peca.copyWith(favorita: !_peca.favorita);
      }
    });
    if (!_editing && _peca.id != null) {
      final prefs = await SharedPreferences.getInstance();
      final List<String> listaSalva = List<String>.of(
        prefs.getStringList('lista_pecas_closet') ?? [],
      );
      final int index = listaSalva.indexWhere(
        (item) => jsonDecode(item)['id'] == _peca.id,
      );
      if (index != -1) {
        final String? fotoAtual = _imagemBytes != null
            ? base64Encode(_imagemBytes!)
            : _peca.fotoBase64;
        listaSalva[index] = jsonEncode(_peca.toMap(fotoAtual));
        await prefs.setStringList('lista_pecas_closet', listaSalva);
      }
    }
  }

  void _toggleSeason(String s) {
    final cur = List<String>.of(_draft!.estacoes);
    if (cur.contains(s)) {
      cur.remove(s);
    } else {
      cur.add(s);
      cur.sort((a, b) => kEstacoes.indexOf(a).compareTo(kEstacoes.indexOf(b)));
    }
    setState(() => _draft = _draft!.copyWith(estacoes: cur));
  }

  Future<void> _askDelete() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _DeleteSheet(titulo: _peca.titulo),
    );
    if (confirmed == true && mounted) {
      if (_peca.id != null) {
        final prefs = await SharedPreferences.getInstance();
        final List<String> listaSalva = List<String>.of(
          prefs.getStringList('lista_pecas_closet') ?? <String>[],
        );
        listaSalva.removeWhere((item) => jsonDecode(item)['id'] == _peca.id);
        await prefs.setStringList('lista_pecas_closet', listaSalva);
      }
      setState(() => _removida = true);
    }
  }

  Future _desfazerExclusao() async {
    if (_peca.id != null) {
      final prefs = await SharedPreferences.getInstance();
      final List<String> listaSalva = List<String>.of(
        prefs.getStringList('lista_pecas_closet') ?? [],
      );
      final String? fotoAtual = _imagemBytes != null
          ? base64Encode(_imagemBytes!)
          : _peca.fotoBase64;
      listaSalva.add(jsonEncode(_peca.toMap(fotoAtual)));
      await prefs.setStringList('lista_pecas_closet', listaSalva);
    }
    if (mounted) {
      setState(() => _removida = false);
    }
  }

  // ── build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_removida) {
      return Scaffold(
        body: _RemovedView(
          titulo: _peca.titulo,
          onUndo: _desfazerExclusao,
          onVoltar: () => Navigator.maybePop(context),
        ),
      );
    }
    final c = _c;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: _editing ? 'Editar peça' : 'Detalhes da peça',
              onBack: _editing
                  ? _cancelEdit
                  : () => Navigator.maybePop(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeroCard(
                      color: corPorNome(c.cor).color,
                      showHeart: !_editing,
                      favorita: c.favorita,
                      onHeart: _toggleFav,
                      imageBytes: _imagemBytes,
                      onTapImage: _selecionarFoto,
                    ),
                    _TitleBlock(categoria: c.categoria, titulo: c.titulo),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.03),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey(_editing),
                        child: _editing ? _buildEdit(c) : _buildView(c),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _ActionBar(
              editing: _editing,
              onDelete: _askDelete,
              onEdit: _startEdit,
              onCancel: _cancelEdit,
              onSave: _saveEdit,
            ),
          ],
        ),
      ),
    );
  }

  // ── modo visualização ──────────────────────────────────────
  Widget _buildView(Peca c) {
    final cor = corPorNome(c.cor);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.water_drop_outlined,
                    label: 'Cor',
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: cor.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0x2E000000),
                              width: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(c.cor, style: body(16, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.layers_outlined,
                    label: 'Tecido',
                    child: Text(
                      c.tecido,
                      style: body(16, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: _cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _IconBubble(Icons.wb_sunny_outlined),
                    const SizedBox(width: 8),
                    Text(
                      'Estação',
                      style: body(
                        12,
                        weight: FontWeight.w500,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in kEstacoes)
                      _SeasonTag(label: s, on: c.estacoes.contains(s)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.auto_awesome_outlined,
                    label: 'Ocasião',
                    child: Text(
                      c.ocasiao,
                      style: body(16, weight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InfoCard(
                    icon: Icons.calendar_today_outlined,
                    label: 'Adicionada em',
                    child: Text(
                      c.adicionadaEm,
                      style: body(16, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── modo edição ────────────────────────────────────────────
  Widget _buildEdit(Peca c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Categoria'),
          _ChipGroup(
            options: kCategorias,
            isSelected: (o) => c.categoria == o,
            onPick: (o) =>
                setState(() => _draft = _draft!.copyWith(categoria: o)),
          ),
          const SizedBox(height: 20),
          const _SectionTitle('Cor'),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 8.0;
              final w = (constraints.maxWidth - gap * 4) / 5;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final cor in kCores)
                    SizedBox(
                      width: w,
                      child: _Swatch(
                        cor: cor,
                        selected: c.cor == cor.nome,
                        onTap: () => setState(
                          () => _draft = _draft!.copyWith(cor: cor.nome),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const _SectionTitle('Tecido'),
          _ChipGroup(
            options: kTecidos,
            isSelected: (o) => c.tecido == o,
            onPick: (o) => setState(() => _draft = _draft!.copyWith(tecido: o)),
          ),
          const SizedBox(height: 20),
          const _SectionTitle('Estação', hint: 'Pode marcar mais de uma.'),
          _ChipGroup(
            options: kEstacoes,
            isSelected: (o) => c.estacoes.contains(o),
            onPick: _toggleSeason,
          ),
          const SizedBox(height: 20),
          const _SectionTitle('Ocasião'),
          _ChipGroup(
            options: kOcasioes,
            isSelected: (o) => c.ocasiao == o,
            onPick: (o) =>
                setState(() => _draft = _draft!.copyWith(ocasiao: o)),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
            decoration: _cardDecoration(),
            child: Row(
              children: [
                Icon(
                  c.favorita ? Icons.favorite : Icons.favorite_border,
                  size: 22,
                  color: AppColors.purple,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Favorita',
                    style: body(16, weight: FontWeight.w700),
                  ),
                ),
                Switch(
                  value: c.favorita,
                  onChanged: (_) => _toggleFav(),
                  thumbColor: const WidgetStatePropertyAll(Colors.white),
                  activeTrackColor: AppColors.purple,
                  inactiveTrackColor: AppColors.switchOff,
                  trackOutlineColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Peças de interface
// ─────────────────────────────────────────────────────────────
BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(18),
  border: Border.all(color: AppColors.border, width: 1.5),
);

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onBack});
  final String title;
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(
            width: 44,
            height: 44,
            child: Center(child: _LogoMark()),
          ),
          Text(title, style: display(20, letterSpacing: -0.2)),
          Semantics(
            button: true,
            label: 'Voltar',
            child: Material(
              color: AppColors.lilac,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
          bottomRight: Radius.circular(12),
          bottomLeft: Radius.circular(4),
        ),
      ),
      child: Image.asset('assets/icones/pCIcon.png', fit: BoxFit.contain),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.color,
    required this.showHeart,
    required this.favorita,
    required this.onHeart,
    this.imageBytes,
    this.onTapImage,
  });
  final Color color;
  final bool showHeart;
  final bool favorita;
  final VoidCallback onHeart;
  final Uint8List? imageBytes;
  final VoidCallback? onTapImage;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 232,
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: imageBytes != null ? Colors.grey : AppColors.lilac,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: InkWell(
              onTap: onTapImage,
              child: imageBytes != null && imageBytes!.isNotEmpty
                  ? Image.memory(
                      imageBytes!,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.purple,
                          ),
                        );
                      },
                    )
                  : const Center(
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        size: 40,
                        color: Colors.purple,
                      ),
                    ),
            ),
          ),
          if (showHeart)
            Positioned(
              top: 12,
              right: 12,
              child: Semantics(
                button: true,
                toggled: favorita,
                label: 'Favoritar peça',
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 0,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onHeart,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        favorita ? Icons.favorite : Icons.favorite_border,
                        size: 22,
                        color: AppColors.purple,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.categoria, required this.titulo});
  final String categoria;
  final String titulo;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(10, 5, 14, 5),
            decoration: const BoxDecoration(
              color: Colors.yellow,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(999),
                bottomLeft: Radius.circular(999),
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.bg,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  categoria.toUpperCase(),
                  style: body(12, weight: FontWeight.w700, letterSpacing: 1.08),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            titulo,
            style: display(
              32,
              weight: FontWeight.w800,
              letterSpacing: -0.8,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: AppColors.lilacSoft,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: AppColors.purple),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.child,
  });
  final IconData icon;
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconBubble(icon),
          const SizedBox(height: 6),
          Text(
            label,
            style: body(12, weight: FontWeight.w500, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _SeasonTag extends StatelessWidget {
  const _SeasonTag({required this.label, required this.on});
  final String label;
  final bool on;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: on ? AppColors.purple : AppColors.lilacOff,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style:
            body(
              13,
              weight: on ? FontWeight.w700 : FontWeight.w500,
              color: on ? Colors.white : const Color(0xFF7A6A96),
            ).copyWith(
              decoration: on ? TextDecoration.none : TextDecoration.lineThrough,
              decorationColor: const Color(0xFFC9B8E6),
            ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.hint});
  final String text;
  final String? hint;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: display(16, color: AppColors.purple)),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(hint!, style: body(13, color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({
    required this.options,
    required this.isSelected,
    required this.onPick,
  });
  final List<String> options;
  final bool Function(String) isSelected;
  final void Function(String) onPick;
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          _OptionChip(
            label: o,
            selected: isSelected(o),
            onTap: () => onPick(o),
          ),
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            decoration: BoxDecoration(
              color: selected ? AppColors.purple : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? AppColors.purple : AppColors.chipBorder,
                width: 1.5,
              ),
            ),
            child: Text(
              label,
              style: body(
                15,
                height: 1.2,
                weight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : AppColors.purple,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.cor,
    required this.selected,
    required this.onTap,
  });
  final CorOpcao cor;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: cor.nome,
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: selected ? AppColors.purple : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cor.color,
                  borderRadius: BorderRadius.circular(14),
                  border: selected
                      ? null
                      : Border.all(color: const Color(0x24000000), width: 1.5),
                ),
                child: selected
                    ? Icon(Icons.check_rounded, size: 20, color: cor.ink)
                    : null,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              cor.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: body(
                12,
                weight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.ink : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Barra de ações
// ─────────────────────────────────────────────────────────────
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.editing,
    required this.onDelete,
    required this.onEdit,
    required this.onCancel,
    required this.onSave,
  });
  final bool editing;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: editing
          ? Row(
              children: [
                _OutlineButton(
                  label: 'Cancelar',
                  color: AppColors.purple,
                  borderColor: AppColors.chipBorder,
                  onTap: onCancel,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _YellowButton(
                    label: 'Salvar no guarda-roupas',
                    icon: Icons.check_rounded,
                    onTap: onSave,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                _OutlineButton(
                  label: 'Excluir',
                  icon: Icons.delete_outline,
                  color: AppColors.wine,
                  borderColor: AppColors.wineBorder,
                  onTap: onDelete,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _YellowButton(
                    label: 'Editar peça',
                    icon: Icons.edit_outlined,
                    onTap: onEdit,
                  ),
                ),
              ],
            ),
    );
  }
}

class _YellowButton extends StatelessWidget {
  const _YellowButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.yellow,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: AppColors.yellowShadow, offset: Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: AppColors.ink),
                const SizedBox(width: 8),
                Text(label, style: body(17, weight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    required this.color,
    required this.borderColor,
    required this.onTap,
    this.icon,
  });
  final String label;
  final IconData? icon;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 52,
          padding: EdgeInsets.symmetric(horizontal: icon == null ? 22 : 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: body(16, weight: FontWeight.w700, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Confirmar exclusão e tela de peça removida
// ─────────────────────────────────────────────────────────────
class _DeleteSheet extends StatelessWidget {
  const _DeleteSheet({required this.titulo});
  final String titulo;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.chipBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Excluir esta peça?',
              style: display(24, weight: FontWeight.w800, letterSpacing: -0.5),
            ),
            const SizedBox(height: 6),
            Text(
              '$titulo vai sair do seu closet.',
              style: body(16, color: AppColors.body, height: 1.45),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _OutlineButton(
                    label: 'Manter',
                    color: AppColors.purple,
                    borderColor: AppColors.chipBorder,
                    onTap: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Material(
                    color: AppColors.wine,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.pop(context, true),
                      child: SizedBox(
                        height: 52,
                        child: Center(
                          child: Text(
                            'Excluir',
                            style: body(
                              16,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RemovedView extends StatelessWidget {
  const _RemovedView({
    required this.titulo,
    required this.onUndo,
    required this.onVoltar,
  });
  final String titulo;
  final VoidCallback onUndo;
  final VoidCallback onVoltar;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppColors.lilac)),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.checkroom_outlined,
                  size: 96,
                  color: AppColors.purple,
                ),
                const SizedBox(height: 12),
                Text(
                  'Peça removida',
                  style: display(
                    28,
                    weight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$titulo saiu do seu closet. Foi sem querer?',
                  textAlign: TextAlign.center,
                  style: body(16, color: AppColors.body, height: 1.45),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 200,
                  child: _YellowButton(
                    label: 'Desfazer',
                    icon: Icons.undo_rounded,
                    onTap: onUndo,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: onVoltar,
                  child: Text(
                    'Voltar ao guarda-roupa',
                    style: body(
                      15,
                      weight: FontWeight.w700,
                      color: AppColors.purple,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
