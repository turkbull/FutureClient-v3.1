#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

uniform sampler2D Sampler0;

uniform sampler2D Depth0;
uniform sampler2D Depth1;
uniform sampler2D Depth2;

in vec2 varyingTexCoord0;

out vec4 fragColor;

const float epsilon = 0.00001;

void main() {
    vec4 texel = texture(Sampler0, varyingTexCoord0);
    float texelDepth = texture(Depth0, varyingTexCoord0).r;
    float dynamicEpsilon = epsilon * texelDepth; // Scale based on depth
    texelDepth -= max(dynamicEpsilon, epsilon);  // Apply dynamic epsilon
    float c;
    c = float(texture(Depth1, varyingTexCoord0).r >= 1.0);
    texel.a *= c;
    c = float(texelDepth < texture(Depth2, varyingTexCoord0).r);
    texel.a *= c;
    fragColor = texel;
}