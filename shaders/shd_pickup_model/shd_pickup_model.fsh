varying vec4 v_Colour;
varying vec2 v_UV;
uniform float u_Textured;
void main() {
    vec4 colour = v_Colour;
    if (u_Textured > 0.5) {
        colour *= texture2D(gm_BaseTexture, v_UV);
        if (colour.a < 0.02) discard;
    }
    gl_FragColor = colour;
}
