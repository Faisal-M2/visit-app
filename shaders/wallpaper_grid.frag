#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uResolution;
uniform float uTime;
uniform vec2 uMouse;     // normalized 0..1
uniform float uClick;    // click intensity 0..1 (decays)
uniform vec2 uClickPos;  // normalized 0..1
uniform vec3 uColorA;
uniform vec3 uColorB;
uniform vec3 uColorC;
uniform vec3 uBg;

out vec4 fragColor;

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  float aspect = uResolution.x / uResolution.y;
  vec2 uv = fragCoord / uResolution;
  vec2 p = uv - 0.5;
  p.x *= aspect;

  float t = uTime;

  vec2 m = uMouse - 0.5;
  m.x *= aspect;

  // Bend space toward the cursor — a gravity well in the grid.
  vec2 dir = p - m;
  float d = length(dir) + 1e-4;
  vec2 q = p + normalize(dir) * (-0.12 / (d + 0.25));

  // Animated neon grid.
  vec2 gg = fract((q + vec2(0.0, t * 0.05)) * 9.0) - 0.5;
  float lx = smoothstep(0.5, 0.42, abs(gg.x));
  float ly = smoothstep(0.5, 0.42, abs(gg.y));
  float line = max(lx, ly);

  vec3 col = mix(uBg, uColorB, line * 0.8);

  // Glow at the cursor.
  col += uColorA * (0.25 / (d * d * 26.0 + 1.0));

  // Concentric pulse rings emanating from the cursor.
  float ring = sin(d * 26.0 - t * 4.0);
  col += uColorC * smoothstep(0.85, 1.0, ring) * 0.5;

  // Click shockwave.
  vec2 cp = (uClickPos - 0.5);
  cp.x *= aspect;
  float cd = distance(p, cp);
  col += uColorC * uClick * smoothstep(0.06, 0.0, abs(cd - (1.0 - uClick) * 0.6));

  fragColor = vec4(col, 1.0);
}
