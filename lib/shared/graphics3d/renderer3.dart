import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'material_atlas.dart';
import 'math3.dart';
import 'mesh3.dart';

/// A perspective camera looking from [eye] to [target].
class Camera3 {
  Camera3({
    required this.eye,
    required this.target,
    required this.focal,
    required this.center,
  }) {
    forward = (target - eye).normalized;
    right = forward.cross(V3.up).normalized;
    up = right.cross(forward);
  }

  final V3 eye;
  final V3 target;

  /// Pixels covered by one unit at a distance of one unit.
  final double focal;

  /// Screen position of [target].
  final ui.Offset center;

  late final V3 forward;
  late final V3 right;
  late final V3 up;

  /// Axes of a surface that always faces the viewer.
  Basis3 get facing => Basis3(right, up, forward * -1);

  double depthOf(V3 point) => (point - eye).dot(forward);

  ui.Offset project(V3 point) {
    final d = point - eye;
    final z = math.max(.01, d.dot(forward));
    return ui.Offset(
      center.dx + d.dot(right) * focal / z,
      center.dy - d.dot(up) * focal / z,
    );
  }

  double scaleAt(V3 point) => focal / math.max(.01, depthOf(point));
}

class _Item {
  _Item(
    this.mesh,
    this.material,
    this.sprite,
    this.position,
    this.basis,
    this.scale,
    this.tint,
    this.depth,
    this.order,
  );

  final Mesh3? mesh;
  final Material3? material;
  final ui.Rect? sprite;
  final V3 position;
  final Basis3 basis;
  final V3 scale;
  final int tint;
  final double depth;
  final int order;
}

/// Draws convex meshes back to front as textured triangles.
///
/// Everything runs on the plain Flutter canvas, so it needs no experimental
/// graphics API and behaves the same on every device.
class Renderer3 {
  Renderer3(this.atlas);

  final MaterialAtlas atlas;
  final List<_Item> _items = [];
  late Camera3 camera;
  bool _upright = false;

  /// Added to the depth of everything queued next. Large steps put whole
  /// models into layers; a higher layer is drawn earlier.
  double layer = 0;

  double _sortDepth(V3 point) =>
      camera.depthOf(_upright ? V3(point.x, camera.target.y, point.z) : point);

  static const _capacity = 65535;
  final Float32List _positions = Float32List(_capacity * 2);
  final Float32List _textures = Float32List(_capacity * 2);
  final Int32List _colors = Int32List(_capacity);
  Uint16List _indices = Uint16List(1 << 17);
  int _vertexCount = 0;
  int _indexCount = 0;

  /// Triangles drawn by the last [render].
  int triangles = 0;

  late final ui.Paint _paint = ui.Paint()
    ..filterQuality = ui.FilterQuality.low
    ..shader = ui.ImageShader(
      atlas.image,
      ui.TileMode.clamp,
      ui.TileMode.clamp,
      Float64List.fromList([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]),
      filterQuality: ui.FilterQuality.low,
    );

  /// Starts a frame. With [upright] set, height is ignored when sorting, which
  /// suits scenes where things stand around a tall centre.
  void begin(Camera3 camera, {bool upright = false}) {
    this.camera = camera;
    _upright = upright;
    layer = 0;
    _items.clear();
  }

  /// Queues a mesh. A larger [bias] draws it earlier, behind its neighbours.
  void mesh(
    Mesh3 mesh,
    Material3 material,
    V3 position, {
    Basis3 basis = Basis3.identity,
    V3 scale = const V3(1, 1, 1),
    int tint = 0xFFFFFFFF,
    double bias = 0,
  }) {
    final depth = camera.depthOf(position);
    if (depth < .5) return;
    final size = math.max(
      scale.x.abs(),
      math.max(scale.y.abs(), scale.z.abs()),
    );
    _items.add(
      _Item(
        mesh.forRadius(size * camera.focal / depth),
        material,
        null,
        position,
        basis,
        scale,
        tint,
        _sortDepth(position) + bias + layer,
        _items.length,
      ),
    );
  }

  /// Queues a flat picture from the atlas in the local XY plane.
  void sprite(
    ui.Rect source,
    V3 position,
    double width,
    double height, {
    required Basis3 basis,
    int tint = 0xFFFFFFFF,
    double bias = 0,
    V3? sortWith,
  }) {
    final depth = camera.depthOf(position);
    if (depth < .5) return;
    _items.add(
      _Item(
        null,
        null,
        source,
        position,
        basis,
        V3(width / 2, height / 2, 1),
        tint,
        _sortDepth(sortWith ?? position) + bias + layer,
        _items.length,
      ),
    );
  }

  void render(ui.Canvas canvas) {
    _items.sort((a, b) {
      final byDepth = b.depth.compareTo(a.depth);
      return byDepth != 0 ? byDepth : a.order.compareTo(b.order);
    });
    triangles = 0;
    for (final item in _items) {
      final mesh = item.mesh;
      final needed = mesh?.vertexCount ?? 4;
      if (_vertexCount + needed > _capacity) _flush(canvas);
      if (mesh == null) {
        _emitSprite(item);
      } else {
        _emitMesh(item, mesh);
      }
    }
    _flush(canvas);
  }

