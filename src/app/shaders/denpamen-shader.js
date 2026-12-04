// Denpa Men-inspired soft 3D shader for Mii Creator.
var DENPAMEN_FRAGMENT_SHADER = includeGLSL("denpamen/denpamen.frag.glsl");

class DenpaMenShaderMaterial extends ThreeDSShaderMaterial {
  constructor(e = {}) {
    super({ ...e, fragment: DENPAMEN_FRAGMENT_SHADER });
  }
}
