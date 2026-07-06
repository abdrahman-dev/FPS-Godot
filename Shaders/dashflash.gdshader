shader_type canvas_item;

void fragment() {
    vec2 uv = UV - 0.5;
    float dist = length(uv) * 2.0;
    float flash = 1.0 - clamp(dist, 0.0, 1.0);
    flash = pow(flash, 0.5);
    COLOR = vec4(1.0, 1.0, 1.0, COLOR.a * 0.6);
}