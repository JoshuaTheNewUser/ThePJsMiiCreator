// PJ's Cel Shader — independent cel-lighting implementation.
// ToonShaderMaterial supplies the project's FFL-compatible material interface;
// this class replaces its lighting fragment shader with PJ's own GLSL.
var PJ_CEL_FRAGMENT_SHADER = includeGLSL("pj-cel/pj-cel.frag.glsl");

class DenpaMenToonShaderMaterial extends ToonShaderMaterial {
  constructor(options = {}) {
    super(options);
    this.fragmentShader = PJ_CEL_FRAGMENT_SHADER;
    this.needsUpdate = true;
  }
}
