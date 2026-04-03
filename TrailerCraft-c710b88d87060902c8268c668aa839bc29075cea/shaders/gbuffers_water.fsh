#version 330 compatibility

uniform sampler2D lightmap;
uniform sampler2D gtexture;
uniform sampler2D depthtex0;

uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    color *= texture(lightmap, lmcoord);

    if (color.a < alphaTestRef) {
        discard;
    }

    // Water tint
    color.rgb *= vec3(0.70, 0.92, 1.10);

    // Slight brightness lift
    color.rgb *= 1.04;

    // Slight transparency
    color.a *= 0.85;

    // Tiny fake variation so water feels less flat
    float wave = sin(texcoord.x * 35.0 + texcoord.y * 28.0) * 0.02;
    color.rgb += wave;

    color.rgb = clamp(color.rgb, 0.0, 1.0);

float depth = texture(depthtex0, texcoord).r;

// Make shallow water brighter
float shallow = clamp(1.0 - depth * 2.0, 0.0, 1.0);

// Blend shallow color
vec3 shallowColor = vec3(0.25, 0.55, 0.70);
color.rgb = mix(color.rgb, shallowColor, shallow * 0.4);
}

