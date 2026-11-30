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

    // Redimensiona mantendo a proporção (largura máxima de 500px)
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
        // Usuário cancelou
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
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6EE),
      appBar: AppBar(
        title: const Text('Adicionar Foto da Peça'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: _isProcessando
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.purple),
                  SizedBox(height: 16),
                  Text('Processando imagem...'),
                ],
              )
            : Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.checkroom_rounded,
                      size: 80,
                      color: Colors.purple,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Como deseja adicionar a peça?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => _capturarImagem(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Tirar Foto com a Câmera'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () => _capturarImagem(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Escolher da Galeria / Arquivos'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.purple,
                          side: const BorderSide(color: Colors.purple),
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
