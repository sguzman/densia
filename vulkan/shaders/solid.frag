#version 450
layout(push_constant) uniform Params { uint color; } p;
layout(location = 0) out uint out_color;
void main() { out_color = p.color; }
