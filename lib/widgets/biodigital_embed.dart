import 'package:flutter/material.dart';

import 'embed_model_web.dart';

const String kUrlBiodigitalGigi =
    'https://human.biodigital.com/widget/?be=2W7q'
    '&background.colors=255,255,255,1,51,64,77,1'
    '&ui-info=true&ui-fullscreen=true'
    '&ui-center=false&ui-dissect=true&ui-zoom=true&ui-help=true'
    '&ui-tools-display=primary';

class BiodigitalEmbed extends StatelessWidget {
  const BiodigitalEmbed({
    super.key,
    required this.fallback,
    this.url = kUrlBiodigitalGigi,
  });

  final Widget fallback;
  final String url;

  @override
  Widget build(BuildContext context) {
    return EmbedModelWeb(url: url, fallback: fallback);
  }
}
