#version 330 compatibility

uniform int renderStage;
uniform float viewHeight;
uniform float viewWidth;
uniform mat4 gbufferModelView;
uniform mat4 gbufferProjectionInverse;
uniform vec3 fogColor;
uniform vec3 skyColor;

in vec4 glcolor;

float fogify(float x, float w) {
    return w / (x * x + w);
}

vec3 calcSkyColor(vec3 pos) {
    float upDot = dot(pos, gbufferModelView[1].xyz);
    return mix(skyColor, fogColor, fogify(max(upDot, 0.0), 0.25));
}

vec3 screenToView(vec3 screenPos) {
    vec4 ndcPos = vec4(screenPos, 1.0) * 2.0 - 1.0;
    vec4 tmp = gbufferProjectionInverse * ndcPos;
    return tmp.xyz / tmp.w;
}

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

void main() {
    if (renderStage == MC_RENDER_STAGE_STARS) {
        color = glcolor;

        // Brighter stars
        color.rgb *= 1.35;

        // Slight cool tint
        color.rgb *= vec3(0.95, 0.98, 1.08);

        // Keep them clean
        color.rgb = clamp(color.rgb, 0.0, 1.0);
    } else {
        vec3 pos = screenToView(vec3(gl_FragCoord.xy / vec2(viewWidth, viewHeight), 1.0));
        vec3 sky = calcSkyColor(normalize(pos));

        // Better daytime sky tint
        vec3 skyTint = vec3(0.8, 0.78, 1.4);
        sky *= skyTint;

        // Slight lift
        sky *= 1.03;

        color = vec4(clamp(sky, 0.0, 1.0), 1.0);
    }
}