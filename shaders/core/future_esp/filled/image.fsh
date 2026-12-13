#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

uniform sampler2D Sampler0;
uniform sampler2D Sampler1;

layout(std140) uniform ColorConfig {
    vec4 color;
    float blend;
};

in vec2 varyingTexCoord0;

out vec4 fragColor;

void main() {
    vec4 sampleTexel = texture(Sampler0, varyingTexCoord0);
    vec4 texel = texture(Sampler1, varyingTexCoord0 * vec2(1.0, -1.0));
    vec3 blended = mix(texel.rgb, sampleTexel.rgb, blend).rgb;
    fragColor = vec4(blended * color.a * 1.5f, sampleTexel.a != 0.0f ? color.a : 0.0f);
}