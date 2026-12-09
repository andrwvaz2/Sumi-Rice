// Sumi (墨) — hyprlock screen shader: revela la pintura desde la esquina
// inferior izquierda como tinta empapando el papel, una sola vez (~3.2s).
#version 300 es
precision highp float;
in vec2 v_texcoord;
out vec4 fragColor;
uniform sampler2D tex;
uniform float time;

void main() {
    vec4 pixel = texture(tex, v_texcoord);

    // eje diagonal: 0 en la esquina inferior izquierda, 1 en la superior derecha
    float axis = (v_texcoord.x + (1.0 - v_texcoord.y)) * 0.5;

    // ruido para que el frente de tinta sea irregular (tendones de pincel)
    float n = fract(sin(dot(v_texcoord, vec2(12.9898, 78.233))) * 43758.5453);
    float axisN = axis + (n - 0.5) * 0.14;

    // progreso: ease-out, sobrepasa 1 para revelar del todo y quedarse quieto
    float p = clamp(time / 3.2, 0.0, 1.0);
    p = 1.0 - (1.0 - p) * (1.0 - p);
    float front = p * 1.25;

    // a=1 donde aún es papel (sin pintar), a=0 donde ya está la pintura
    float a = smoothstep(front - 0.07, front + 0.07, axisN);

    vec3 paper = vec3(0.976, 0.969, 0.953);
    fragColor = vec4(mix(pixel.rgb, paper, a), 1.0);
}
