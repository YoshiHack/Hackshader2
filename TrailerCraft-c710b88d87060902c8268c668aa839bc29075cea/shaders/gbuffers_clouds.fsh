#version 330 compatibility

uniform sampler2D gtexture;

uniform float alphaTestRef = 0.1;

in vec2 texcoord;
in vec4 glcolor;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

void main() {
    color = texture(gtexture, texcoord) * glcolor;

    if (color.a < alphaTestRef) {
        discard;
    }

    float lum = dot(color.rgb, vec3(0.299, 0.587, 0.114));

    // Base brightness
    color.rgb *= 1.06;

    // Warm bright parts
	color.rgb *= 1.03;
	vec3 warmCloudTint = vec3(1.03, 1.02, 1.00);
	vec3 coolCloudTint = vec3(0.99, 1.00, 1.03);

    // Cool darker parts
    color.rgb = mix(color.rgb, color.rgb * coolCloudTint, (1.0 - lum) * 0.15);

    color.rgb = clamp(color.rgb, 0.0, 1.0);
}