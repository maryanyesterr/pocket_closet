import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'informacoes.dart';

class TirarFoto extends StatefulWidget {
  final bool iniciarAutomaticamente;

  const TirarFoto({super.key, this.iniciarAutomaticamente = false});

  @override
  State<TirarFoto> createState() => _TirarFotoState();
}

class _TirarFotoState extends State<TirarFoto> {
  final ImagePicker _picker = ImagePicker();
  bool _isProcessando = false;

  @override
  void initState() {
    super.initState();
    if (widget.iniciarAutomaticamente) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _capturarImagem(ImageSource.camera);
      });
    }
  }

  /// Comprime e redimensiona a imagem para ~30-50KB, evitando travamentos no navegador
  String _otimizarImagemParaBase64(Uint8List bytesOriginais) {
    final decoded = img.decodeImage(bytesOriginais);
    if (decoded == null) return base64Encode(bytesOriginais);

    final resized = decoded.width > 500
        ? img.copyResize(decoded, width: 500)
        : decoded;

    final compressedJpg = img.encodeJpg(resized, quality: 75);
    return base64Encode(compressedJpg);
  }

  Future<void> _capturarImagem(ImageSource origem) async {
    if (_isProcessando) return;
    setState(() => _isProcessando = true);

    try {
      final XFile? foto = await _picker.pickImage(source: origem);

      if (foto == null) {
        if (mounted) setState(() => _isProcessando = false);
        return;
      }

      final Uint8List bytes = await foto.readAsBytes();
      final String fotoBase64 = _otimizarImagemParaBase64(bytes);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('foto_peca_atual', fotoBase64);

      if (!mounted) return;
      setState(() => _isProcessando = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Informacoes()),
      );
    } catch (e) {
      debugPrint("Erro ao capturar imagem: $e");
      if (mounted) {
        setState(() => _isProcessando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool temaEscuro = Theme.of(context).brightness == Brightness.dark;
    const Color roxoPrincipal = Color(0xFF4A1A94);
    const Color dourado = Color(0xFFF7CF43);
    final Color corTitulo =
        temaEscuro ? Colors.white : const Color(0xFF2D005C);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Adicionar Foto da Peça',
          style: TextStyle(
            fontFamily: 'AbrilFatface',
            fontSize: 21,
            color: corTitulo,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: _isProcessando
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: roxoPrincipal),
                  SizedBox(height: 16),
                  Text('Processando imagem...'),
                ],
              )
            : Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: temaEscuro
                            ? const Color(0xFF1F1A2C)
                            : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: dourado, width: 2),
                      ),
                      child: Icon(
                        Icons.checkroom_rounded,
                        size: 72,
                        color: temaEscuro ? dourado : roxoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Como deseja adicionar a peça?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'AbrilFatface',
                        fontSize: 22,
                        color: corTitulo,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tire uma foto agora ou escolha uma imagem da sua galeria.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: temaEscuro ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () => _capturarImagem(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt, color: dourado),
                        label: const Text('Tirar Foto com a Câmera'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => _capturarImagem(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Escolher da Galeria / Arquivos'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
