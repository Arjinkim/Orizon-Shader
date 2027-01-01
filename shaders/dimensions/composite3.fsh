#include "/lib/settings.glsl"
#include "/lib/lens_flare.glsl"
#include "/lib/god_rays.glsl"
#ifdef OVERWORLD_SHADER
  #include "/lib/rainbow.glsl"
#endif

flat varying vec3 zMults;

flat varying vec2 TAA_Offset;
flat varying vec3 WsunVec;

#ifdef OVERWORLD_SHADER
  flat varying vec3 skyGroundColor;
#endif

uniform sampler2D noisetex;
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;

#ifdef DISTANT_HORIZONS
uniform sampler2D dhDepthTex;
uniform sampler2D dhDepthTex1;
#endif

uniform sampler2D colortex0;
uniform sampler2D colortex1;
uniform sampler2D colortex2;
uniform sampler2D colortex3;
uniform sampler2D colortex5;
uniform sampler2D colortex6;
uniform sampler2D colortex7;
uniform sampler2D colortex8;
uniform sampler2D colortex9;
uniform sampler2D colortex10;
uniform sampler2D colortex11;
uniform sampler2D colortex12;
uniform sampler2D colortex13;
uniform sampler2D colortex14;
uniform sampler2D colortex15;
uniform vec2 texelSize;

uniform sampler2D colortex4;


uniform vec3 sunVec;
uniform float sunElevation;
uniform float frameTimeCounter;
uniform int frameCounter;
uniform float far;
uniform float near;
uniform float farPlane;
uniform float dhNearPlane;
uniform float dhFarPlane;

uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferModelView;
uniform mat4 gbufferPreviousModelView;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferPreviousProjection;
uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;

uniform int isEyeInWater;
uniform ivec2 eyeBrightnessSmooth;
uniform ivec2 eyeBrightness;
uniform float rainStrength;
uniform float lingeringWetness;
uniform float isDesertBiome;
uniform float isSnowBiome;
uniform float blindness;
uniform float darknessFactor;
uniform float darknessLightFactor;
uniform float caveDetection;

#include "/lib/waterBump.glsl"
#include "/lib/res_params.glsl"

#ifdef OVERWORLD_SHADER
  #include "/lib/sky_gradient.glsl"
  #include "/lib/lightning_stuff.glsl"
  #include "/lib/climate_settings.glsl"
  #define CLOUDS_INTERSECT_TERRAIN
	// #define CLOUDSHADOWSONLY
  // #include "/lib/volumetricClouds.glsl"
#endif



#define diagonal3(m) vec3((m)[0].x, (m)[1].y, m[2].z)
#define  projMAD(m, v) (diagonal3(m) * (v) + (m)[3].xyz)

float ld(float depth) {
    return 1.0 / (zMults.y - depth * zMults.z);		// (-depth * (far - near)) = (2.0 * near)/ld - far - near
}
float luma(vec3 color) {
	return dot(color,vec3(0.21, 0.72, 0.07));
}
vec3 toLinear(vec3 sRGB){
	return sRGB * (sRGB * (sRGB * 0.305306011 + 0.682171111) + 0.012522878);
}
vec3 toScreenSpace(vec3 p) {
	vec4 iProjDiag = vec4(gbufferProjectionInverse[0].x, gbufferProjectionInverse[1].y, gbufferProjectionInverse[2].zw);
    vec3 p3 = p * 2. - 1.;
    vec4 fragposition = iProjDiag * p3.xyzz + gbufferProjectionInverse[3];
    return fragposition.xyz / fragposition.w;
}

#include "/lib/DistantHorizons_projections.glsl"

float blueNoise(){
  return fract(texelFetch2D(noisetex, ivec2(gl_FragCoord.xy)%512, 0).a + 1.0/1.6180339887 * frameCounter);
}
vec4 blueNoise(vec2 coord){
  return texelFetch2D(colortex6, ivec2(coord )%512  , 0);
}
vec3 normVec (vec3 vec){
	return vec*inversesqrt(dot(vec,vec));
}

float interleaved_gradientNoise(){
	vec2 coord = gl_FragCoord.xy;
	float noise = fract(52.9829189*fract(0.06711056*coord.x + 0.00583715*coord.y));
	return noise;
}

