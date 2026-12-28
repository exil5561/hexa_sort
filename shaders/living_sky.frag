#version 460 core
#include <flutter/runtime_effect.glsl>

// Living sky: painted gradient, drifting volumetric clouds, sun shafts and a
// soft horizon glow. Rendered at a fraction of the screen resolution.

// The pixel-space dither hash can exceed the half-float limit at row 190.
precision highp float;

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uTop;
uniform vec3 uMiddle;
uniform vec3 uBottom;
uniform vec3 uHaze;
uniform vec2 uSun;
uniform float uGloom;

out vec4 fragColor;

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 345.45));
  p += dot(p, p + 34.345);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
  float value = 0.0;
  float amplitude = 0.5;
  for (int i = 0; i < 4; i++) {
    value += amplitude * noise(p);
    p = p * 2.03 + vec2(17.1, 9.2);
    amplitude *= 0.5;
  }
  return value;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float aspect = uSize.y / uSize.x;
  vec2 p = vec2(uv.x, uv.y * aspect);
  vec2 sun = vec2(uSun.x, uSun.y * aspect);

  vec3 color = mix(uTop, uMiddle, smoothstep(0.0, 0.55, uv.y));
  color = mix(color, uBottom, smoothstep(0.5, 1.0, uv.y));

  // Sun disc and shafts.
  vec2 toSun = p - sun;
  float distanceToSun = length(toSun);
  // Sampling noise on the direction itself keeps the shafts free of a seam.
  vec2 direction = toSun / max(distanceToSun, 0.001);
  float shafts = noise(direction * 2.6 + vec2(uTime * 0.05, 7.0)) * 0.65 +
                 noise(direction * 5.2 + vec2(3.0, uTime * 0.07)) * 0.35;
  float falloff = exp(-distanceToSun * 1.5);
  float disc = exp(-distanceToSun * distanceToSun * 38.0);
  float beam = smoothstep(0.35, 0.85, shafts) * falloff *
               smoothstep(0.02, 0.42, distanceToSun);
  vec3 light = uHaze * clamp(falloff * 0.26 + beam * 0.30 + disc * 0.75, 0.0, 1.0);
  // Screen blending brightens without burning the sky out.
  color = 1.0 - (1.0 - color) * (1.0 - light);

  // Two cloud decks lit from the sun side.
  vec2 drift = vec2(uTime * 0.012, 0.0);
  float far = fbm(p * vec2(1.7, 3.4) + drift);
  float near = fbm(p * vec2(1.1, 2.6) + drift * 2.0 + vec2(5.0, 1.0));
  float lit = fbm(p * vec2(1.1, 2.6) + drift * 2.0 + vec2(5.0, 1.0) +
                  normalize(toSun + 0.001) * 0.09);
  float band = smoothstep(0.02, 0.3, uv.y) * (1.0 - smoothstep(0.62, 1.0, uv.y));
  float farMask = smoothstep(0.46, 0.70, far) * band;
  float nearMask = smoothstep(0.47, 0.68, near) * band;
  vec3 cloudLight = mix(vec3(1.0), uHaze, 0.35);
  vec3 cloudShade = mix(uMiddle, uBottom, 0.6);
  color = mix(color, mix(cloudShade, cloudLight, 0.75), farMask * 0.55);
  color = mix(color,
              mix(cloudShade, cloudLight, clamp(0.62 + (near - lit) * 2.6, 0.0, 1.0)),
              nearMask * 0.82);

  // The Gloom drains colour and rolls in from the top.
  float grey = dot(color, vec3(0.299, 0.587, 0.114));
  vec3 drained = mix(vec3(grey), vec3(0.24, 0.17, 0.42), 0.55);
  float roll = clamp(uGloom * (1.25 - uv.y * 0.6 + (near - 0.5) * 0.9), 0.0, 1.0);
  color = mix(color, drained, roll);

  // Dither hides banding in the long gradient.
  color += (hash(FlutterFragCoord().xy + fract(uTime)) - 0.5) / 160.0;
  fragColor = vec4(clamp(color, 0.0, 1.0), 1.0);
}
