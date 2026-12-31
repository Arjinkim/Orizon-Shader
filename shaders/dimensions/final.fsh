#include "/lib/settings.glsl"

uniform sampler2D colortex7;
uniform sampler2D colortex14;
uniform sampler2D depthtex0;
uniform sampler2D depthtex2;
uniform sampler2D noisetex;

varying vec2 texcoord;
uniform vec2 texelSize;
uniform float frameTimeCounter;
uniform float viewHeight;
uniform float viewWidth;
uniform float aspectRatio;

uniform int hideGUI;
uniform float rainStrength;
uniform float sunElevation;
uniform float isDesertBiome;
uniform float snowStorm;
uniform float darknessFactor;
uniform ivec2 eyeBrightnessSmooth;

#include "/lib/color_transforms.glsl"
#include "/lib/color_dither.glsl"
#include "/lib/res_params.glsl"
#include "/lib/raindrops.glsl"
#include "/lib/heat_haze.glsl"
#include "/lib/frost_vignette.glsl"


float interleaved_gradientNoise(){
	vec2 coord = gl_FragCoord.xy;
	float noise = fract(52.9829189*fract(0.06711056*coord.x + 0.00583715*coord.y));
	return noise;
}

#include "/lib/gameplay_effects.glsl"

void doCameraGridLines(inout vec3 color, vec2 UV){

  float lineThicknessY = 0.001;
  float lineThicknessX = lineThicknessY/aspectRatio;
  
  float horizontalLines = abs(UV.x-0.33);
  horizontalLines = min(abs(UV.x-0.66), horizontalLines);

  float verticalLines = abs(UV.y-0.33);
  verticalLines = min(abs(UV.y-0.66), verticalLines);

  float gridLines = horizontalLines < lineThicknessX || verticalLines < lineThicknessY ? 1.0 : 0.0;

  if(hideGUI > 0.0) gridLines = 0.0;
  color = mix(color, vec3(1.0),  gridLines);
}

uniform vec3 previousCameraPosition;
// uniform vec3 cameraPosition;
uniform mat4 gbufferPreviousModelView;
// uniform mat4 gbufferModelViewInverse;
// uniform mat4 gbufferModelView;

#include "/lib/util.glsl"
#include "/lib/projections.glsl"

vec3 doMotionBlur(vec2 texcoord, float depth, float noise){
  
  float samples = 4.0;
  vec3 color = vec3(0.0);

  float blurMult = 1.0;
  if(depth < 0.56) blurMult = 0.0;

	vec3 viewPos = toScreenSpace(vec3(texcoord, depth));
	viewPos = mat3(gbufferModelViewInverse) * viewPos + gbufferModelViewInverse[3].xyz + (cameraPosition - previousCameraPosition);

	vec3 previousPosition = mat3(gbufferPreviousModelView) * viewPos + gbufferPreviousModelView[3].xyz;
  previousPosition = toClipSpace3(previousPosition);

	vec2 velocity = texcoord - previousPosition.xy;
  
  // thank you Capt Tatsu for letting me use these
  velocity = (velocity / (1.0 + length(velocity))) * 0.05 * blurMult * MOTION_BLUR_STRENGTH;
  texcoord = texcoord - velocity*(samples*0.5 + noise);
  vec2 screenEdges = 2.0/vec2(viewWidth, viewHeight);

	for (int i = 0; i < int(samples); i++) {

    texcoord += velocity;
    color += texture2D(colortex7, clamp(texcoord, screenEdges, 1.0-screenEdges)).rgb;

  }
  // return vec3(texcoord,0.0);
  return color / samples;
}

uniform sampler2D shadowcolor1;

