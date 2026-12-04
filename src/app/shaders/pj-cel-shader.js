// src/app/shaders/pj-cel-shader.js
// PJ's Cel Shader — custom FFL-aware cel-lighting material.
//
// ToonShaderMaterial provides the project's established FFL material interface
// (colour modes, texture maps, opacity, hair-tip controls and eye-shine data).
// This class supplies PJ's own fragment shader rather than the stock toon shader.

var PJ_CEL_FRAGMENT_SHADER = includeGLSL("pj-cel/pj-cel.frag.glsl");

class PJCelShaderMaterial extends ToonShaderMaterial {
  constructor(options = {}) {
    super(options);
    this.fragmentShader = PJ_CEL_FRAGMENT_SHADER;
    this.needsUpdate = true;
  }
}
