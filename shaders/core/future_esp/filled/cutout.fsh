#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

uniform sampler2D Sampler0;

layout(std140) uniform ColorConfig {
    vec4 color;
    float blend;
};

in vec2 varyingTexCoord0;

out vec4 fragColor;

void main() {
    vec4 sampleTexel = texture(Sampler0, varyingTexCoord0);
    fragColor = vec4(sampleTexel.rgb * color.a, sampleTexel.a != 0.0f ? color.a : 0.0f);
}