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
  vec2 p = uv;
  p.x *= aspect;

  vec2 m = uMouse;
  m.x *= aspect;

  float t = uTime * 0.6;

  // The mouse warps the plasma field — a soft attractor.
  float dm = distance(p, m);
  float warp = 0.6 / (dm + 0.35);

  float v = 0.0;
  v += sin((p.x + t) * 3.0);
  v += sin((p.y - t * 0.8) * 3.5);
  v += sin((p.x + p.y) * 2.5 + t);
  v += sin(dm * 8.0 - t * 3.0) * warp;
  v *= 0.25;

  float f = 0.5 + 0.5 * sin(v * 3.14159 + t);
  float g = 0.5 + 0.5 * cos(v * 2.0 - t * 0.5);

  // Click sends a ripple out from the click position.
  vec2 cp = uClickPos;
  cp.x *= aspect;
  float ripple = uClick * sin(distance(p, cp) * 22.0 - uTime * 8.0);
  f += ripple * 0.25;

  vec3 col = mix(uColorA, uColorB, clamp(f, 0.0, 1.0));
  col = mix(col, uColorC, clamp(g * 0.5, 0.0, 1.0));
  // Subtle glow under the cursor.
  col += uColorC * (0.07 / (dm * dm * 30.0 + 1.0));
  // Keep it dark and on-theme — mostly background.
  col = mix(uBg, col, 0.24);

  fragColor = vec4(col, 1.0);
}
