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
#line 7 0

uniform sampler2D Sampler0;

layout(std140) uniform Rainbow {
    vec2 fSV;
    float fHue;
};

in vec2 varyingTexCoord0;

out vec4 fragColor;

const float twoThirds = 2.0f / 3.0f;
const float oneThirds = 1.0f / 3.0f;
vec3 hsv2rgb(vec3 c) {
    vec4 K = vec4(1.0f, twoThirds, oneThirds, 3.0f);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0f - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0f, 1.0f), c.y);
}

const float hueConversion = (1.0f / 360.0f);
vec3 computeRainbow(float hueOffset, vec2 sv) {
    vec2 uv = gl_FragCoord.xy / ScreenSize;
    vec2 pos = (vec2(720.0f) * uv);
    float hue = hueOffset + ((((pos.x * 1.5f) + (((pos.y * 0.75f) * pos.x) * 0.003f)) + (pos.y * 0.25f) + ((pos.x * (pos.y * 0.65f)) * 0.002f)) * 0.75f);
    hue = mod(hue, 360.0f);
    hue = clamp(hue * hueConversion, 0.0f, 1.0f);
    return hsv2rgb(vec3(hue, sv.x, sv.y));
}

void main() {
    vec4 color = texture(Sampler0, varyingTexCoord0);
    if (color.a == 0.0f) {
        discard;
    }
    fragColor = vec4(computeRainbow(fHue, fSV), 1.0f);
}