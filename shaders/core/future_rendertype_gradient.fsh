#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

#line 0 1
/*#version 330*/

layout(std140) uniform Globals {
    ivec3 CameraBlockPos;
    vec3 CameraOffset;
    vec2 ScreenSize;
    float GlintAlpha;
    float GameTime;
    int MenuBlurRadius;
    int UseRgss;
};
#line 0 2
/*#version 330*/

layout(std140) uniform Projection {
    mat4 ProjMat;
};

vec4 projection_from_position(vec4 position) {
    vec4 projection = position * 0.5;
    projection.xy = vec2(projection.x + projection.w, projection.y + projection.w);
    projection.zw = position.zw;
    return projection;
}
#line 8 0

uniform sampler2D Sampler0;

layout(std140) uniform Gradient {
    vec4 gradientStartColor_gradientOffset; // rgb = color, a = gradientOffset
    vec4 gradientEndColor_gradientScale; // rgb = color, a = gradientScale
};

in vec2 varyingTexCoord0;

out vec4 fragColor;

vec3 computeGradient(vec3 startColor, vec3 endColor, float gradientScale, float gradientOffset) {
    vec2 ndc = gl_FragCoord.xy / ScreenSize.xy * 2.0 - 1.0;
    float pixelDistance = length(ndc.xy) / gradientScale;
    float blendFactor = (sin(pixelDistance + gradientOffset) + 1.0) * 0.5;
    return mix(startColor, endColor, blendFactor);
}

void main() {
    vec4 color = texture(Sampler0, varyingTexCoord0);
    if (color.a == 0.0f) {
        discard;
    }
    fragColor = vec4(computeGradient(gradientStartColor_gradientOffset.rgb, gradientEndColor_gradientScale.rgb, gradientEndColor_gradientScale.a, gradientStartColor_gradientOffset.a), 1.0f);
}