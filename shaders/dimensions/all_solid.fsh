#extension GL_ARB_shader_texture_lod : enable

#include "/lib/settings.glsl"
#include "/lib/blocks.glsl"
#include "/lib/entities.glsl"
#include "/lib/items.glsl"

flat varying int NameTags;

#if defined HAND || defined ENTITIES
#undef POM
#endif

#ifndef USE_LUMINANCE_AS_HEIGHTMAP
#ifndef MC_NORMAL_MAP
#undef POM
#endif
#endif

#ifdef POM
#define MC_NORMAL_MAP
#endif


varying float VanillaAO;

const float mincoord = 1.0/4096.0;
const float maxcoord = 1.0-mincoord;

const float MAX_OCCLUSION_DISTANCE = MAX_DIST;
const float MIX_OCCLUSION_DISTANCE = MAX_DIST*0.9;
const int   MAX_OCCLUSION_POINTS   = MAX_ITERATIONS;

uniform vec2 texelSize;
uniform int framemod8;

// #ifdef POM
varying vec4 vtexcoordam; // .st for add, .pq for mul
varying vec4 vtexcoord;

vec2 dcdx = dFdx(vtexcoord.st*vtexcoordam.pq)*exp2(Texture_MipMap_Bias);
vec2 dcdy = dFdy(vtexcoord.st*vtexcoordam.pq)*exp2(Texture_MipMap_Bias);
// #endif

#include "/lib/res_params.glsl"
varying vec4 lmtexcoord;

varying vec4 color;

uniform float far;


uniform float wetness;
varying vec4 normalMat;


#ifdef MC_NORMAL_MAP
	uniform sampler2D normals;
	varying vec4 tangent;
	varying vec3 FlatNormals;
#endif


uniform sampler2D specular;



uniform sampler2D texture;
uniform sampler2D colortex1;//albedo(rgb),material(alpha) RGBA16
uniform float frameTimeCounter;
uniform int frameCounter;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelView;
uniform mat4 gbufferProjection;
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform float rainStrength;
uniform sampler2D noisetex;//depth
uniform sampler2D depthtex0;

#include "/lib/ore_materials.glsl"
#include "/lib/rain_ripples.glsl"


uniform vec4 entityColor;

// in vec3 velocity;

flat varying float blockID;

flat varying float SSSAMOUNT;
flat varying float EMISSIVE;
flat varying int LIGHTNING;
flat varying int PORTAL;
flat varying int SIGN;


flat varying float HELD_ITEM_BRIGHTNESS;
uniform float noPuddleAreas;
uniform float lingeringWetness;
uniform float lingeringSnow;


// float interleaved_gradientNoise(){
// 	return fract(52.9829189*fract(0.06711056*gl_FragCoord.x + 0.00583715*gl_FragCoord.y)+frameTimeCounter*51.9521);
// }
float interleaved_gradientNoise_temporal(){
	return fract(52.9829189*fract(0.06711056*gl_FragCoord.x + 0.00583715*gl_FragCoord.y)+frameTimeCounter*51.9521);
}
float interleaved_gradientNoise(){
	vec2 coord = gl_FragCoord.xy;
	float noise = fract(52.9829189*fract(0.06711056*coord.x + 0.00583715*coord.y));
	return noise;
}
float blueNoise(){
  return fract(texelFetch2D(noisetex, ivec2(gl_FragCoord.xy)%512, 0).a + 1.0/1.6180339887 * frameCounter);
}
float R2_dither(){
	vec2 alpha = vec2(0.75487765, 0.56984026);
	return fract(alpha.x * gl_FragCoord.x + alpha.y * gl_FragCoord.y + 1.0/1.6180339887 * frameCounter) ;
}

mat3 inverseMatrix(mat3 m) {
  float a00 = m[0][0], a01 = m[0][1], a02 = m[0][2];
  float a10 = m[1][0], a11 = m[1][1], a12 = m[1][2];
  float a20 = m[2][0], a21 = m[2][1], a22 = m[2][2];

  float b01 = a22 * a11 - a12 * a21;
  float b11 = -a22 * a10 + a12 * a20;
  float b21 = a21 * a10 - a11 * a20;

  float det = a00 * b01 + a01 * b11 + a02 * b21;

  return mat3(b01, (-a22 * a01 + a02 * a21), (a12 * a01 - a02 * a11),
              b11, (a22 * a00 - a02 * a20), (-a12 * a00 + a02 * a10),
              b21, (-a21 * a00 + a01 * a20), (a11 * a00 - a01 * a10)) / det;
}

