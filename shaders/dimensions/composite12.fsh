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
uniform float isCherryGrove;
uniform float isDesertBiome;
uniform float isSavannaBiome;
uniform float isSnowBiome;
uniform float isTaigaBiome;
uniform float isSwamps;
uniform float isJungles;
uniform float isDarkForests;
uniform float isMushroomBiome;
uniform float isDeepDarkBiome;
uniform float isLushCaveBiome;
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
	float s = float(BIOME_MOOD_STRENGTH);
	vec3 tint = vec3(1.0);
	float satMod = 1.0;

	// Cherry Grove: dreamy pastel rose highlights & warm soft breeze
	tint = mix(tint, mix(vec3(1.01, 0.96, 1.02), vec3(1.09, 0.97, 1.04), l), isCherryGrove * 0.70 * s);
	satMod = mix(satMod, 1.08, isCherryGrove * s);

	// Desert & Badlands: scorching golden-amber sunlight
	tint = mix(tint, mix(vec3(1.03, 0.96, 0.88), vec3(1.12, 1.02, 0.86), l), isDesertBiome * 0.72 * s);
	satMod = mix(satMod, 1.06, isDesertBiome * s);

	// Savanna: warm sun-baked golden-ochre
	tint = mix(tint, mix(vec3(1.04, 0.98, 0.90), vec3(1.10, 1.01, 0.88), l), isSavannaBiome * 0.65 * s);

	// Snowy / Ice Biomes: crisp Nordic glacial blue shadows & bright icy whites
	tint = mix(tint, mix(vec3(0.86, 0.95, 1.12), vec3(0.96, 1.01, 1.06), l), isSnowBiome * 0.75 * s);
	satMod = mix(satMod, 0.94, isSnowBiome * s);

	// Taiga: cool Pacific-Northwest pine shadows & deep emerald tone
	tint = mix(tint, mix(vec3(0.88, 0.98, 1.05), vec3(0.98, 1.01, 0.99), l), isTaigaBiome * 0.65 * s);
	satMod = mix(satMod, 0.95, isTaigaBiome * s);

	// Swamp & Mangrove: moody mossy green-teal shadows
	tint = mix(tint, mix(vec3(0.86, 1.02, 0.92), vec3(0.98, 1.02, 0.94), l), isSwamps * 0.72 * s);
	satMod = mix(satMod, 0.90, isSwamps * s);

	// Jungle: lush tropical emerald & warm sunlit vibrancy
	tint = mix(tint, mix(vec3(0.94, 1.04, 0.94), vec3(1.06, 1.05, 0.94), l), isJungles * 0.65 * s);
	satMod = mix(satMod, 1.14, isJungles * s);

	// Dark Forest: fairytale deep indigo-violet shadows
	tint = mix(tint, mix(vec3(0.88, 0.90, 1.10), vec3(0.98, 0.96, 1.03), l), isDarkForests * 0.70 * s);
	satMod = mix(satMod, 0.93, isDarkForests * s);

	// Mushroom Fields: magical lavender-magenta twilight glow
	tint = mix(tint, mix(vec3(1.04, 0.92, 1.12), vec3(1.06, 0.97, 1.10), l), isMushroomBiome * 0.72 * s);
	satMod = mix(satMod, 1.10, isMushroomBiome * s);

	// Deep Dark: cold abyssal sculk-teal shadows & stark tension
	tint = mix(tint, mix(vec3(0.76, 0.96, 1.08), vec3(0.88, 1.02, 1.06), l), isDeepDarkBiome * 0.85 * s);
	satMod = mix(satMod, 0.82, isDeepDarkBiome * s);

	// Lush Caves: enchanted warm emerald-gold cavern glow
	tint = mix(tint, mix(vec3(0.92, 1.05, 0.94), vec3(1.06, 1.04, 0.92), l), isLushCaveBiome * 0.68 * s);
	satMod = mix(satMod, 1.12, isLushCaveBiome * s);

	color *= tint;
	color = mix(vec3(luma(color)), color, satMod);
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
