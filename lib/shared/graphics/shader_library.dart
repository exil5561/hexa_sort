import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Fragment programs shared by the whole game.
///
/// Every caller must work without them: a device that cannot load a shader
/// falls back to plain gradients instead of losing the screen.
abstract final class ShaderLibrary {
  static ui.FragmentProgram? _sky;
  static ui.FragmentProgram? _pond;
  static ui.FragmentProgram? _burst;
  static Future<void>? _loading;

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    _sky = await _program('shaders/living_sky.frag');
    _pond = await _program('shaders/pond.frag');
    _burst = await _program('shaders/bloom_burst.frag');
  }

  static Future<ui.FragmentProgram?> _program(String asset) async {
    try {
      return await ui.FragmentProgram.fromAsset(asset);
    } on Object catch (error) {
      debugPrint('Shader $asset unavailable, using fallback: $error');
      return null;
    }
  }

  static ui.FragmentShader? sky() => _sky?.fragmentShader();
  static ui.FragmentShader? pond() => _pond?.fragmentShader();
  static ui.FragmentShader? burst() => _burst?.fragmentShader();
}