float DH_ld(float dist) {
    float np = max(dhNearPlane, 0.1);
    float fp = max(dhFarPlane, 4096.0);
    return (2.0 * np) / max(fp + np - dist * (fp - np), 0.0001);
}
float DH_inv_ld (float lindepth){
    float np = max(dhNearPlane, 0.1);
    float fp = max(dhFarPlane, 4096.0);
    return -((2.0 * np / max(lindepth, 0.0001)) - fp - np) / max(fp - np, 0.0001);
}
float linearizeDepthFast(const in float depth, const in float near, const in float far) {
    float n = max(near, 0.05);
    float f = max(far, 128.0);
    return (n * f) / max(depth * (n - f) + f, 0.0001);
}
vec2 decodeVec2(float a){
    const vec2 constant1 = 65535. / vec2( 256., 65536.);
    const float constant2 = 256. / 255.;
    return fract( a * constant1 ) * constant2 ;
}
vec4 BilateralUpscale(sampler2D tex, sampler2D tex2, sampler2D depth, vec2 coord, float referenceDepth, inout float CLOUDALPHA){
	ivec2 scaling = ivec2(1.0/VL_RENDER_RESOLUTION);
	ivec2 posDepth  = ivec2(coord*VL_RENDER_RESOLUTION) * scaling;
	ivec2 posColor  = ivec2(coord*VL_RENDER_RESOLUTION);
 	ivec2 pos = ivec2(gl_FragCoord.xy*texelSize + 1);

	ivec2 getRadius[5] = ivec2[](
    ivec2(-1,-1),
	 	ivec2( 1, 1),
		ivec2(-1, 1),
		ivec2( 1,-1),
		ivec2( 0, 0)
  );

	#ifdef DISTANT_HORIZONS
		float diffThreshold = 0.01;
	#else
		float diffThreshold = zMults.x;
	#endif

	vec4 RESULT = vec4(0.0);
	float SUM = 0.0;

	for (int i = 0; i < 5; i++) {
		
		ivec2 radius = getRadius[i];

		#ifdef DISTANT_HORIZONS
			float offsetDepth = sqrt(texelFetch2D(depth, posDepth + radius * scaling + pos * scaling,0).a/65000.0);
		#else
			float offsetDepth = ld(texelFetch2D(depth, posDepth + radius * scaling + pos * scaling, 0).r);
		#endif

		float EDGES = abs(offsetDepth - referenceDepth) < diffThreshold ? 1.0 : 1e-5;
		
		RESULT += texelFetch2D(tex, posColor + radius + pos, 0) * EDGES;

    #if defined OVERWORLD_SHADER && defined CLOUDS_INTERSECT_TERRAIN
	    CLOUDALPHA += texelFetch2D(tex2, posColor + radius + pos, 0).x * EDGES;
    #endif
		
    SUM += EDGES;
	}

  #if defined OVERWORLD_SHADER && defined CLOUDS_INTERSECT_TERRAIN
   CLOUDALPHA = CLOUDALPHA / SUM;
  #endif

	return RESULT / SUM;
}

vec3 decode (vec2 encn){
    vec3 n = vec3(0.0);
    encn = encn * 2.0 - 1.0;
    n.xy = abs(encn);
    n.z = 1.0 - n.x - n.y;
    n.xy = n.z <= 0.0 ? (1.0 - n.yx) * sign(encn) : encn;
    return clamp(normalize(n.xyz),-1.0,1.0);
}


vec3 worldToView(vec3 worldPos) {
    vec4 pos = vec4(worldPos, 0.0);
    pos = gbufferModelView * pos;
    return pos.xyz;
}
vec3 viewToWorld(vec3 viewPosition) {
    vec4 pos;
    pos.xyz = viewPosition;
    pos.w = 0.0;
    pos = gbufferModelViewInverse * pos;
    return pos.xyz;
}

/// thanks stackoverflow https://stackoverflow.com/questions/944713/help-with-pixel-shader-effect-for-brightness-and-contrast#3027595
void applyContrast(inout vec3 color, float contrast){
  color = ((color - 0.5) * max(contrast, 0.0)) + 0.5;
}

