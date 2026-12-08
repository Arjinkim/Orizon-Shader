#include "/lib/settings.glsl"

varying vec2 texcoord;
uniform vec2 texelSize;

uniform sampler2D colortex7;
uniform sampler2D colortex14;
uniform sampler2D depthtex0;
uniform sampler2D noisetex;

uniform float viewHeight;
uniform float viewWidth;
uniform float aspectRatio;

uniform float frameTimeCounter;

uniform int hideGUI;

#if defined ORIZON_BIOME_ATMOSPHERE && defined OVERWORLD_SHADER
uniform float isSwamps;
uniform float isJungles;
uniform float isDarkForests;
uniform float eyeAltitude;
#endif

#include "/lib/color_transforms.glsl"
#include "/lib/color_dither.glsl"
#include "/lib/res_params.glsl"

/*
vec4 SampleTextureCatmullRom(sampler2D tex, vec2 uv, vec2 texSize )
{
    // We're going to sample a a 4x4 grid of texels surrounding the target UV coordinate. We'll do this by rounding
    // down the sample location to get the exact center of our "starting" texel. The starting texel will be at
    // location [1, 1] in the grid, where [0, 0] is the top left corner.
    vec2 samplePos = uv * texSize;
    vec2 texPos1 = floor(samplePos - 0.5) + 0.5;

    // Compute the fractional offset from our starting texel to our original sample location, which we'll
    // feed into the Catmull-Rom spline function to get our filter weights.
    vec2 f = samplePos - texPos1;

    // Compute the Catmull-Rom weights using the fractional offset that we calculated earlier.
    // These equations are pre-expanded based on our knowledge of where the texels will be located,
    // which lets us avoid having to evaluate a piece-wise function.
    vec2 w0 = f * ( -0.5 + f * (1.0 - 0.5*f));
    vec2 w1 = 1.0 + f * f * (-2.5 + 1.5*f);
    vec2 w2 = f * ( 0.5 + f * (2.0 - 1.5*f) );
    vec2 w3 = f * f * (-0.5 + 0.5 * f);

    // Work out weighting factors and sampling offsets that will let us use bilinear filtering to
    // simultaneously evaluate the middle 2 samples from the 4x4 grid.
    vec2 w12 = w1 + w2;
    vec2 offset12 = w2 / (w1 + w2);

    // Compute the final UV coordinates we'll use for sampling the texture
    vec2 texPos0 = texPos1 - vec2(1.0);
    vec2 texPos3 = texPos1 + vec2(2.0);
    vec2 texPos12 = texPos1 + offset12;

    texPos0 *= texelSize;
    texPos3 *= texelSize;
    texPos12 *= texelSize;

    vec4 result = vec4(0.0);
    result += texture2D(tex, vec2(texPos0.x,  texPos0.y)) * w0.x * w0.y;
    result += texture2D(tex, vec2(texPos12.x, texPos0.y)) * w12.x * w0.y;
    result += texture2D(tex, vec2(texPos3.x,  texPos0.y)) * w3.x * w0.y;

    result += texture2D(tex, vec2(texPos0.x,  texPos12.y)) * w0.x * w12.y;
    result += texture2D(tex, vec2(texPos12.x, texPos12.y)) * w12.x * w12.y;
    result += texture2D(tex, vec2(texPos3.x,  texPos12.y)) * w3.x * w12.y;

    result += texture2D(tex, vec2(texPos0.x,  texPos3.y)) * w0.x * w3.y;
    result += texture2D(tex, vec2(texPos12.x, texPos3.y)) * w12.x * w3.y;
    result += texture2D(tex, vec2(texPos3.x,  texPos3.y)) * w3.x * w3.y;

    return result;
}
*/

float lowerCurve(float x) {
	float y = 16 * x * (0.5 - x) * 0.1;
	return clamp(y, 0.0, 1.0);
}

float upperCurve(float x) {
	float y = 16 * (0.5 - x) * (x - 1.0) * 0.1;
	return clamp(y, 0.0, 1.0);
}

