// PJ's Cel Shader — independent FFL-aware cel-lighting fragment shader.
// Keeps the Mii Creator modulation modes while using crisp, hand-authored light bands.

precision highp float;

uniform int u_mode;
uniform int u_type;
uniform sampler2D s_texture;
uniform sampler2D s_overlay;
uniform sampler2D s_eyeShineTex;
uniform float u_eyeMir;
uniform vec3 u_lightDir;
uniform bool u_lightEnable;
uniform vec4 u_const1;
uniform vec4 u_const2;
uniform vec4 u_const3;
uniform vec4 u_const4;

uniform int u_useHairTip;
uniform bool u_hairTipFlip;
uniform vec3 u_hairTipColor;
uniform vec3 u_hairTipDir;
uniform float u_hairTipPos;
uniform vec2 u_eyeShineOrigin;
uniform vec2 u_eyeShinePos;

varying vec2 v_uv;
varying vec3 v_normal;
varying vec3 v_viewDir;
varying vec3 v_color;
varying vec3 v_modelPos;

vec4 readMiiColor() {
  if (u_mode == 0) {
    return u_const1;
  }
  if (u_mode == 1) {
    return texture2D(s_texture, v_uv);
  }
  if (u_mode == 2) {
    vec4 texel = texture2D(s_texture, v_uv);
    return vec4(
      texel.r * u_const1.rgb +
      texel.g * u_const2.rgb +
      texel.b * u_const3.rgb,
      u_const1.a * texel.a
    );
  }
  if (u_mode == 3) {
    vec4 texel = texture2D(s_texture, v_uv);
    return vec4(u_const1.rgb, u_const1.a * texel.r);
  }
  if (u_mode == 4) {
    vec4 texel = texture2D(s_texture, v_uv);
    return vec4(texel.g * u_const1.rgb, u_const1.a * texel.r);
  }
  if (u_mode == 5) {
    vec4 texel = texture2D(s_texture, v_uv);
    return vec4(texel.r * u_const1.rgb, u_const1.a);
  }
  if (u_mode == 6) {
    vec4 texel = texture2D(s_texture, v_uv);
    vec3 layered = texel.r * u_const1.rgb +
                   texel.g * u_const2.rgb +
                   texel.b * u_const3.rgb;
    return vec4(mix(u_const4.rgb, layered, texel.a), 1.0);
  }
  if (u_mode == 7) {
    vec4 texel = texture2D(s_texture, v_uv);
    vec4 overlay = texture2D(s_overlay, v_uv);
    vec3 layered = texel.r * u_const1.rgb +
                   texel.g * u_const2.rgb +
                   texel.b * u_const3.rgb;
    vec3 outfit = mix(u_const4.rgb, layered, texel.a);
    return vec4(mix(outfit, overlay.rgb, overlay.a), 1.0);
  }
  return u_const1;
}

void main() {
  vec4 base = readMiiColor();

  if (base.a < 0.1) discard;

  // Preserve the Mii hair-tip colour feature.
  if (u_type == 4 && u_useHairTip == 1) {
    vec3 direction = normalize(u_hairTipDir);
    if (u_hairTipFlip) direction.x *= -1.0;
    float gradient = clamp(
      dot(v_modelPos, direction) / max(u_hairTipPos, 0.001),
      0.0,
      1.0
    );
    vec3 middle = mix(u_hairTipColor, base.rgb, 0.5);
    base.rgb = gradient < 0.5
      ? mix(u_hairTipColor, middle, gradient * 2.0)
      : mix(middle, base.rgb, (gradient - 0.5) * 2.0);
  }

  // Keep the eye-shine overlay supported for the eye mesh.
  if (u_type == 20) {
    vec2 shineUV = (v_uv - u_eyeShineOrigin) / 0.25 + 0.5;
    shineUV.x = (shineUV.x - 0.5) * u_eyeMir + 0.5;
    shineUV -= u_eyeShinePos;
    vec4 shine = texture2D(s_eyeShineTex, shineUV);
    float inside = step(0.0, shineUV.x) * step(0.0, shineUV.y) *
                   step(shineUV.x, 1.0) * step(shineUV.y, 1.0);
    base.rgb = mix(base.rgb, vec3(1.0), shine.r * inside);
  }

  if (!u_lightEnable) {
    gl_FragColor = base;
    return;
  }

  vec3 N = normalize(v_normal);
  vec3 V = normalize(v_viewDir);
  vec3 L = normalize(u_lightDir);

  // Three deliberately distinct lighting levels: shadow, midtone, highlight.
  float diffuse = max(dot(N, L), 0.0);
  float bands = diffuse < 0.38 ? 0.62 : (diffuse < 0.72 ? 0.84 : 1.0);

  // A small ambient floor prevents dark materials from disappearing.
  float ambient = 0.16;
  vec3 shaded = base.rgb * (ambient + bands * 0.84);

  // Soft, restrained rim light keeps the rounded Mii silhouette readable.
  float fresnel = pow(1.0 - max(dot(N, V), 0.0), 3.0);
  shaded += base.rgb * fresnel * 0.12;

  // Small toy-like highlight, kept separate from the three cel bands.
  vec3 H = normalize(L + V);
  float highlight = pow(max(dot(N, H), 0.0), 40.0);
  shaded += vec3(1.0, 0.98, 0.94) * highlight * 0.10;

  // Hair keeps its characteristic darker underside.
  if (u_type == 4) {
    shaded *= mix(1.0, 0.78, clamp(v_color.r, 0.0, 1.0));
  }

  gl_FragColor = vec4(clamp(shaded, 0.0, 1.0), base.a);
}
