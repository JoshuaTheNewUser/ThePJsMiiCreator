// Denpa Men cel-shaded variant with a dark contour treatment.
// Reuses the existing FFL-aware toon shader and adds a restrained edge band.
var DENPAMEN_TOON_FRAGMENT_SHADER = TOON_FRAGMENT_SHADER.replace(
  "  gl_FragColor = vec4(col, color.a);",
  `  // View-angle contour band: a lightweight outline treatment that works
  // within the existing single-pass FFL material pipeline.
  float contour = smoothstep(0.70, 0.91, fres);
  vec3 outlineColor = vec3(0.035, 0.045, 0.075);
  col = mix(col, outlineColor, contour * 0.88);
  gl_FragColor = vec4(col, color.a);`
);
class DenpaMenToonShaderMaterial extends ToonShaderMaterial {
  constructor(e = {}) {
    super(e);
    this.fragmentShader = DENPAMEN_TOON_FRAGMENT_SHADER;
    this.needsUpdate = true;
  }
}
