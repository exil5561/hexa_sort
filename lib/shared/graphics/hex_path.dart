import 'dart:math' as math;
import 'dart:ui';

/// Vertical squash that gives the board its tilted, table-top perspective.
const boardTilt = .86;

/// Pointy-top hexagon with rounded corners, centred on the origin.
Path roundedHex(double radius, {double tilt = boardTilt, double corner = .2}) {
  final points = [
    for (var index = 0; index < 6; index++)
      Offset(
        math.cos(-math.pi / 2 + index * math.pi / 3) * radius,
        math.sin(-math.pi / 2 + index * math.pi / 3) * radius * tilt,
      ),
  ];
  final path = Path();
  for (var index = 0; index < 6; index++) {
    final previous = points[(index + 5) % 6];
    final current = points[index];
    final next = points[(index + 1) % 6];
    final enter = Offset.lerp(current, previous, corner)!;
    final leave = Offset.lerp(current, next, corner)!;
    if (index == 0) {
      path.moveTo(enter.dx, enter.dy);
    } else {
      path.lineTo(enter.dx, enter.dy);
    }
    path.quadraticBezierTo(current.dx, current.dy, leave.dx, leave.dy);
  }
  return path..close();
}