void ApplyDistortion(inout vec2 Texcoord, vec2 TangentNormals, float lineardistance, bool isTranslucentEntity){

  vec2 UnalteredTexcoord = Texcoord;
  
  float refractionStrength = isTranslucentEntity ? 0.25 : 1.0 ;

  // Texcoord = abs(Texcoord + (TangentNormals * clamp((ld(depths.x) - ld(depths.y)) * 0.5,0.0,0.15)) * RENDER_SCALE * refractionStrength );
  Texcoord = abs(Texcoord + (TangentNormals * mix(0.01, 0.1, pow(clamp(1.0-lineardistance/(32*4),0.0,1.0),2))) * RENDER_SCALE * refractionStrength );

  float DistortedAlpha = decodeVec2(texture2D(colortex11,Texcoord).b).g;
  // float DistortedAlpha = decodeVec2(texelFetch2D(colortex11,ivec2(Texcoord/texelSize),0).b).g;
  // float DistortedAlpha = texelFetch2D(colortex2,ivec2(Texcoord/texelSize),0).a;
  
  Texcoord = mix(Texcoord, UnalteredTexcoord,  min(max(0.1-DistortedAlpha,0.0) * 1000.0,1.0)); // remove distortion on non-translucents
}

uniform int dhRenderDistance;
uniform float eyeAltitude;