  void _emitMesh(_Item item, Mesh3 mesh) {
    final c = camera;
    final b = item.basis;
    final s = item.scale;
    final offset = item.position - c.eye;
    final tx = offset.dot(c.right);
    final ty = offset.dot(c.up);
    final tz = offset.dot(c.forward);
    // Rotation into camera space, one row per camera axis.
    final r00 = b.x.dot(c.right), r01 = b.y.dot(c.right);
    final r02 = b.z.dot(c.right), r10 = b.x.dot(c.up);
    final r11 = b.y.dot(c.up), r12 = b.z.dot(c.up);
    final r20 = b.x.dot(c.forward), r21 = b.y.dot(c.forward);
    final r22 = b.z.dot(c.forward);
    final uniform = s.x == s.y && s.y == s.z;
    final ix = uniform ? 1.0 : 1 / s.x;
    final iy = uniform ? 1.0 : 1 / s.y;
    final iz = uniform ? 1.0 : 1 / s.z;

    final positions = mesh.positions;
    final normals = mesh.normals;
    final occlusion = mesh.occlusion;
    final count = mesh.vertexCount;
    final base = _vertexCount;
    final focal = c.focal;
    final cx = c.center.dx;
    final cy = c.center.dy;
    final sphere = MaterialAtlas.center(item.material!);
    final alpha = item.tint & 0xFF000000;
    final red = item.tint >> 16 & 255;
    final green = item.tint >> 8 & 255;
    final blue = item.tint & 255;

    for (var i = 0, k = 0; i < count; i++, k += 3) {
      final x = positions[k] * s.x;
      final y = positions[k + 1] * s.y;
      final z = positions[k + 2] * s.z;
      final vx = r00 * x + r01 * y + r02 * z + tx;
      final vy = r10 * x + r11 * y + r12 * z + ty;
      var vz = r20 * x + r21 * y + r22 * z + tz;
      if (vz < .1) vz = .1;
      final inverse = 1 / vz;
      final o = (base + i) * 2;
      _positions[o] = cx + vx * focal * inverse;
      _positions[o + 1] = cy - vy * focal * inverse;

      final lx = normals[k] * ix;
      final ly = normals[k + 1] * iy;
      final lz = normals[k + 2] * iz;
      var nx = r00 * lx + r01 * ly + r02 * lz;
      var ny = r10 * lx + r11 * ly + r12 * lz;
      var nz = r20 * lx + r21 * ly + r22 * lz;
      if (!uniform) {
        final n = 1 / math.sqrt(nx * nx + ny * ny + nz * nz + 1e-12);
        nx *= n;
        ny *= n;
        nz *= n;
      }
      // Tilt towards the view ray, so flat faces still catch a gradient.
      nx -= nz * vx * inverse;
      ny -= nz * vy * inverse;
      final length = nx * nx + ny * ny;
      if (length > .98) {
        final n = math.sqrt(.98 / length);
        nx *= n;
        ny *= n;
      }
      _textures[o] = sphere.x + nx * MaterialAtlas.sphereRadius;
      _textures[o + 1] = sphere.y - ny * MaterialAtlas.sphereRadius;

      // Occluded areas turn violet rather than grey.
      final ao = occlusion[i];
      final warm = (red * ao).toInt();
      final cool = (blue * (ao + (1 - ao) * .35)).toInt();
      _colors[base + i] = alpha | warm << 16 | (green * ao).toInt() << 8 | cool;
    }

    final indices = mesh.indices;
    _reserve(indices.length);
    var write = _indexCount;
    for (var i = 0; i < indices.length; i += 3) {
      final a = base + indices[i];
      final b = base + indices[i + 1];
      final c = base + indices[i + 2];
      final ax = _positions[a * 2];
      final ay = _positions[a * 2 + 1];
      final area =
          (_positions[b * 2] - ax) * (_positions[c * 2 + 1] - ay) -
          (_positions[c * 2] - ax) * (_positions[b * 2 + 1] - ay);
      if (area >= 0) continue;
      _indices[write++] = a;
      _indices[write++] = b;
      _indices[write++] = c;
    }
    _indexCount = write;
    _vertexCount += count;
  }

  void _emitSprite(_Item item) {
    final source = item.sprite!;
    final base = _vertexCount;
    const corners = [(-1.0, 1.0), (1.0, 1.0), (1.0, -1.0), (-1.0, -1.0)];
    for (var i = 0; i < 4; i++) {
      final (x, y) = corners[i];
      final point = camera.project(
        item.position +
            item.basis.x * (x * item.scale.x) +
            item.basis.y * (y * item.scale.y),
      );
      _positions[(base + i) * 2] = point.dx;
      _positions[(base + i) * 2 + 1] = point.dy;
      _textures[(base + i) * 2] = x < 0 ? source.left : source.right;
      _textures[(base + i) * 2 + 1] = y > 0 ? source.top : source.bottom;
      _colors[base + i] = item.tint;
    }
    _reserve(6);
    for (final i in const [0, 1, 2, 0, 2, 3]) {
      _indices[_indexCount++] = base + i;
    }
    _vertexCount += 4;
  }

  void _reserve(int extra) {
    if (_indexCount + extra <= _indices.length) return;
    _indices = Uint16List(math.max(_indices.length * 2, _indexCount + extra))
      ..setRange(0, _indexCount, _indices);
  }

  void _flush(ui.Canvas canvas) {
    if (_indexCount > 0) {
      final vertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        Float32List.sublistView(_positions, 0, _vertexCount * 2),
        textureCoordinates: Float32List.sublistView(
          _textures,
          0,
          _vertexCount * 2,
        ),
        colors: Int32List.sublistView(_colors, 0, _vertexCount),
        indices: Uint16List.sublistView(_indices, 0, _indexCount),
      );
      canvas.drawVertices(vertices, ui.BlendMode.modulate, _paint);
      vertices.dispose();
      triangles += _indexCount ~/ 3;
    }
    _vertexCount = 0;
    _indexCount = 0;
  }
}
