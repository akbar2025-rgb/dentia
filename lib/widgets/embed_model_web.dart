import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'dalam_test.dart';

class EmbedModelWeb extends StatefulWidget {
  const EmbedModelWeb({super.key, required this.url, required this.fallback});

  final String url;
  final Widget fallback;

  @override
  State<EmbedModelWeb> createState() => _EmbedModelWebState();
}

class _EmbedModelWebState extends State<EmbedModelWeb> {
  WebViewController? _controller;
  bool _gagal = false;
  bool _selesai = false;

  void _muat() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) async {
            var tantangan = false;
            try {
              final judul = await _controller!.runJavaScriptReturningResult(
                'document.title',
              );
              tantangan = judul.toString().contains('moment');
            } catch (_) {
              tantangan = false;
            }
            if (mounted) {
              setState(() {
                _selesai = true;
                if (tantangan) _gagal = true;
              });
            }
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? false) {
              if (mounted) setState(() => _gagal = true);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  void _cobaLagi() {
    if (dalamTest) return;
    setState(() {
      _gagal = false;
      _selesai = false;
    });
    _muat();
  }

  @override
  void initState() {
    super.initState();
    if (dalamTest) {
      _gagal = true;
      return;
    }
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_gagal || controller == null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          widget.fallback,
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Material(
              elevation: 2,
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wifi_off,
                      size: 18,
                      color: Color(0xFF8A3B34),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Model 3D tidak termuat. Periksa koneksi internet '
                        'Anda, lalu coba lagi.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    TextButton(
                      onPressed: _cobaLagi,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: controller),
        if (!_selesai)
          const ColoredBox(
            color: Color(0xFFF5F8FA),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
