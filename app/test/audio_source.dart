import 'dart:io';

import 'package:lisany/data/audio_packs/pack_plan.dart';

/// Səs faylının repodakı yeri: app-ın içində (`assets/audio/…`, Kitab 1) və ya endirilən
/// paketdə (`audio_packs/…`, Kitab 2–4). Heç birində yoxdursa null.
File? audioSource(String asset) {
  final rel = packRelative(asset)!;
  for (final path in [asset, '$audioPackSourceDir/$rel']) {
    final f = File(path);
    if (f.existsSync()) return f;
  }
  return null;
}
