import 'dart:math' as math;

/// A small immutable 3D vector. World space is right-handed with Y up.
class V3 {
  const V3(this.x, this.y, this.z);

  static const zero = V3(0, 0, 0);
  static const up = V3(0, 1, 0);

  final double x;
  final double y;
  final double z;

  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double s) => V3(x * s, y * s, z * s);

  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  V3 get normalized {
    final l = length;
    return l < 1e-9 ? up : this * (1 / l);
  }
}

/// A rotation stored as its three rotated axes.
class Basis3 {
  const Basis3(this.x, this.y, this.z);

  static const identity = Basis3(V3(1, 0, 0), V3(0, 1, 0), V3(0, 0, 1));

  /// Turns the local Z axis to world up, so a tile lies flat.
  static const flat = Basis3(V3(1, 0, 0), V3(0, 0, -1), V3(0, 1, 0));

  factory Basis3.axisAngle(V3 axis, double angle) {
    final a = axis.normalized;
    final c = math.cos(angle);
    final s = math.sin(angle);
    V3 turn(V3 v) => v * c + a.cross(v) * s + a * (a.dot(v) * (1 - c));
    return Basis3(turn(identity.x), turn(identity.y), turn(identity.z));
  }

  factory Basis3.yaw(double angle) => Basis3.axisAngle(V3.up, angle);

  final V3 x;
  final V3 y;
  final V3 z;

  V3 apply(V3 v) => x * v.x + y * v.y + z * v.z;

  /// Applies [local] first, then this rotation.
  Basis3 multiply(Basis3 local) =>
      Basis3(apply(local.x), apply(local.y), apply(local.z));
}