vec3 viewToWorld(vec3 viewPosition) {
    vec4 pos;
    pos.xyz = viewPosition;
    pos.w = 0.0;
    pos = gbufferModelViewInverse * pos;
    return pos.xyz;
}
vec3 worldToView(vec3 worldPos) {
    vec4 pos = vec4(worldPos, 0.0);
    pos = gbufferModelView * pos;
    return pos.xyz;
}
vec4 encode (vec3 n, vec2 lightmaps){
	n.xy = n.xy / dot(abs(n), vec3(1.0));
	n.xy = n.z <= 0.0 ? (1.0 - abs(n.yx)) * sign(n.xy) : n.xy;
    vec2 encn = clamp(n.xy * 0.5 + 0.5,-1.0,1.0);
	
    return vec4(encn,vec2(lightmaps.x,lightmaps.y));
}

//encoding by jodie
float encodeVec2(vec2 a){
    const vec2 constant1 = vec2( 1., 256.) / 65535.;
    vec2 temp = floor( a * 255. );
	return temp.x*constant1.x+temp.y*constant1.y;
}
float encodeVec2(float x,float y){
    return encodeVec2(vec2(x,y));
}

#ifdef MC_NORMAL_MAP
	vec3 applyBump(mat3 tbnMatrix, vec3 bump, float puddle_values){
		float bumpmult = clamp(puddle_values,0.0,1.0);
		bump = bump * vec3(bumpmult, bumpmult, bumpmult) + vec3(0.0f, 0.0f, 1.0f - bumpmult);
		return normalize(bump*tbnMatrix);
	}
#endif


#define diagonal3(m) vec3((m)[0].x, (m)[1].y, m[2].z)
#define  projMAD(m, v) (diagonal3(m) * (v) + (m)[3].xyz)

vec3 toScreenSpace(vec3 p) {
	vec4 iProjDiag = vec4(gbufferProjectionInverse[0].x, gbufferProjectionInverse[1].y, gbufferProjectionInverse[2].zw);
    vec3 p3 = p * 2. - 1.;
    vec4 fragposition = iProjDiag * p3.xyzz + gbufferProjectionInverse[3];
    return fragposition.xyz / fragposition.w;
}
vec3 toClipSpace3(vec3 viewSpacePosition) {
    return projMAD(gbufferProjection, viewSpacePosition) / -viewSpacePosition.z * 0.5 + 0.5;
}

#ifdef POM
	vec4 readNormal(in vec2 coord)
	{
		return texture2DGradARB(normals,fract(coord)*vtexcoordam.pq+vtexcoordam.st,dcdx,dcdy);
	}
	vec4 readTexture(in vec2 coord)
	{
		return texture2DGradARB(texture,fract(coord)*vtexcoordam.pq+vtexcoordam.st,dcdx,dcdy);
	}
#endif


float luma(vec3 color) {
	return dot(color,vec3(0.21, 0.72, 0.07));
}


vec3 toLinear(vec3 sRGB){
	return sRGB * (sRGB * (sRGB * 0.305306011 + 0.682171111) + 0.012522878);
}


const vec2[8] offsets = vec2[8](vec2(1./8.,-3./8.),
									vec2(-1.,3.)/8.,
									vec2(5.0,1.)/8.,
									vec2(-3,-5.)/8.,
									vec2(-5.,5.)/8.,
									vec2(-7.,-1.)/8.,
									vec2(3,7.)/8.,
									vec2(7.,-7.)/8.);


uniform float near;


float ld(float dist) {
    return (2.0 * near) / (far + near - dist * (far - near));
}


