#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;
uniform vec2 uSize;
uniform float uTime;
out vec4 fragColor;

// Light concentrates on the boundaries between slowly drifting wave cells.
float caustic(vec2 p, float t) {
  vec2 cell = floor(p);
  vec2 local = fract(p);
  float first = 8.0, second = 8.0;
  for (int i = -1; i <= 1; ++i) {
    for (int j = -1; j <= 1; ++j) {
      vec2 n = vec2(float(i), float(j));
      vec2 phase = mat2(17.7, 8.2, 35.5, 22.4) * (cell + n);
      vec2 delta = n + 0.5 + 0.34 * sin(phase + t) - local;
      float d = dot(delta, delta);
      second = min(second, max(first, d));
      first = min(first, d);
    }
  }
  float gap = sqrt(second) - sqrt(first);
  return exp(-gap * 19.0) * (0.2 + 0.8 * smoothstep(0.1, 0.55, first));
}

void main() {

  vec2 p = FlutterFragCoord().xy / uSize.x;
  float t = uTime * 0.47;
  vec2 wave = sin(p.yx * 9.0 + t) + 0.42 * sin(p * 21.0 - t);
  vec2 q = p * vec2(4.1, 5.4) + wave * 0.27 + sin(28.0 * p.yx + t) * 0.06;
  float glint = caustic(q, t) + 0.52 * caustic(q * 1.23 + 4.7, -t);
  // Premultiplied light over the painted lake. Let the flowers show through.
  float alpha = min(0.36, glint * 0.26);
  fragColor = vec4(vec3(0.32, 0.93, 1.0) * alpha, alpha);
}