void main() {
  
  float depth = texture2D(depthtex0,texcoord*RENDER_SCALE).r;
  float noise = interleaved_gradientNoise();

  #ifdef MOTION_BLUR
    vec3 COLOR = doMotionBlur(texcoord, depth, noise);
  #else
    vec3 COLOR = texture2D(colortex7,texcoord).rgb;
  #endif

  #if defined HEAT_HAZE
    #ifdef NETHER_SHADER
      COLOR = applyHeatHaze(colortex7, texcoord, COLOR, frameTimeCounter, depth, 0.72);
    #elif defined OVERWORLD_SHADER
      if (isDesertBiome > 0.05 && sunElevation > 0.08 && rainStrength < 0.25 && isEyeInWater == 0) {
        float desertHeat = isDesertBiome * smoothstep(0.08, 0.35, sunElevation) * (1.0 - rainStrength * 4.0);
        COLOR = applyHeatHaze(colortex7, texcoord, COLOR, frameTimeCounter, depth, desertHeat * 0.65);
      }
    #endif
  #endif

  #if defined SCREEN_RAINDROPS && defined OVERWORLD_SHADER
    if (rainStrength > 0.02 && isEyeInWater == 0) {
      float outdoors = smoothstep(140.0, 225.0, float(eyeBrightnessSmooth.y));
      vec3 viewForward = mat3(gbufferModelViewInverse) * vec3(0.0, 0.0, -1.0);
      COLOR = applyScreenRaindrops(colortex7, texcoord, COLOR, frameTimeCounter, rainStrength, aspectRatio, outdoors, viewForward.y);
    }
  #endif

  #if defined FROST_LENS_VIGNETTE && defined OVERWORLD_SHADER
    if (snowStorm > 0.02 && isEyeInWater == 0) {
      float frostOutdoors = smoothstep(120.0, 220.0, float(eyeBrightnessSmooth.y));
      COLOR = applyFrostLensVignette(colortex7, noisetex, texcoord, COLOR, snowStorm * frostOutdoors, aspectRatio);
    }
  #endif

  #if defined LOW_HEALTH_EFFECT || defined DAMAGE_TAKEN_EFFECT || defined WATER_ON_CAMERA_EFFECT  
    // for making the fun, more fun
    applyGameplayEffects(COLOR, texcoord, noise);
  #endif

  #ifdef LENS_CHROMATIC_ABERRATION
    vec2 caVec = texcoord - 0.5;
    float caEdge = dot(caVec, caVec);
    vec2 caShift = caVec * caEdge * 0.0042 * float(CHROMATIC_ABERRATION_STRENGTH);
    float caR = texture2D(colortex7, clamp(texcoord + caShift, vec2(0.001), vec2(0.999))).r;
    float caB = texture2D(colortex7, clamp(texcoord - caShift, vec2(0.001), vec2(0.999))).b;
    vec3 caCol = vec3(caR, COLOR.g, caB);
    COLOR = mix(COLOR, caCol, clamp(caEdge * 2.2, 0.0, 0.85));
  #endif

  #if defined DEEP_DARK_ATMOSPHERE && defined OVERWORLD_SHADER
    // Warden / Sculk Shrieker Darkness effect: atmospheric pulsing abyssal cyan-indigo vignette at screen edges
    if (darknessFactor > 0.01) {
      vec2 darkUV = texcoord * 2.0 - 1.0;
      float darkEdge = smoothstep(0.32, 1.45, dot(darkUV, darkUV));
      float heartbeat = 0.58 + 0.42 * pow(0.5 + 0.5 * sin(frameTimeCounter * 3.2), 2.0);
      vec3 wardenTint = vec3(0.02, 0.16, 0.24);
      COLOR = mix(COLOR, COLOR * 0.55 + wardenTint * 0.35, clamp(darkEdge * darknessFactor * heartbeat * 0.65 * float(DEEP_DARK_FOG_STRENGTH), 0.0, 0.65));
    }
  #endif

  #ifdef PHOTO_MODE_VIGNETTE
    vec2 vigUV = texcoord * 2.0 - 1.0;
    float vigDist = dot(vigUV, vigUV);
    COLOR *= clamp(1.0 - vigDist * 0.16 * float(VIGNETTE_STRENGTH), 0.35, 1.0);
  #endif

  #ifdef FILM_GRAIN
    float grainHash = fract(sin(dot(gl_FragCoord.xy + fract(frameTimeCounter * 17.3) * 256.0, vec2(12.9898, 78.233))) * 43758.5453);
    float grainLuma = dot(COLOR, vec3(0.299, 0.587, 0.114));
    float grainMask = 1.0 - smoothstep(0.65, 1.0, grainLuma) * 0.55;
    COLOR = clamp(COLOR + (grainHash - 0.5) * 0.038 * float(FILM_GRAIN_STRENGTH) * grainMask, 0.0, 1.0);
  #endif

  #ifdef CINEMA_LETTERBOX
    if (texcoord.y < 0.11 || texcoord.y > 0.89) {
      COLOR = vec3(0.0);
    }
  #endif
  
  #ifdef CAMERA_GRIDLINES
    doCameraGridLines(COLOR, texcoord);
  #endif

  #if DEBUG_VIEW == debug_SHADOWMAP

  vec2 shadowUV = texcoord * vec2(2.0, 1.0);

  if(shadowUV.x < 1.0 && shadowUV.y < 1.0 && hideGUI == 1)COLOR = texture2D(shadowcolor1,shadowUV).rgb;
  #endif


  gl_FragColor.rgb = COLOR;
}