vec4 readNoise(in vec2 coord){
	// return texture2D(noisetex,coord*vtexcoordam.pq+vtexcoord.st);
		return texture2DGradARB(noisetex,coord*vtexcoordam.pq + vtexcoordam.st,dcdx,dcdy);
}
float EndPortalEffect(
	inout vec4 ALBEDO,
	vec3 FragPos,
	vec3 WorldPos,
	mat3 tbnMatrix
){	

	int maxdist = 25;
	int quality = 35;

	vec3 viewVec = normalize(tbnMatrix*FragPos);
	if ( viewVec.z < 0.0 && length(FragPos) < maxdist) {
		float endportalGLow = 0.0;
		float Depth = 0.3;
		vec3 interval = (viewVec.xyz /-viewVec.z/quality*Depth) * (0.7 + (blueNoise()-0.5)*0.1);

		vec3 coord = vec3(WorldPos.xz , 1.0);
		coord += interval;

		for (int loopCount = 0; (loopCount < quality) && (1.0 - Depth + Depth * ( 1.0-readNoise(coord.st).r - readNoise(-coord.st*3).b*0.2 ) ) < coord.p  && coord.p >= 0.0; ++loopCount) {
			coord = coord+interval ; 
			endportalGLow += (0.3/quality);
		}

  		ALBEDO.rgb = vec3(0.5,0.75,1.0) * sqrt(endportalGLow);

		return clamp(pow(endportalGLow*3.5,3),0,1);
	}
}

float bias(){
	// return (Texture_MipMap_Bias + (blueNoise()-0.5)*0.5) - (1.0-RENDER_SCALE.x) * 2.0;
	return Texture_MipMap_Bias - (1.0-RENDER_SCALE.x) * 2.0;
}
vec4 texture2D_POMSwitch(
	sampler2D sampler, 
	vec2 lightmapCoord,
	vec4 dcdxdcdy, 
	bool ifPOM,
	float LOD
){
	if(ifPOM){
		return texture2DGradARB(sampler, lightmapCoord, dcdxdcdy.xy, dcdxdcdy.zw);
	}else{
		return texture2D(sampler, lightmapCoord, LOD);
	}
}

uniform vec3 eyePosition;

//////////////////////////////VOID MAIN//////////////////////////////
//////////////////////////////VOID MAIN//////////////////////////////
//////////////////////////////VOID MAIN//////////////////////////////
//////////////////////////////VOID MAIN//////////////////////////////
//////////////////////////////VOID MAIN//////////////////////////////

#if defined HAND || defined ENTITIES || defined BLOCKENTITIES
	/* RENDERTARGETS:1,8,15,2 */
#else
	/* RENDERTARGETS:1,8,15 */
#endif