vec3 luminanceCurve(vec3 color){
	color.r += LOWER_CURVE * lowerCurve(color.r) + UPPER_CURVE * upperCurve(color.r);
	color.g += LOWER_CURVE * lowerCurve(color.g) + UPPER_CURVE * upperCurve(color.g);
	color.b += LOWER_CURVE * lowerCurve(color.b) + UPPER_CURVE * upperCurve(color.b);
	return color;
}

vec3 colorGrading(vec3 color) {
	float grade_luma = dot(color, vec3(1.0 / 3.0));
  float shadows_amount = saturate(-6.0 * grade_luma + 2.75);
	float mids_amount = saturate(-abs(6.0 * grade_luma - 3.0) + 1.25);
	float highlights_amount = saturate(6.0 * grade_luma - 3.25);

	vec3 graded_shadows = color * SHADOWS_TARGET * SHADOWS_GRADE_MUL * 1.7320508076;
	vec3 graded_mids = color * MIDS_TARGET * MIDS_GRADE_MUL * 1.7320508076;
	vec3 graded_highlights = color * HIGHLIGHTS_TARGET * HIGHLIGHTS_GRADE_MUL * 1.7320508076;

	return saturate(graded_shadows * shadows_amount + graded_mids * mids_amount + graded_highlights * highlights_amount);
}

vec3 applyColorGradePreset(vec3 color) {
#if COLOR_GRADE_PRESET == 1
	// Cinematic: cool teal shadows, warm golden highlights, filmic contrast
	float l = luma(color);
	vec3 shadowTint = vec3(0.90, 0.98, 1.08);
	vec3 highlightTint = vec3(1.07, 1.01, 0.93);
	color *= mix(shadowTint, highlightTint, smoothstep(0.15, 0.85, l));
	color = mix(color, color * color * (3.0 - 2.0 * color), 0.16);
#elif COLOR_GRADE_PRESET == 2
	// Warm Fantasy: golden sunlit warmth, vibrant foliage, soft shadows
	float l = luma(color);
	vec3 warmTint = mix(vec3(1.02, 0.98, 0.95), vec3(1.08, 1.03, 0.91), smoothstep(0.2, 0.85, l));
	color *= warmTint;
	color = mix(vec3(luma(color)), color, 1.14);
#elif COLOR_GRADE_PRESET == 3
	// Moody Atmospheric: cool Nordic shadows, restrained saturation, crisp highlights
	float l = luma(color);
	color = mix(vec3(l), color, 0.86);
	color *= mix(vec3(0.88, 0.94, 1.06), vec3(1.03, 1.02, 0.99), smoothstep(0.2, 0.85, l));
	color = mix(color, color * color * (3.0 - 2.0 * color), 0.22);
#elif COLOR_GRADE_PRESET == 4
	// Vibrant Crisp: punchy adventure colors with clean contrast
	float l = luma(color);
	color = mix(vec3(l), color, 1.22);
	color = mix(color, color * color * (3.0 - 2.0 * color), 0.10);
#endif
	return saturate(color);
}

