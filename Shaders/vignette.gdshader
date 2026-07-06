shader_type canvas_item;

void fragment() {
    vec2 uv = UV - 0.5;
    float vignette = length(uv) * 2.0;
    vignette = clamp(vignette, 0.0, 1.0);
    COLOR = vec4(0.0, 0.0, 0.0, vignette * COLOR.a);
}