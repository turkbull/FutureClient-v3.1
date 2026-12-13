#version 330

/*
 * Copyright (C) 2016-2026 Future Development and/or its affiliates. All rights reserved.
 */

#line 0 1
/*#version 330*/

layout(std140) uniform DynamicTransforms {
    mat4 ModelViewMat;
    vec4 ColorModulator;
    vec3 ModelOffset;
    mat4 TextureMat;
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

in vec3 Position;
in vec4 Color;
in vec2 UV0;

layout(std140) uniform TexelSize {
    vec2 texelSize;
};

out vec2 sampleCoordinates[5];

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
    vec2 texCoord0 = UV0;
    sampleCoordinates[0] = texCoord0;
    sampleCoordinates[1] = vec2(texCoord0.x - texelSize.x, texCoord0.y);
    sampleCoordinates[2] = vec2(texCoord0.x + texelSize.x, texCoord0.y);
    sampleCoordinates[3] = vec2(texCoord0.x, texCoord0.y - texelSize.y);
    sampleCoordinates[4] = vec2(texCoord0.x, texCoord0.y + texelSize.y);
}