#if defined ORIZON_BIOME_ATMOSPHERE && defined OVERWORLD_SHADER
vec3 applyOrizonBiomeMood(vec3 color) {
	float l = luma(color);
	// Fade out ground-level biome color mood cleanly when flying high above the biome
	float altitudeFade = 1.0 - smoothstep(float(SEA_LEVEL) + 32.0, float(SEA_LEVEL) + 85.0, eyeAltitude);
	float s = float(BIOME_MOOD_STRENGTH) * altitudeFade;
	if (s <= 0.001) return color;
	vec3 tint = vec3(1.0);
	float satMod = 1.0;
	float contrastMod = 0.0;

	// 1. Swamp & Mangrove (incl. Deep Dark): eerie mossy emerald-teal shadows, damp atmospheric mood
	tint = mix(tint, mix(vec3(0.80, 1.04, 0.96), vec3(0.95, 1.03, 0.92), l), clamp(isSwamps * 0.85 * s, 0.0, 1.0));
	satMod = mix(satMod, 0.84, clamp(isSwamps * s, 0.0, 1.0));
	contrastMod = mix(contrastMod, 0.14, clamp(isSwamps * s, 0.0, 1.0));

	// 2. Jungle: lush humid tropical emerald shadows & warm golden sunlit canopy highlights
	tint = mix(tint, mix(vec3(0.90, 1.07, 0.95), vec3(1.09, 1.06, 0.91), l), clamp(isJungles * 0.82 * s, 0.0, 1.0));
	satMod = mix(satMod, 1.18, clamp(isJungles * s, 0.0, 1.0));
	contrastMod = mix(contrastMod, 0.08, clamp(isJungles * s, 0.0, 1.0));

	// 3. Dark Forest: fairytale deep twilight indigo-violet shadows & cool mystical contrast
	tint = mix(tint, mix(vec3(0.84, 0.86, 1.16), vec3(0.98, 0.94, 1.07), l), clamp(isDarkForests * 0.88 * s, 0.0, 1.0));
	satMod = mix(satMod, 0.88, clamp(isDarkForests * s, 0.0, 1.0));
	contrastMod = mix(contrastMod, 0.18, clamp(isDarkForests * s, 0.0, 1.0));

	color *= tint;
	color = mix(vec3(luma(color)), color, satMod);
	if (contrastMod > 0.001) {
		color = mix(color, color * color * (3.0 - 2.0 * color), contrastMod);
	}
	return saturate(color);
}
#endif

vec3 contrastAdaptiveSharpening(vec3 color, vec2 texcoord){

  //Weights : 1 in the center, 0.5 middle, 0.25 corners
  vec3 albedoCurrent1 = texture2D(colortex7, texcoord + vec2(texelSize.x,texelSize.y)/MC_RENDER_QUALITY*0.5).rgb;
  vec3 albedoCurrent2 = texture2D(colortex7, texcoord + vec2(texelSize.x,-texelSize.y)/MC_RENDER_QUALITY*0.5).rgb;
  vec3 albedoCurrent3 = texture2D(colortex7, texcoord + vec2(-texelSize.x,-texelSize.y)/MC_RENDER_QUALITY*0.5).rgb;
  vec3 albedoCurrent4 = texture2D(colortex7, texcoord + vec2(-texelSize.x,texelSize.y)/MC_RENDER_QUALITY*0.5).rgb;
 
  vec3 m1 = -0.5/3.5*color + albedoCurrent1/3.5 + albedoCurrent2/3.5 + albedoCurrent3/3.5 + albedoCurrent4/3.5;
  
  vec3 std = abs(color - m1) + abs(albedoCurrent1 - m1) + abs(albedoCurrent2 - m1) +
  abs(albedoCurrent3 - m1) + abs(albedoCurrent3 - m1) + abs(albedoCurrent4 - m1);

  float contrast = 1.0 - luma(std)/5.0;

  color = color*(1.0+(SHARPENING+UPSCALING_SHARPNENING)*contrast) -
  (SHARPENING+UPSCALING_SHARPNENING)/(1.0-0.5/3.5)*contrast*(m1 - 0.5/3.5*color); 

  return color;
}

vec3 saturationAndCrosstalk(vec3 color){

	float luminance = luma(color);

	vec3 lumaColDiff = color - luminance;

	color = color + lumaColDiff*(-luminance*CROSSTALK + SATURATION);
  
  return color;
}

void main() {

  /* DRAWBUFFERS:7 */

	vec3 color = texture2D(colortex7,texcoord).rgb;

	#ifdef CONTRAST_ADAPTATIVE_SHARPENING
    color = contrastAdaptiveSharpening(color, texcoord);
	#endif
  
  color = saturationAndCrosstalk(color);
  
  #ifdef LUMINANCE_CURVE
	  color = luminanceCurve(color);
  #endif

  #ifdef COLOR_GRADING_ENABLED
	  color = colorGrading(color);
  #endif

  #if COLOR_GRADE_PRESET > 0
	  color = applyColorGradePreset(color);
  #endif

  #if defined ORIZON_BIOME_ATMOSPHERE && defined OVERWORLD_SHADER
	  color = applyOrizonBiomeMood(color);
  #endif

	gl_FragData[0].rgb = clamp(int8Dither(color, texcoord),0.0,1.0);
}
