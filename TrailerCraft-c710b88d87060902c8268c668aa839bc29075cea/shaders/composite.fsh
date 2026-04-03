#version 330 compatibility

uniform sampler2D colortex0;
uniform float sunAngle;

in vec2 texcoord;

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

void main() {
    vec4 base = texture(colortex0, texcoord);

    float saturation = 1.5;
    float contrast = 1.05;
    float brightness = 1.05;

    // Saturation
    float gray = (base.r + base.g + base.b) / 3.0;
    base.rgb = mix(vec3(gray), base.rgb, saturation);

	base.rgb = mix(base.rgb, base.rgb + vec3(0.04), 0.4);

    // Contrast
    base.rgb = (base.rgb - 0.5) * contrast + 0.5;

    // Brightness
    base.rgb *= brightness;

    // Luminance
	float luminance = dot(base.rgb, vec3(0.299, 0.587, 0.114));

	float glow = smoothstep(0.7, 1.0, luminance);
	vec3 sunHazeColor = vec3(1.0, 0.95, 0.85);
	base.rgb += glow * 0.08 * sunHazeColor;

	// Lift darker mids a little
	base.rgb = pow(base.rgb, vec3(0.92));

    // Warm highlights
    vec3 warmTint = vec3(1.08, 1.03, 0.92);
    base.rgb = mix(base.rgb, base.rgb * warmTint, luminance * 0.6);

    // Cool shadows
    vec3 coolTint = vec3(0.95, 0.98, 1.05);
    base.rgb = mix(base.rgb, base.rgb * coolTint, (1.0 - luminance) * 0.3);

    // Fake bloom
	float bloomThreshold = 0.5;
	float bloomStrength = 0.5;

    float bloom = smoothstep(bloomThreshold, 1.0, luminance);
    base.rgb += bloom * bloomStrength;

    color = base;

	// Day/Night color grading
	vec3 dayColor = vec3(1.0, 1.0, 1.0);
	vec3 sunsetColor = vec3(1.25, 0.65, 0.45);
	vec3 nightColor = vec3(0.55, 0.65, 1.3);

	// Blend day -> sunset -> night
	float sunsetFactor = smoothstep(0.35, 0.5, sunAngle) * (1.0 - smoothstep(0.5, 0.65, sunAngle));
	float nightFactor = smoothstep(0.6, 0.8, sunAngle);

	vec3 timeColor = mix(dayColor, sunsetColor, sunsetFactor);
	timeColor = mix(timeColor, nightColor, nightFactor);

	// Cheap sun haze
	vec2 screenCenter = vec2(0.5, 0.5);
	float dist = distance(texcoord, screenCenter);

	float luminance2 = dot(base.rgb, vec3(0.299, 0.587, 0.114));
	float haze = (1.0 - dist) * luminance2;

	vec3 sunColor = vec3(1.0, 0.95, 0.85);
	base.rgb += sunColor * haze * 0.08;

	base.rgb *= timeColor;

	
}