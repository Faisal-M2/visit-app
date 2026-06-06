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

  float t = uTime;

  vec2 m = uMouse;
  m.x *= aspect;

  // Glowing metaball-style orbs; the first one is the cursor.
  vec3 acc = vec3(0.0);
  for (int i = 0; i < 5; i++) {
    float fi = float(i);
    vec2 c;
    if (i == 0) {
      c = m;
    } else {
      c = vec2(
        aspect * (0.5 + 0.38 * sin(t * 0.5 + fi * 1.9)),
        0.5 + 0.34 * cos(t * 0.43 + fi * 2.3)
      );
    }
    float r = distance(p, c);
    float gg = 0.025 / (r * r + 0.004);
    vec3 oc = (i == 0) ? uColorB : (mod(fi, 2.0) < 1.0 ? uColorA : uColorC);
    acc += oc * gg;
  }

  vec3 col = uBg + acc * 0.06;

  // Click flash.
  vec2 cp = uClickPos;
  cp.x *= aspect;
  col += uColorC * uClick * smoothstep(0.45, 0.0, distance(p, cp));

  fragColor = vec4(col, 1.0);
}
