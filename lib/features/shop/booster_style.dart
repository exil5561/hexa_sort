import 'package:flutter/material.dart';

import '../gameplay/services/game_session_controller.dart';

extension BoosterStyle on BoosterType {
  IconData get icon => switch (this) {
    BoosterType.hammer => Icons.gavel_rounded,
    BoosterType.shuffle => Icons.cyclone_rounded,
    BoosterType.brush => Icons.brush_rounded,
  };

  Color get color => switch (this) {
    BoosterType.hammer => const Color(0xFFFF8A4C),
    BoosterType.shuffle => const Color(0xFF38BEDC),
    BoosterType.brush => const Color(0xFFAA6FF0),
  };
}
