#version 330 compatibility

uniform sampler2D lightmap;
uniform sampler2D gtexture;

uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

void main() {
    color = texture(gtexture, texcoord) * glcolor;
    vec3 lightmapColor = texture(lightmap, lmcoord).rgb;
    color.rgb *= lightmapColor;

    if (color.a < alphaTestRef) {
        discard;
    }

    // Base terrain light
    float light = lightmapColor.r;
    light = pow(light, 0.9);
    light = max(light, 0.22);

    // Fake sun direction (angled from upper side)
    vec3 sunDir = normalize(vec3(0.6, 1.0, 0.35));

    // Angle-based face lighting
    float NdotL = max(dot(normalize(normal), sunDir), 0.0);

    // Keep some ambient so backsides aren't pitch black
    float faceLight = mix(0.65, 1.15, NdotL);

    color.rgb *= light;
    color.rgb *= faceLight;

    // Slight contrast so it doesn't look flat
    color.rgb = (color.rgb - 0.5) * 1.03 + 0.5;

    // Slight saturation boost
    float gray = (color.r + color.g + color.b) / 3.0;
    color.rgb = mix(vec3(gray), color.rgb, 1.10);

    color.rgb = clamp(color.rgb, 0.0, 1.0);
}