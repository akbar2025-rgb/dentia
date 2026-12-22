import 'package:flutter/material.dart';

import 'embed_model_web.dart';

const String kUrlSketchfabMouth =
    'https://sketchfab.com/models/fdbda2b6e59d4c75b77f8997b1f944cb/embed';

class SketchfabEmbed extends StatelessWidget {
  const SketchfabEmbed({super.key, required this.fallback});

  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return EmbedModelWeb(url: kUrlSketchfabMouth, fallback: fallback);
  }
}
