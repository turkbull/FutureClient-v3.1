#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

uniform sampler2D InSampler;

layout(std140) uniform SamplerInfo {
    vec2 OutSize;
    vec2 InSize;
};

layout(std140) uniform BlurConfig {
    vec2 BlurDir;
    float Radius;
    vec4 BlurRegion;
};

in vec2 texCoord;
out vec4 fragColor;

void main() {
    vec2 oneTexel = 1.0 / InSize;
    float mask = step(BlurRegion.x, texCoord.x) * step(texCoord.x, BlurRegion.z)* step(BlurRegion.y, texCoord.y) * step(texCoord.y, BlurRegion.w);
    float progRadius = Radius * mask;
    if (progRadius < 1.0) {
        fragColor = texture(InSampler, texCoord);
    } else {
        float sigma = progRadius * 0.5;
        float sigma2 = 2.0 * sigma * sigma;

        float actualRadius = round(progRadius);
        vec4 blurred = vec4(0.0);
        float totalWeight = 0.0;

        for (float r = -actualRadius; r <= actualRadius; r += 1.0) {
            float weight = exp(-(r * r) / sigma2);
            blurred += texture(InSampler, texCoord + oneTexel * r * BlurDir) * weight;
            totalWeight += weight;
        }

        fragColor = blurred / totalWeight;
    }
}