// Denpa Men-inspired soft, colourful diffuse lighting.
// FFL modulation modes, alpha, and hair-tip colouring are retained.
precision highp int;
precision highp float;

varying vec3 v_modelPos;
varying vec3 v_color;
uniform int u_useHairTip;
uniform bool u_hairTipFlip;
uniform vec3 u_hairTipColor;
uniform vec3 u_hairTipDir;
uniform float u_hairTipPos;
uniform vec4 u_const1;
uniform vec4 u_const2;
uniform vec4 u_const3;
uniform vec4 u_const4;
in vec2 texcoord0;

#define NUM_LIGHTS 8
struct LightSrc {
  vec3 specular_0;
  vec3 specular_1;
  vec3 diffuse;
  vec3 ambient;
  vec3 position;
  vec3 spot_direction;
};
uniform vec3 lighting_global_ambient;
uniform LightSrc light_src[NUM_LIGHTS];
uniform sampler2D s_texture;
uniform sampler2D s_overlay;
uniform int u_type;
uniform int u_mode;
uniform bool u_lightEnable;
in vec3 v_normal_view;
in vec3 v_position_view;

vec4 conditional_darken(vec4 c) {
  float brightness = dot(c.rgb, vec3(0.299, 0.587, 0.114));
  return brightness > 0.91 ? vec4(c.rgb * (0.91 / brightness), c.a) : c;
}

void main() {
  vec4 color = vec4(0.0);
  if (u_mode == 0) {
    color = conditional_darken(u_const1);
  } else if (u_mode == 1) {
    color = conditional_darken(texture2D(s_texture, texcoord0));
  } else if (u_mode == 2) {
    vec4 texel = texture2D(s_texture, texcoord0);
    color = vec4(texel.r * u_const1.rgb + texel.g * u_const2.rgb + texel.b * u_const3.rgb, u_const1.a * texel.a);
  } else if (u_mode == 3) {
    vec4 texel = texture2D(s_texture, texcoord0);
    color = vec4(u_const1.rgb, u_const1.a * texel.r);
  } else if (u_mode == 4) {
    vec4 texel = texture2D(s_texture, texcoord0);
    color = vec4(texel.g * u_const1.rgb, u_const1.a * texel.r);
  } else if (u_mode == 5) {
    vec4 texel = texture2D(s_texture, texcoord0);
    color = vec4(texel.r * u_const1.rgb, u_const1.a);
  } else if (u_mode == 6) {
    vec4 texel = texture2D(s_texture, texcoord0);
    color = vec4(mix(u_const4.rgb, texel.r * u_const1.rgb + texel.g * u_const2.rgb + texel.b * u_const3.rgb, texel.a), 1.0);
  } else if (u_mode == 7) {
    vec4 texel = texture2D(s_texture, texcoord0);
    vec4 overlay = texture2D(s_overlay, texcoord0);
    vec3 baseColor = texel.r * u_const1.rgb + texel.g * u_const2.rgb + texel.b * u_const3.rgb;
    color = vec4(mix(mix(u_const4.rgb, baseColor, texel.a), overlay.rgb, overlay.a), 1.0);
  }

  if (color.a < 0.1) discard;

  if (u_type == 4 && u_useHairTip == 1) {
    vec3 dirVec = normalize(u_hairTipDir);
    if (u_hairTipFlip) dirVec.x *= -1.0;
    vec3 topColor = color.rgb;
    vec3 bottomColor = u_hairTipColor;
    float p = dot(v_modelPos, normalize(dirVec));
    float r = clamp(p / max(u_hairTipPos, 0.001), 0.0, 1.0);
    vec3 midColor = mix(bottomColor, topColor, 0.5);
    midColor = mix(midColor, max(bottomColor, topColor), 0.25);
    color.rgb = r < 0.5
      ? mix(bottomColor, midColor, r * 2.0)
      : mix(midColor, topColor, (r - 0.5) * 2.0);
  }

#ifdef UseHairShadow
  if (u_type == 4) color.rgb *= mix(1.0, 0.78, step(0.6, v_color.r));
#endif

  if (!u_lightEnable) {
    gl_FragColor = color;
    return;
  }

  // Bright, game-like outdoor lighting: readable shadow side, saturated
  // base colours, and a restrained plastic-like highlight.
  vec3 N = normalize(v_normal_view);
  vec3 V = normalize(-v_position_view);
  vec3 L = normalize(light_src[0].position);
  vec3 H = normalize(L + V);

  float ndl = dot(N, L);
  // A little wrapped light softens the terminator without flattening the form.
  float wrappedDiffuse = clamp((ndl + 0.16) / 1.16, 0.0, 1.0);
  wrappedDiffuse = wrappedDiffuse * wrappedDiffuse * (3.0 - 2.0 * wrappedDiffuse);

  vec3 ambient = max(lighting_global_ambient + light_src[0].ambient, vec3(0.16));
  vec3 diffuse = light_src[0].diffuse * (0.24 + 0.76 * wrappedDiffuse);

  // Broad, restrained specular gives the smooth toy-like surface seen in-game.
  float specular = pow(max(dot(N, H), 0.0), 36.0) * 0.12;
  float softSpecular = pow(max(dot(N, H), 0.0), 10.0) * 0.025;
  float rim = pow(1.0 - max(dot(N, V), 0.0), 3.0) * 0.025;

  vec3 litColor = color.rgb * (ambient + diffuse);
  litColor += vec3(specular + softSpecular) * vec3(1.0, 0.98, 0.93);
  litColor += color.rgb * rim;

  // Keep bright reds, blues, yellows and greens vivid instead of bleaching them.
  gl_FragColor = vec4(clamp(litColor, 0.0, 1.0), color.a);
}
