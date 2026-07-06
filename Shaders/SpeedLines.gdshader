shader_type canvas_item;
uniform float line_intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec2 uv = UV - 0.5;
    float angle = atan(uv.y, uv.x);
    float lines = sin(angle * 40.0) * 0.5 + 0.5;
    float dist = length(uv) * 2.0;
    float mask = clamp(dist, 0.0, 1.0);
    COLOR = vec4(1.0, 1.0, 1.0, lines * mask * line_intensity * 0.6);
}