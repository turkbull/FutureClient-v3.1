#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

uniform sampler2D Sampler0;

in vec2 sampleCoordinates[5];

out vec4 fragColor;

void main() {
    vec4 centerTexel = texture(Sampler0, sampleCoordinates[0]);
    vec4 sampleTexel0 = texture(Sampler0, sampleCoordinates[1]);
    vec4 sampleTexel2 = texture(Sampler0, sampleCoordinates[2]);
    vec4 sampleTexel5 = texture(Sampler0, sampleCoordinates[3]);
    vec4 sampleTexel7 = texture(Sampler0, sampleCoordinates[4]);
    vec3 colorSum = centerTexel.rgb * centerTexel.a;
    colorSum += sampleTexel0.rgb * sampleTexel0.a;
    colorSum += sampleTexel2.rgb * sampleTexel2.a;
    colorSum += sampleTexel5.rgb * sampleTexel5.a;
    colorSum += sampleTexel7.rgb * sampleTexel7.a;
    float alphaSum = 0.0f;
    alphaSum += sampleTexel0.a - centerTexel.a;
    alphaSum += sampleTexel2.a - centerTexel.a;
    alphaSum += sampleTexel5.a - centerTexel.a;
    alphaSum += sampleTexel7.a - centerTexel.a;
    fragColor = vec4((colorSum / alphaSum), clamp(alphaSum, 0.0f, 1.0f));
}