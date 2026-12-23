attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
varying vec4 v_Colour;
varying vec2 v_UV;
void main() {
    gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
    vec3 n = normalize((gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz);
    float light = 0.82 + 0.18 * max(0.0, dot(n, normalize(vec3(-0.3, -0.6, 0.8))));
    v_Colour = vec4(in_Colour.rgb * light, in_Colour.a);
    v_UV = in_TextureCoord;
}
