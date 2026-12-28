#version 460 core
#include <flutter/runtime_effect.glsl>

// Flower-shaped light burst used when a stack blooms. Premultiplied, so its
// colour also reads on pale boards.

precision mediump float;

uniform vec2 uSize;
uniform float uProgress;
uniform vec3 uColor;
uniform float uSeed;

out vec4 fragColor;

void main() {
  vec2 p = (FlutterFragCoord().xy / uSize) * 2.0 - 1.0;
  float radius = length(p);
  float angle = atan(p.y, p.x);
  float t = clamp(uProgress, 0.0, 1.0);
  float ease = 1.0 - pow(1.0 - t, 3.0);

  float petals = 0.5 + 0.5 * cos(angle * 6.0 + uSeed + t * 1.6);
  float front = ease * (0.62 + 0.24 * petals);
  float ring = exp(-pow((radius - front) * 9.0, 2.0)) * (1.0 - t);
  float wave = exp(-pow((radius - ease * 0.94) * 22.0, 2.0)) * (1.0 - t) * 0.7;

  float rays = pow(0.5 + 0.5 * cos(angle * 12.0 - uSeed * 2.0 + t * 2.2), 7.0);
  rays *= exp(-radius * 2.6) * (1.0 - t) * smoothstep(0.0, 0.12, t);
  float core = exp(-radius * radius * (9.0 + t * 26.0)) * pow(1.0 - t, 2.0);

  float edge = 1.0 - smoothstep(0.82, 1.0, radius);
  float glow = clamp(core * 0.75 + rays * 0.8, 0.0, 1.0);
  float tint = clamp(ring * 0.55 + wave * 0.8, 0.0, 1.0);
  vec3 light = mix(uColor, vec3(1.0), 0.72) * glow;
  light += mix(uColor, vec3(1.0), 0.12) * tint * (1.0 - glow);
  float alpha = (glow + tint * (1.0 - glow)) * edge;
  fragColor = vec4(light * edge, alpha);
}
