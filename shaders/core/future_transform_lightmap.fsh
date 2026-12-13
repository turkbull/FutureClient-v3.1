#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

uniform sampler2D Sampler0;

layout(std140) uniform TransformLightmapConfig {
    vec4 colorGamma;
    float blendRatio0;
    float blendRatio1;
} transformLightmapConfig;

in vec2 texCoord;

out vec4 fragColor;

vec3 applyGamma(vec3 color, float gamma) {
    vec3 whiteD = 1.0f - color;
    whiteD = 1.0f - whiteD * whiteD * whiteD * whiteD;
    vec3 v = color * (1.0f - gamma) + whiteD * gamma;
    v = v * 0.96f + 0.03f;
    return clamp(v, 0.0f, 1.0f);
}

vec3 blendColors(vec3 color0, vec3 color1, float _blendRatio0, float _blendRatio1) {
    return (color0 * _blendRatio0) + (color1 * _blendRatio1);
}

void main() {
    vec3 lightColor = texture(Sampler0, texCoord).rgb;
    lightColor = transformLightmapConfig.colorGamma.a > 0.0f ? applyGamma(lightColor, transformLightmapConfig.colorGamma.a) : lightColor;
    lightColor = blendColors(lightColor, transformLightmapConfig.colorGamma.rgb, transformLightmapConfig.blendRatio0, transformLightmapConfig.blendRatio1);
    fragColor = vec4(lightColor, 1.0f);
}
