import 'dart:math' as math;

enum HexDirection {
  east(1, 0),
  northEast(1, -1),
  northWest(0, -1),
  west(-1, 0),
  southWest(-1, 1),
  southEast(0, 1);

  const HexDirection(this.dq, this.dr);
  final int dq;
  final int dr;
}

class HexCoordinate implements Comparable<HexCoordinate> {
  const HexCoordinate(this.q, this.r);

  final int q;
  final int r;
  int get s => -q - r;

  HexCoordinate neighbor(HexDirection direction) =>
      HexCoordinate(q + direction.dq, r + direction.dr);

  List<HexCoordinate> get neighbors =>
      HexDirection.values.map(neighbor).toList(growable: false);

  int distanceTo(HexCoordinate other) =>
      ((q - other.q).abs() + (r - other.r).abs() + (s - other.s).abs()) ~/ 2;

  math.Point<double> toPoint(double radius) =>
      math.Point<double>(radius * math.sqrt(3) * (q + r / 2), radius * 1.5 * r);

  factory HexCoordinate.fromJson(List<dynamic> value) =>
      HexCoordinate(value[0] as int, value[1] as int);

  List<int> toJson() => [q, r];

  @override
  int compareTo(HexCoordinate other) {
    final byR = r.compareTo(other.r);
    return byR != 0 ? byR : q.compareTo(other.q);
  }

  @override
  bool operator ==(Object other) =>
      other is HexCoordinate && q == other.q && r == other.r;

  @override
  int get hashCode => Object.hash(q, r);

  @override
  String toString() => '($q,$r)';
}