void main() {
	
	bool ifPOM = false;

	#ifdef POM
		ifPOM = true;
	#endif

	if(SIGN > 0) ifPOM = false;

	vec3 normal = normalMat.xyz;

	#ifdef MC_NORMAL_MAP
		vec3 tangent2 = normalize(cross(tangent.rgb,normal)*tangent.w);
		mat3 tbnMatrix = mat3(tangent.x, tangent2.x, normal.x,
							  tangent.y, tangent2.y, normal.y,
							  tangent.z, tangent2.z, normal.z);
	#endif

	vec2 tempOffset = offsets[framemod8];

	vec3 fragpos = toScreenSpace(gl_FragCoord.xyz*vec3(texelSize/RENDER_SCALE,1.0)-vec3(vec2(tempOffset)*texelSize*0.5,0.0));
	vec3 worldpos = mat3(gbufferModelViewInverse) * fragpos  + gbufferModelViewInverse[3].xyz + cameraPosition;

	float torchlightmap = lmtexcoord.z;

	#if defined Hand_Held_lights && !defined LPV_ENABLED
		#ifdef IS_IRIS
			vec3 playerCamPos = eyePosition;
		#else
			vec3 playerCamPos = cameraPosition;
		#endif

		if(HELD_ITEM_BRIGHTNESS > 0.0) torchlightmap = max(torchlightmap, HELD_ITEM_BRIGHTNESS * clamp( pow(max(1.0-length(worldpos-playerCamPos)/HANDHELD_LIGHT_RANGE,0.0),1.5),0.0,1.0));

		#ifdef HAND
			torchlightmap *= 0.9;
		#endif
	#endif
	
	float lightmap = clamp( (lmtexcoord.w-0.9) * 10.0,0.,1.);

	float rainfall = 0.0;
	float Puddle_shape = 0.0;
	float snowDusting = 0.0;
	
	#if defined Puddles && defined WORLD && !defined ENTITIES && !defined HAND
		float puddleWet = max(rainStrength, lingeringWetness);
		rainfall = puddleWet * noPuddleAreas * lightmap;

		float puddleNoise = texture2D(noisetex, worldpos.xz * (0.020 * Puddle_Size)).b;
		// Puddles naturally shrink from the edges inward as lingeringWetness evaporates after rain stops
		Puddle_shape = clamp(lightmap - exp(-15.0 * pow(puddleNoise * mix(0.65, 1.0, puddleWet), 5.0)), 0.0, 1.0);
		Puddle_shape *= clamp(viewToWorld(normal).y * 0.5 + 0.5, 0.0, 1.0);
		Puddle_shape *= puddleWet * noPuddleAreas;

		// In snowy biomes, snowfall leaves a powdery frost/snow coat that lingers & slowly melts after snow stops
		if (lingeringSnow > 0.01 && int(blockID) != 199) {
			float upFace = smoothstep(0.35, 0.85, viewToWorld(normal).y);
			float frostNoise = texture2D(noisetex, worldpos.xz * 0.045).g * 0.65 + texture2D(noisetex, worldpos.xz * 0.14).r * 0.35;
			float meltEdge = smoothstep(0.18, 0.82, frostNoise * 0.72 + lingeringSnow * 0.82 - 0.36);
			snowDusting = clamp(meltEdge * lingeringSnow * upFace * lightmap, 0.0, 0.88);
		}
	#endif

	
	vec2 adjustedTexCoord = lmtexcoord.xy;

#if defined POM && defined WORLD && !defined ENTITIES && !defined HAND
	// vec2 tempOffset=offsets[framemod8];
	adjustedTexCoord = fract(vtexcoord.st)*vtexcoordam.pq+vtexcoordam.st;
	// vec3 fragpos = toScreenSpace(gl_FragCoord.xyz*vec3(texelSize/RENDER_SCALE,1.0)-vec3(vec2(tempOffset)*texelSize*0.5,0.0));
	vec3 viewVector = normalize(tbnMatrix*fragpos);
	float dist = length(fragpos);

	float maxdist = MAX_OCCLUSION_DISTANCE;
	if(!ifPOM) maxdist = 0.0;

	gl_FragDepth = gl_FragCoord.z;
	if (dist < maxdist) {

		float depthmap = readNormal(vtexcoord.st).a;
		float used_POM_DEPTH = 1.0;

 		if ( viewVector.z < 0.0 && depthmap < 0.9999 && depthmap > 0.00001) {	
			float noise = blueNoise();
			#ifdef Adaptive_Step_length
				vec3 interval = (viewVector.xyz /-viewVector.z/MAX_OCCLUSION_POINTS * POM_DEPTH) * clamp(1.0-pow(depthmap,2),0.1,1.0);
				used_POM_DEPTH = 1.0;
			#else
				vec3 interval = viewVector.xyz /-viewVector.z/MAX_OCCLUSION_POINTS*POM_DEPTH;
			#endif
			vec3 coord = vec3(vtexcoord.st , 1.0);

			coord += interval * noise * used_POM_DEPTH;

			float sumVec = noise;
			for (int loopCount = 0; (loopCount < MAX_OCCLUSION_POINTS) && (1.0 - POM_DEPTH + POM_DEPTH * readNormal(coord.st).a  ) < coord.p  && coord.p >= 0.0; ++loopCount) {
				coord = coord + interval  * used_POM_DEPTH; 
				sumVec += used_POM_DEPTH; 
			}
	
			if (coord.t < mincoord) {
				if (readTexture(vec2(coord.s,mincoord)).a == 0.0) {
					coord.t = mincoord;
					discard;
				}
			}
			
			adjustedTexCoord = mix(fract(coord.st)*vtexcoordam.pq+vtexcoordam.st, adjustedTexCoord, max(dist-MIX_OCCLUSION_DISTANCE,0.0)/(MAX_OCCLUSION_DISTANCE-MIX_OCCLUSION_DISTANCE));

			vec3 truePos = fragpos + sumVec*inverseMatrix(tbnMatrix)*interval;

			gl_FragDepth = toClipSpace3(truePos).z;
		}
	}
#endif
	if(!ifPOM) adjustedTexCoord = lmtexcoord.xy;
	

	//////////////////////////////// 				////////////////////////////////
	////////////////////////////////	ALBEDO		////////////////////////////////
	//////////////////////////////// 				//////////////////////////////// 
	float textureLOD = bias();
	vec4 Albedo = texture2D_POMSwitch(texture, adjustedTexCoord.xy, vec4(dcdx,dcdy), ifPOM, textureLOD) * color;
	
	#if defined HAND
		if (Albedo.a < 0.1) discard;
	#endif

	if(LIGHTNING > 0) Albedo = vec4(1);

	// float ENDPORTAL_EFFECT = 0.0;
	// #ifndef ENTITIES
	// 	ENDPORTAL_EFFECT = PORTAL > 0 ? EndPortalEffect(Albedo, fragpos, worldpos, tbnMatrix) : 0;
	// #endif
	
	#ifdef WhiteWorld
		Albedo.rgb = vec3(0.5);
	#endif

		
	#ifdef AEROCHROME_MODE
		float gray = dot(Albedo.rgb, vec3(0.2, 1.0, 0.07));
		if (
			blockID == BLOCK_AMETHYST_BUD_MEDIUM || blockID == BLOCK_AMETHYST_BUD_LARGE || blockID == BLOCK_AMETHYST_CLUSTER 
			|| blockID == BLOCK_SSS_STRONG || blockID == BLOCK_SSS_WEAK
			|| blockID == BLOCK_GLOW_LICHEN || blockID == BLOCK_SNOW_LAYERS
			|| blockID >= 10 && blockID < 80
		) {
			// IR Reflective (Pink-red)
			Albedo.rgb = mix(vec3(gray), aerochrome_color, 0.7);
		}
		else if(blockID == BLOCK_GRASS) {
		// Special handling for grass block
			float strength = 1.0 - color.b;
			Albedo.rgb = mix(Albedo.rgb, aerochrome_color, strength);
		}
		#ifdef AEROCHROME_WOOL_ENABLED
			else if (blockID == BLOCK_SSS_WEAK_2 || blockID == BLOCK_CARPET) {
			// Wool
				Albedo.rgb = mix(Albedo.rgb, aerochrome_color, 0.3);
			}
		#endif
		else if(blockID == BLOCK_WATER || (blockID >= 300 && blockID < 400))
		{
		// IR Absorbsive? Dark.
			Albedo.rgb = mix(Albedo.rgb, vec3(0.01, 0.08, 0.15), 0.5);
		}
	#endif

	#ifdef ANIMATED_LAVA_CRUST
		float lavaVeinGlow = 0.0;
		#if !defined ENTITIES && !defined BLOCKENTITIES && !defined HAND
		if (int(blockID) == 199) {
			vec2 luv1 = worldpos.xz * 0.24 + vec2(frameTimeCounter * 0.035, -frameTimeCounter * 0.022);
			vec2 luv2 = worldpos.xz * 0.55 - vec2(frameTimeCounter * 0.028, frameTimeCounter * 0.040);
			float ln1 = texture2D(noisetex, luv1 * 0.12).r;
			float ln2 = texture2D(noisetex, luv2 * 0.12 + vec2(ln1 * 0.25)).g;
			float crustPattern = ln1 * 0.60 + ln2 * 0.40;
			// Cooling dark volcanic crust plates vs blazing white-gold molten veins
			float crustMask = smoothstep(0.56, 0.78, crustPattern);
			float hotVein   = smoothstep(0.46, 0.22, crustPattern);
			float pulse = 0.88 + 0.12 * sin(frameTimeCounter * 2.4 + ln1 * 9.0);
			vec3 crustCol = Albedo.rgb * vec3(0.28, 0.10, 0.05);
			vec3 hotCol   = mix(vec3(1.0, 0.52, 0.08), vec3(1.0, 0.86, 0.38), hotVein * 0.75);
			Albedo.rgb = mix(Albedo.rgb, crustCol, crustMask * 0.72);
			Albedo.rgb = mix(Albedo.rgb, hotCol, hotVein * 0.65 * pulse);
			Albedo.rgb = clamp(Albedo.rgb, 0.0, 1.0);
			lavaVeinGlow = clamp((0.48 + 0.50 * hotVein * pulse) * (1.0 - crustMask * 0.65), 0.0, 1.0);
		}
		#endif
	#endif

	#ifdef WORLD
		if (Albedo.a > 0.1) Albedo.a = normalMat.a;
		else Albedo.a = 0.0;
	#endif

	#ifdef HAND
		if (Albedo.a > 0.1){
			Albedo.a = 0.75;
			gl_FragData[3] = vec4(0.0);
		} else {
			Albedo.a = 1.0;
		}
	#endif
	#if defined PARTICLE_RENDERING_FIX && (defined ENTITIES || defined BLOCKENTITIES)
		gl_FragData[3] = vec4(0.0);
	#endif

	
	//////////////////////////////// 				////////////////////////////////
	////////////////////////////////	NORMAL		////////////////////////////////
	//////////////////////////////// 				//////////////////////////////// 

	#if defined WORLD && defined MC_NORMAL_MAP && !defined ENTITIES
		vec4 NormalTex = texture2D_POMSwitch(normals, adjustedTexCoord.xy, vec4(dcdx,dcdy), ifPOM,textureLOD).xyzw;
		
		#ifdef MATERIAL_AO
			Albedo.rgb *= NormalTex.b*0.5+0.5;
		#endif

		float Heightmap = 1.0 - NormalTex.w;

		NormalTex.xy = NormalTex.xy * 2.0-1.0;
		NormalTex.z = sqrt(max(1.0 - dot(NormalTex.xy, NormalTex.xy), 0.0));

		normal = applyBump(tbnMatrix, NormalTex.xyz,  1.0-Puddle_shape);

		#if defined Puddles && defined WORLD
			if (Puddle_shape > 0.05 && rainStrength > 0.05) {
				#ifdef RAIN_RIPPLES
					vec2 ripWave = getRainRippleNormal(worldpos.xz, frameTimeCounter, rainStrength, length(worldpos - cameraPosition)) * 0.22 * Puddle_shape;
					normal = normalize(normal + vec3(ripWave.x, 0.0, ripWave.y));
				#else
					vec2 ripUV = worldpos.xz * 1.6 + vec2(frameTimeCounter * 0.45, frameTimeCounter * 0.38);
					vec2 ripWave = (texture2D(noisetex, ripUV).rg - 0.5) * 0.12 * rainStrength * Puddle_shape;
					normal = normalize(normal + vec3(ripWave.x, 0.0, ripWave.y));
				#endif
			}
		#endif
	#endif

	#if defined WORLD && !defined MC_NORMAL_MAP && !defined ENTITIES && !defined HAND && defined AUTO_TEXTURE_NORMALS
		// Skip signs, foliage canopies (already lit by SSS + waxy sheen), and distant sub-pixel blocks (>26m)
		bool isAutoNormFoliage = (abs(normalMat.a - 0.55) < 0.01 || abs(normalMat.a - 0.60) < 0.01);
		if (SIGN == 0 && !isAutoNormFoliage && vtexcoordam.p > 1e-5 && vtexcoordam.q > 1e-5) {
			float autoNormDistSq = dot(fragpos, fragpos);
			if (autoNormDistSq < 676.0) { // 26.0^2
				float autoNormDist = sqrt(autoNormDistSq);
				float distFade = smoothstep(26.0, 4.0, autoNormDist) * (1.0 - Puddle_shape * 0.92);
				if (distFade > 0.01) {
					vec2 tileUV = fract(vtexcoord.st);
					float eps = 1.0 / 32.0;
					vec2 uvR = fract(tileUV + vec2(eps, 0.0)) * vtexcoordam.pq + vtexcoordam.st;
					vec2 uvL = fract(tileUV - vec2(eps, 0.0)) * vtexcoordam.pq + vtexcoordam.st;
					vec2 uvU = fract(tileUV + vec2(0.0, eps)) * vtexcoordam.pq + vtexcoordam.st;
					vec2 uvD = fract(tileUV - vec2(0.0, eps)) * vtexcoordam.pq + vtexcoordam.st;

					float hR = dot(texture2DGradARB(texture, uvR, dcdx, dcdy).rgb, vec3(0.299, 0.587, 0.114));
					float hL = dot(texture2DGradARB(texture, uvL, dcdx, dcdy).rgb, vec3(0.299, 0.587, 0.114));
					float hU = dot(texture2DGradARB(texture, uvU, dcdx, dcdy).rgb, vec3(0.299, 0.587, 0.114));
					float hD = dot(texture2DGradARB(texture, uvD, dcdx, dcdy).rgb, vec3(0.299, 0.587, 0.114));

					vec2 grad = vec2(hL - hR, hD - hU) * 1.45 * float(AUTO_NORMAL_STRENGTH) * distFade;
					grad = clamp(grad, vec2(-0.45), vec2(0.45));

					// Build view-space cotangent frame from screen-space derivatives
					vec3 dp1 = dFdx(fragpos);
					vec3 dp2 = dFdy(fragpos);
					vec2 duv1 = dFdx(adjustedTexCoord);
					vec2 duv2 = dFdy(adjustedTexCoord);
					vec3 dp2perp = cross(dp2, normal);
					vec3 dp1perp = cross(normal, dp1);
					vec3 autoT = dp2perp * duv1.x + dp1perp * duv2.x;
					vec3 autoB = dp2perp * duv1.y + dp1perp * duv2.y;
					float maxLenSq = max(dot(autoT, autoT), dot(autoB, autoB));
					if (maxLenSq > 1e-10) {
						float invMax = inversesqrt(maxLenSq);
						normal = normalize(normal + (autoT * grad.x + autoB * grad.y) * invMax);
					}
				}
			}
		}
		#if defined Puddles && defined WORLD
			if (Puddle_shape > 0.05 && rainStrength > 0.05) {
				#ifdef RAIN_RIPPLES
					vec2 ripWave = getRainRippleNormal(worldpos.xz, frameTimeCounter, rainStrength, length(worldpos - cameraPosition)) * 0.22 * Puddle_shape;
					normal = normalize(normal + vec3(ripWave.x, 0.0, ripWave.y));
				#endif
			}
		#endif
	#endif
	
	//////////////////////////////// 				////////////////////////////////
	////////////////////////////////	SPECULAR	////////////////////////////////
	//////////////////////////////// 				//////////////////////////////// 
	
	#ifdef WORLD
		#ifdef ENTITIES
			vec4 SpecularTex = vec4(0.0);
		#else
			vec4 SpecularTex = texture2D_POMSwitch(specular, adjustedTexCoord.xy, vec4(dcdx,dcdy), ifPOM,textureLOD);
		#endif

		float currentEmissive = EMISSIVE;
		#ifdef AUTO_ORE_PBR
			float autoRoughness = SpecularTex.r;
			float autoF0 = SpecularTex.g;
			float autoEmissive = 0.0;
			computeAutoOrePBR(Albedo.rgb, worldpos, int(blockID), autoRoughness, autoF0, autoEmissive, normal, tbnMatrix);
			SpecularTex.r = autoRoughness;
			SpecularTex.g = autoF0;
			if (autoEmissive > 0.0) {
				currentEmissive = max(currentEmissive, autoEmissive);
			}
		#endif

		#ifdef ANIMATED_LAVA_CRUST
			if (lavaVeinGlow > 0.0) {
				currentEmissive = max(currentEmissive, lavaVeinGlow);
			}
		#endif

		#if defined FOLIAGE_WAXY_SHEEN && !defined ENTITIES && !defined HAND
			if (SpecularTex.r < 0.08 && SpecularTex.g < 0.08 && (abs(normalMat.a - 0.55) < 0.01 || abs(normalMat.a - 0.60) < 0.01)) {
				float leafLuma = dot(Albedo.rgb, vec3(0.299, 0.587, 0.114));
				SpecularTex.r = clamp(0.28 + leafLuma * 0.24, 0.24, 0.48);
				SpecularTex.g = 0.045;
			}
		#endif

		SpecularTex.r = max(SpecularTex.r, rainfall * 0.82);
		SpecularTex.g = max(SpecularTex.g, rainfall * 0.04);
		#if defined WET_SURFACE_SHEEN && defined Puddles && defined WORLD && !defined ENTITIES && !defined HAND
			if (rainfall > 0.01 && snowDusting < 0.25) {
				float wetFace = clamp(viewToWorld(normal).y * 0.65 + 0.35, 0.0, 1.0);
				float wetFresnel = pow(1.0 - clamp(abs(dot(normalize(fragpos), normal)), 0.0, 1.0), 3.0);
				float dampFilm = clamp(rainfall * wetFace * float(WET_SURFACE_STRENGTH), 0.0, 1.0);
				SpecularTex.r = max(SpecularTex.r, clamp((0.68 + 0.26 * wetFresnel) * dampFilm, 0.0, 0.94));
				SpecularTex.g = max(SpecularTex.g, (0.04 + 0.05 * wetFresnel) * dampFilm);
			}
		#endif
		if (Puddle_shape > 0.02) {
			float puddleAmt = clamp(Puddle_shape * 1.5, 0.0, 1.0);
			SpecularTex.r = mix(SpecularTex.r, 0.98, puddleAmt);
			SpecularTex.g = max(SpecularTex.g, mix(0.03, 0.065, puddleAmt));
		}
		if (snowDusting > 0.02) {
			SpecularTex.r = max(SpecularTex.r, snowDusting * 0.52);
			SpecularTex.g = max(SpecularTex.g, snowDusting * 0.05);
		}

		gl_FragData[1].rg = SpecularTex.rg;

		#if EMISSIVE_TYPE == 0
			gl_FragData[1].a = currentEmissive;
		#endif

		#if EMISSIVE_TYPE == 1
			gl_FragData[1].a = currentEmissive;
		#endif

		#if EMISSIVE_TYPE == 2
			gl_FragData[1].a = SpecularTex.a;
			if(SpecularTex.a <= 0.0) gl_FragData[1].a = currentEmissive;
		#endif

		#if EMISSIVE_TYPE == 3		
			gl_FragData[1].a = SpecularTex.a;
			if(SpecularTex.a <= 0.0) gl_FragData[1].a = currentEmissive;
		#endif

		#if SSS_TYPE == 0
			gl_FragData[1].b = 0.0;
		#endif

		#if SSS_TYPE == 1
			gl_FragData[1].b = SSSAMOUNT;
		#endif

		#if SSS_TYPE == 2
			gl_FragData[1].b = SpecularTex.b;
			if(SpecularTex.b < 65.0/255.0) gl_FragData[1].b = SSSAMOUNT;
		#endif

		#if SSS_TYPE == 3		
			gl_FragData[1].b = SpecularTex.b;
		#endif
	#endif

	// hit glow effect...
	#ifdef ENTITIES
		Albedo.rgb = mix(Albedo.rgb, entityColor.rgb, clamp(entityColor.a*1.5,0,1));
	#endif

	//////////////////////////////// 				////////////////////////////////
	////////////////////////////////	FINALIZE	////////////////////////////////
	//////////////////////////////// 				////////////////////////////////

	#ifdef WORLD
		#ifdef Puddles
			float porosity = 0.4;
			
			#ifdef Porosity
				porosity = SpecularTex.z >= 64.5/255.0 ? 0.0 : (SpecularTex.z*255.0/64.0)*0.65;
			#endif

			if(SpecularTex.g < 229.5/255.0) {
				Albedo.rgb = mix(Albedo.rgb, vec3(0), Puddle_shape*porosity);
				#ifdef WET_SURFACE_SHEEN
					if (rainfall > 0.01 && snowDusting < 0.25) {
						float wetFaceDark = clamp(viewToWorld(normal).y * 0.65 + 0.35, 0.0, 1.0);
						float wetDarken = clamp(rainfall * wetFaceDark * porosity * 0.42 * float(WET_SURFACE_STRENGTH), 0.0, 0.36);
						Albedo.rgb *= (1.0 - wetDarken);
					}
				#endif
			}
			if (snowDusting > 0.01) {
				Albedo.rgb = mix(Albedo.rgb, vec3(0.92, 0.95, 1.0), snowDusting * 0.82);
			}
			Albedo.rgb = clamp(Albedo.rgb, 0.0, 1.0);
		#endif

		// apply noise to lightmaps to reduce banding.
		vec2 PackLightmaps = vec2(torchlightmap, lmtexcoord.w);
		
		vec4 data1 = clamp( encode(viewToWorld(normal), PackLightmaps), 0.0, 1.0);
		
		gl_FragData[0] = vec4(encodeVec2(Albedo.x,data1.x),	encodeVec2(Albedo.y,data1.y),	encodeVec2(Albedo.z,data1.z),	encodeVec2(data1.w,Albedo.w));

		gl_FragData[2] = vec4(FlatNormals * 0.5 + 0.5, VanillaAO);	
	#endif
	
}