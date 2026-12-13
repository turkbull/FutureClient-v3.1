#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

uniform sampler2D Sampler0;

layout(std140) uniform GlowConfig {
    int glowThickness;
    int glowSampleStep;

    int glowInner;

    float glowIntensityScale;
};

in vec2 varyingTexCoord0;
in vec2 varyingTexelSize;

out vec4 fragColor;

vec4 selectBestOpaqueColor(inout vec4 bestOpaqueColor, vec4 texel) {
    bestOpaqueColor = texel.a != 0.0 ? texel : bestOpaqueColor;
    return texel;
}

float computeGlowIntensity(inout vec4 bestOpaqueColor) {
    int glowSampleRadius = glowSampleStep * glowThickness;

    float invGlowContributionWeight = 1.0f / (float((glowThickness * glowThickness) + glowThickness) * 4.0f);
    float accumulatedGlow = 0.0;

    vec2 texelStep = varyingTexelSize * float(glowSampleStep);

    for (int ring = 1; ring <= glowThickness; ring++) {
        vec2 ringOffset = texelStep * float(ring);

        // horizontal and vertical samples
        accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
        texture(Sampler0, varyingTexCoord0 + vec2(ringOffset.x, 0))).a);
        accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
        texture(Sampler0, varyingTexCoord0 + vec2(-ringOffset.x, 0))).a);
        accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
        texture(Sampler0, varyingTexCoord0 + vec2(0, ringOffset.y))).a);
        accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
        texture(Sampler0, varyingTexCoord0 + vec2(0, -ringOffset.y))).a);

        // diagonal samples
        if (ring == glowThickness) {
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + ringOffset)).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(-ringOffset.x, ringOffset.y))).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(ringOffset.x, -ringOffset.y))).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 - ringOffset)).a);
        }

        // fill intermediate samples
        for (int i = 1; i < ring; i++) {
            vec2 intermediateOffset = texelStep * float(i);

            // top and bottom edges
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(intermediateOffset.x, ringOffset.y))).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(-intermediateOffset.x, ringOffset.y))).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(intermediateOffset.x, -ringOffset.y))).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(-intermediateOffset.x, -ringOffset.y))).a);

            // left and right edges
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(ringOffset.x, intermediateOffset.y))).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(-ringOffset.x, intermediateOffset.y))).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(ringOffset.x, -intermediateOffset.y))).a);
            accumulatedGlow += sign(selectBestOpaqueColor(bestOpaqueColor,
            texture(Sampler0, varyingTexCoord0 + vec2(-ringOffset.x, -intermediateOffset.y))).a);
        }
    }

    float scaledGlowIntensity = clamp(accumulatedGlow * invGlowContributionWeight, 0.0f, 1.0f);
    return glowIntensityScale * scaledGlowIntensity;
}

const int lineWidth = 1;

vec4 calculateInnerGlow(vec4 color) { // Apply inner glow effect
    if (glowThickness != 0.0f) {
        vec4 bestOpaqueColor = color;
        float glowIntensity = computeGlowIntensity(bestOpaqueColor);
        float glowBlendFactor = glowIntensityScale - glowIntensity;
        color = mix(color, bestOpaqueColor, glowBlendFactor); // Blend based on glow intensity
    }
    return color;
}

vec4 calculateOuterOutline(vec4 color) { // Apply outer outline
    for (int x = -lineWidth; x <= lineWidth; x++) {
        for (int y = -lineWidth; y <= lineWidth; y++) {
            vec4 sampledTexel = texture(Sampler0, varyingTexCoord0 + varyingTexelSize * vec2(x, y));
            if (sampledTexel.a > 0.0f) {
                color = sampledTexel; // Outline texel
            }
        }
    }
    return color;
}

vec4 calculateOuterGlow(vec4 color) {
    if (glowThickness != 0.0f && color.a == 0.0f) { // Apply outer glow-based transparency.
        vec4 bestOpaqueColor = vec4(0.0f);
        float glowIntensity = computeGlowIntensity(bestOpaqueColor);
        color = vec4(bestOpaqueColor.rgb, glowIntensity);
    }
    return color;
}

void main() {
    vec4 centerTexel = texture(Sampler0, varyingTexCoord0);
    vec4 color = centerTexel;
    if (color.a != 0.0f) {
        color = glowInner != 0 ? calculateInnerGlow(vec4(color.rgb, 0.0f)) : vec4(color.rgb, 0.0f);
    } else {
        color = calculateOuterGlow(calculateOuterOutline(color));
    }
    fragColor = color;
}