void main() {
  /* DRAWBUFFERS:73 */

	////// --------------- SETUP STUFF --------------- //////
  vec2 texcoord = gl_FragCoord.xy*texelSize;

  float z = texture2D(depthtex0,texcoord).x;
  float z2 = texture2D(depthtex1,texcoord).x;
  float frDepth = ld(z);

	float swappedDepth = z;

	#ifdef DISTANT_HORIZONS
    float DH_depth0 = texture2D(dhDepthTex,texcoord).x;
    float DH_depth1 = texture2D(dhDepthTex1,texcoord).x;

		float depthOpaque = z;
		float depthOpaqueL = linearizeDepthFast(depthOpaque, near, farPlane);
		
		float dhDepthOpaque = DH_depth0;
		float dhDepthOpaqueL = linearizeDepthFast(dhDepthOpaque, dhNearPlane, dhFarPlane);
	  if (depthOpaque >= 1.0 || (dhDepthOpaqueL < depthOpaqueL && dhDepthOpaque > 0.0)){
		  depthOpaque = dhDepthOpaque;
		  depthOpaqueL = dhDepthOpaqueL;
		}

		swappedDepth = depthOpaque;

	#else
		float DH_depth0 = 0.0;
    float DH_depth1 = 0.0;
	#endif

	vec3 fragpos = toScreenSpace_DH(texcoord/RENDER_SCALE-vec2(TAA_Offset)*texelSize*0.5, z, DH_depth0);
  
	// vec3 fragpos = toScreenSpace(vec3(texcoord/RENDER_SCALE-vec2(TAA_Offset)*texelSize*0.5,z));
	vec3 p3 = mat3(gbufferModelViewInverse) * fragpos + gbufferModelViewInverse[3].xyz;
	vec3 np3 = normVec(p3);

  float linearDistance = length(p3);
  float linearDistance_cylinder = length(p3.xz);

	float lightleakfix = clamp(pow(eyeBrightnessSmooth.y/240.,2) ,0.0,1.0);
	float lightleakfixfast = clamp(eyeBrightness.y/240.,0.0,1.0);

	////// --------------- UNPACK OPAQUE GBUFFERS --------------- //////
	// float opaqueMasks = decodeVec2(texture2D(colortex1,texcoord).a).y;
	// bool isOpaque_entity = abs(opaqueMasks-0.45) < 0.01;

	////// --------------- UNPACK TRANSLUCENT GBUFFERS --------------- //////
	vec4 data = texelFetch2D(colortex11,ivec2(gl_FragCoord.xy),0);
	vec4 unpack0 = vec4(decodeVec2(data.r),decodeVec2(data.g));
	vec4 unpack1 = vec4(decodeVec2(data.b),0,0) ;
	
	vec4 albedo = vec4(unpack0.ba,unpack1.rg);
	vec2 tangentNormals = unpack0.xy*2.0-1.0;
  if(albedo.a < 0.01) tangentNormals = vec2(0.0);

  vec4 TranslucentShader = texture2D(colortex2, texcoord);

	////// --------------- UNPACK MISC --------------- //////
	// 1.0 = water mask
	// 0.9 = entity mask
	// 0.8 = reflective entities
	// 0.7 = reflective blocks
  float translucentMasks = texture2D(colortex7, texcoord).a;

	bool isWater = translucentMasks > 0.99;
	bool isReflectiveEntity = abs(translucentMasks - 0.8) < 0.01;
	bool isReflective = abs(translucentMasks - 0.7) < 0.01 || isWater || isReflectiveEntity;
	bool isEntity = abs(translucentMasks - 0.9) < 0.01 || isReflectiveEntity;

  ////// --------------- get volumetrics


  #if defined OVERWORLD_SHADER && defined CLOUDS_INTERSECT_TERRAIN 
    float cloudAlpha = 0.0;
  #else
    float cloudAlpha = 1.0;
  #endif

  #ifdef DISTANT_HORIZONS
    vec4 vl = BilateralUpscale(colortex0, colortex14, colortex12, gl_FragCoord.xy - 1.5, sqrt(texture2D(colortex12,texcoord).a/65000.0), cloudAlpha);
  #else
    vec4 vl = BilateralUpscale(colortex0, colortex14, depthtex0, gl_FragCoord.xy - 1.5, frDepth,cloudAlpha);
  #endif

  float bloomyFogMult = 1.0;

  ////// --------------- distort texcoords as a refraction effect
  vec2 refractedCoord = texcoord;

  #ifdef Refraction
    if (!isEntity) ApplyDistortion(refractedCoord, tangentNormals, linearDistance, isEntity);
  #endif
  
  ////// --------------- MAIN COLOR BUFFER
  vec3 color = texture2D(colortex3, refractedCoord).rgb;

  // #if defined BorderFog && defined OVERWORLD_SHADER
    
  //   #ifdef DISTANT_HORIZONS
  //   	float fog = smoothstep(1.0, 0.0, min(max(1.0 - linearDistance_cylinder / dhRenderDistance,0.0)*3.0,1.0)   );
  //   #else
  //   	float fog = smoothstep(1.0, 0.0, min(max(1.0 - linearDistance_cylinder / far,0.0)*3.0,1.0)   );
  //   #endif

  //   fog *= exp(-10.0 * pow(clamp(np3.y,0.0,1.0)*4.0,2.0));

  //   fog *= (1.0-caveDetection);

  //   if(swappedDepth >= 1.0 || isEyeInWater != 0) fog = 0.0;

  //   #ifdef SKY_GROUND
  //     vec3 borderFogColor = skyGroundColor;
  //   #else
  //     vec3 borderFogColor = skyFromTex(np3, colortex4)/30.0;
  //   #endif

  //   color.rgb = mix(color.rgb, borderFogColor, fog);
  // #else
    float fog = 0.0;
  // #endif

  ////// --------------- BLEND TRANSLUCENT GBUFFERS 
  //////////// and do border fog on opaque and translucents
  // apply block breaking effect.
  if(albedo.a > 0.01 && !isWater && TranslucentShader.a <= 0.0 && !isEntity) color = mix(color*6.0, color, luma(albedo.rgb)) * albedo.rgb;

  if (TranslucentShader.a > 0.0){
    #ifdef Glass_Tint
      if(!isWater && !isEntity) color *= mix(normalize(albedo.rgb+0.0001)*0.9+0.1, vec3(1.0), max(fog, min(max(0.1-albedo.a,0.0) * 1000.0,1.0))) ;
    #endif

    #ifdef BorderFog
      TranslucentShader = mix(TranslucentShader, vec4(0.0), fog);
    #endif
    
    color *= (1.0-TranslucentShader.a);
    color += TranslucentShader.rgb*10.0; 
  }

////// --------------- VARIOUS FOG EFFECTS (behind volumetric fog)
//////////// blindness, nightvision, liquid fogs and misc fogs

#if defined OVERWORLD_SHADER && defined CAVE_FOG
    if (isEyeInWater == 0 && eyeAltitude < 1500){

      vec3 cavefogCol = vec3(CaveFogColor_R, CaveFogColor_G, CaveFogColor_B);

      #ifdef PER_BIOME_ENVIRONMENT
        BiomeFogColor(cavefogCol);
      #endif

      #ifdef DEEP_DARK_ATMOSPHERE
        float deepDarkDepth = smoothstep(12.0, -36.0, cameraPosition.y);
        if (deepDarkDepth > 0.01) {
          float abyssPulse = 0.88 + 0.12 * sin(frameTimeCounter * 0.85);
          vec3 deepDarkFogCol = vec3(0.010, 0.042, 0.068) * abyssPulse;
          cavefogCol = mix(cavefogCol, deepDarkFogCol, clamp(deepDarkDepth * 0.78 * float(DEEP_DARK_FOG_STRENGTH), 0.0, 0.92));

          // Soft volumetric-integrated Ancient City low mist (no hard horizontal cutoff, gentle additive scatter)
          if (cameraPosition.y < -15.0 && z < 1.0) {
            vec3 mistWorldPos = p3 + cameraPosition;
            float avgRayY = mix(cameraPosition.y, mistWorldPos.y, 0.55);
            float heightFalloff = exp(-max(avgRayY + 50.0, 0.0) * 0.055);
            float mistDist = (1.0 - exp(-linearDistance * 0.018)) * smoothstep(3.0, 18.0, linearDistance);
            float mistDrift = 0.78 + 0.22 * sin(mistWorldPos.x * 0.07 + frameTimeCounter * 0.30) * cos(mistWorldPos.z * 0.07 - frameTimeCounter * 0.24);
            float floorMistAmt = clamp(heightFalloff * mistDist * mistDrift * caveDetection * float(DEEP_DARK_FOG_STRENGTH), 0.0, 1.0);
            vec3 floorMistCol = vec3(0.0020, 0.0085, 0.0135) * abyssPulse;
            color.rgb += floorMistCol * floorMistAmt;
          }
        }
      #endif

      cavefogCol *= 1.0-pow(1.0-pow(1.0 - max(1.0 - linearDistance/far,0.0),2.0),CaveFogFallOff);
      cavefogCol *= exp(-7.0*clamp(normalize(np3).y*0.5+0.5,0.0,1.0)) * 0.999 + 0.001;

      #ifdef CAVE_FOG_DARKEN_SKY 
  	    float skyhole = pow(clamp(1.0-pow(max(np3.y - 0.6,0.0)*5.0,2.0),0.0,1.0),2);
        color.rgb = mix(color.rgb + cavefogCol * caveDetection, cavefogCol, z >= 1.0 ? skyhole * caveDetection : 0.0);
      #else
        color.rgb += cavefogCol * caveDetection;
      #endif
    }
#endif

#if defined OVERWORLD_SHADER && defined DESERT_SANDSTORM_FX
    if (isEyeInWater == 0 && sandStorm > 0.02 && caveDetection < 0.85) {
      float dustDepth = 1.0 - exp(-linearDistance * (0.018 * sandStorm * float(SANDSTORM_PARTICLE_DENSITY)));
      float dustStrength = clamp(dustDepth * sandStorm * (1.0 - caveDetection) * 0.52, 0.0, 0.65);
      vec3 dustColor = vec3(0.42, 0.27, 0.12) * max(luma(color.rgb) * 0.45 + 0.18, 0.14);
      color.rgb = mix(color.rgb, dustColor, dustStrength);
    }
#endif

#ifdef END_SHADER
  // Orizon Original End: Bliss worldspace purple vortex orb removed for a pure deep-space horizon.
#endif


////// --------------- underwater fog
  if (isEyeInWater == 1){
    float dirtAmount = Dirt_Amount + 0.01;
    vec3 waterEpsilon = vec3(Water_Absorb_R, Water_Absorb_G, Water_Absorb_B);
    vec3 dirtEpsilon = vec3(Dirt_Absorb_R, Dirt_Absorb_G, Dirt_Absorb_B);
    vec3 totEpsilon = dirtEpsilon*dirtAmount + waterEpsilon;

    vec3 absorbColor = exp(-totEpsilon*linearDistance);
    vec3 maxAbsorb = exp(-8.0 * totEpsilon);

    #ifdef OVERWORLD_SHADER
    
      linearDistance = length(vec3(p3.x,max(-p3.y,0.0),p3.z));
      float fogfade =  exp(-0.001*(linearDistance*linearDistance));
      #ifdef DEEP_OCEAN_TINT
        float oceanDepthTint = smoothstep(58.0, 26.0, cameraPosition.y);
        vec3 depthTintMult = mix(vec3(1.0), vec3(0.28, 0.56, 0.94), oceanDepthTint * 0.72);
        maxAbsorb *= depthTintMult;
        fogfade = exp(-mix(0.001, 0.00165, oceanDepthTint) * (linearDistance * linearDistance));
      #endif
      vec3 thresholdAbsorbedColor = mix(maxAbsorb, absorbColor, clamp(dot(absorbColor,vec3(0.33333)),0.0,1.0));
      color.rgb = mix(vec3(1.0) * clamp(WsunVec.y,0,1) * pow(normalize(np3).y*0.3+0.7,1.5) * maxAbsorb, color.rgb * thresholdAbsorbedColor, clamp(fogfade,0.0,1.0));
    
    #else
   
      color.rgb *= absorbColor;
      
    #endif
    
    bloomyFogMult *= 0.4;
  }

////// --------------- BLEND FOG INTO SCENE
//////////// apply VL fog over opaque and translucents

  float cloudOcc = clamp(cloudAlpha, 0.0, 1.0);
  color *= vl.a * cloudOcc;
  color += vl.rgb;
  bloomyFogMult *= mix(vl.a,vl.a*0.5 + 0.5, rainStrength);

////// --------------- atmospheric rainbow (in front of clouds & distant mist, behind close terrain & rain)
  #if defined OVERWORLD_SHADER && defined DYNAMIC_RAINBOWS
    if (isEyeInWater == 0) {
      float rainbowDepthFade = swappedDepth >= 1.0 ? 1.0 : smoothstep(45.0, 220.0, linearDistance);
      float rainbowOpenAir = (1.0 - caveDetection) * lightleakfix;
      applyDynamicRainbow(
        color,
        np3,
        WsunVec,
        rainStrength,
        lingeringWetness,
        isDesertBiome,
        isSnowBiome,
        rainbowDepthFade * rainbowOpenAir
      );
    }
  #endif
  
////// --------------- VARIOUS FOG EFFECTS (in front of volumetric fog)
//////////// blindness, nightvision, liquid fogs and misc fogs

////// --------------- dedicated weather overlay (rain & snow in front of clouds, fog, water & terrain)
  #ifdef OVERWORLD_SHADER
    vec4 weatherTex = texture2D(colortex9, texcoord);
    float rainDrops = clamp(weatherTex.a, 0.0, 1.0);
    if (rainDrops > 0.001 && isEyeInWater == 0) {
      color *= (1.0 - rainDrops);
      color += weatherTex.rgb * 4.0;
      bloomyFogMult *= clamp(1.0 - pow(rainDrops * 5.0, 2.0), 0.0, 1.0);
    }
  #endif
  
////// --------------- lava.
  if (isEyeInWater == 2){
    color.rgb = vec3(4.0,0.5,0.1);
  }

///////// --------------- powdered snow
  if (isEyeInWater == 3){
    color.rgb = mix(color.rgb,vec3(10,15,20),clamp(linearDistance*0.5,0.,1.));
    bloomyFogMult = 0.0;
  }

////// --------------- blidnesss
  color.rgb *= mix(1.0,clamp( exp(pow(linearDistance*(blindness*0.2),2) * -5),0.,1.)   ,    blindness);

//////// --------------- darkness effect
  color.rgb *= mix(1.0, (1.0-darknessLightFactor*2.0) * clamp(1.0-pow(length(fragpos)*(darknessFactor*0.07),2.0),0.0,1.0), darknessFactor);
  
////// --------------- FINALIZE
  #ifdef display_LUT
    vec3 thingy = texelFetch2D(colortex4,ivec2(gl_FragCoord.xy),0).rgb / 30;

    if(luma(thingy) > 0.0){
      color.rgb =  thingy;
      vl.a = 1.0;
    }
  #endif
  
  // if(texcoord.x > 0.5 )color.rgb = skyCloudsFromTex(np3, colortex4).rgb/30.0;

  #if (defined CINEMATIC_LENS_FLARE || defined GOLDEN_HOUR_GOD_RAYS) && defined OVERWORLD_SHADER
  vec4 sunClip = gbufferProjection * vec4(sunVec, 1.0);
  if (sunClip.w > 0.0 && sunVec.z < 0.0) {
      vec2 sunScreen = (sunClip.xy / sunClip.w) * 0.5 + 0.5;
      if (sunScreen.x >= -0.25 && sunScreen.x <= 1.25 && sunScreen.y >= -0.25 && sunScreen.y <= 1.25) {
          #ifdef GOLDEN_HOUR_GOD_RAYS
              color.rgb += renderGoldenHourGodRays(depthtex0, texcoord, sunScreen, sunElevation, rainStrength, interleaved_gradientNoise());
          #endif
          #ifdef CINEMATIC_LENS_FLARE
              if (isEyeInWater == 0 && sunElevation > 0.0 && rainStrength < 0.67 && sunScreen.x >= -0.10 && sunScreen.x <= 1.10 && sunScreen.y >= -0.10 && sunScreen.y <= 1.10) {
                  // Smooth 3x3 occlusion kernel (incl. Distant Horizons) prevents binary 0/1 flashing from TAA jitter or waving leaves
                  float sunOnScreen = smoothstep(-0.08, 0.04, sunScreen.x) * smoothstep(1.08, 0.96, sunScreen.x)
                                    * smoothstep(-0.08, 0.04, sunScreen.y) * smoothstep(1.08, 0.96, sunScreen.y);
                  float sunVisibleAccum = 0.0;
                  vec2 occStep = texelSize * 4.0;
                  for (int ox = -1; ox <= 1; ox++) {
                      for (int oy = -1; oy <= 1; oy++) {
                          vec2 occUV = clamp(sunScreen + vec2(float(ox), float(oy)) * occStep, vec2(0.002), vec2(0.998));
                          float d0 = texture2D(depthtex0, occUV).r;
                          bool skyClear = d0 >= 0.9999;
                          #ifdef DISTANT_HORIZONS
                              float dDH = texture2D(dhDepthTex, occUV).r;
                              skyClear = skyClear && (dDH >= 0.9999);
                          #endif
                          sunVisibleAccum += skyClear ? 1.0 : 0.0;
                      }
                  }
                  float sunNotOccluded = (sunVisibleAccum / 9.0) * sunOnScreen;
                  float aspect = texelSize.x > 0.0 ? (texelSize.y / texelSize.x) : 1.7777;
                  float daySunMask = smoothstep(0.0, 0.08, sunElevation);
                  float sunVis = sunNotOccluded * daySunMask * clamp(WsunVec.y * 2.0, 0.0, 1.0) * (1.0 - rainStrength * 1.5);
                  color.rgb += renderCinematicLensFlare(texcoord, sunScreen, sunVis, aspect);
              }
          #endif
      }
  }
  #endif

  gl_FragData[0].r = bloomyFogMult; // pass fog alpha so bloom can do bloomy fog
  gl_FragData[1].rgb = clamp(color.rgb, 0.0,68000.0);
  // gl_FragData[1].rgb =  vec3(tangentNormals.xy,0.0)  ;
  // gl_FragData[1].rgb =  vec3(1.0) * ld(    (data.a > 0.0 ? data.a : texture2D(depthtex0, texcoord).x   )              )   ;
  // gl_FragData[1].rgb = gl_FragData[1].rgb * (1.0-TranslucentShader.a) + TranslucentShader.rgb*10.0;
  // gl_FragData[1].rgb = 1-(texcoord.x > 0.5 ? vec3(TranslucentShader.a) : vec3(data.a));

}