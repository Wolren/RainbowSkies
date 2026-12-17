
#include "/lib/common.glsl"
#include "/lib/taa.glsl"

uniform vec3 cameraPosition;
uniform float viewWidth;
uniform float viewHeight;

in vec3 vaPosition;
in vec3 vaNormal;
in vec4 vaColor;

out vec4 glcolor;
out vec3 worldPos;

void main() {
	vec4 linePosStart = gl_ProjectionMatrix * gl_ModelViewMatrix * vec4(vaPosition, 1.0);
	vec4 linePosEnd = gl_ProjectionMatrix * gl_ModelViewMatrix * vec4(vaPosition + vaNormal, 1.0);
	vec3 ndc1 = linePosStart.xyz / linePosStart.w;
	vec3 ndc2 = linePosEnd.xyz / linePosEnd.w;
	vec2 lineDir = normalize((ndc2.xy - ndc1.xy) * vec2(viewWidth, viewHeight));
	vec2 lineOffset = vec2(-lineDir.y, lineDir.x);
	float lineWidthPx = 5.0;
	lineOffset *= lineWidthPx / max(viewWidth, viewHeight);
	if (lineOffset.x < 0.0) lineOffset *= -1.0;
	if (gl_VertexID % 2 == 0) {
		gl_Position = taaApply(vec4((ndc1 + vec3(lineOffset, 0.0)) * linePosStart.w, linePosStart.w), vec2(viewWidth, viewHeight));
	} else {
		gl_Position = taaApply(vec4((ndc1 - vec3(lineOffset, 0.0)) * linePosStart.w, linePosStart.w), vec2(viewWidth, viewHeight));
	}

	glcolor = vaColor;
	worldPos = vaPosition + cameraPosition;
}
