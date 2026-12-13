#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

uniform sampler2D Sampler0;
uniform sampler2D Sampler1;

uniform sampler2D Depth0;
uniform sampler2D Depth1;
uniform sampler2D Depth2;

in vec2 varyingTexCoord0;

out vec4 fragColor;

const float epsilon = 0.00001;

void main() {
    vec4 texel0 = texture(Sampler0, varyingTexCoord0);
    vec4 texel1 = texture(Sampler1, varyingTexCoord0);
    float texelDepth = texture(Depth0, varyingTexCoord0).r;
    float dynamicEpsilon = epsilon * texelDepth; // Scale based on depth
    texelDepth -= max(dynamicEpsilon, epsilon);  // Apply dynamic epsilon
    float c = 0.0f;
    c += float(texture(Depth1, varyingTexCoord0).r < 1.0);
    c += float(texelDepth > texture(Depth2, varyingTexCoord0).r);
    c = min(c, 1.0f);
    fragColor = c == 0.0f ? texel0 : texel1;
}