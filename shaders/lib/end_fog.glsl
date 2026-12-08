// Hash without Sine
// MIT License...
/* Copyright (c)2014 David Hoskins.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.*/
//----------------------------------------------------------------------------------------
		vec3 hash31(float p)
		{
		   vec3 p3 = fract(vec3(p) * vec3(.1031, .1030, .0973));
		   p3 += dot(p3, p3.yzx+33.33);
		   return fract((p3.xxy+p3.yzz)*p3.zyx); 
		}

		float hash11(float p)
		{
		    p = fract(p * .1031);
		    p *= p + 33.33;
		    p *= p + p;
		    return fract(p);
		}
	
//----------------------------------------------------------------------------------------

// Integer Hash - II
// - Inigo Quilez, Integer Hash - II, 2017
//   https://www.shadertoy.com/view/XlXcW4
//----------------------------------------------------------------------------------------

		uvec3 iqint2(uvec3 x)
		{
		    const uint k = 1103515245u;

		    x = ((x>>8U)^x.yzx)*k;
		    x = ((x>>8U)^x.yzx)*k;
		    x = ((x>>8U)^x.yzx)*k;

		    return x;
		}

		uvec3 hash(vec2 s)
		{	
		    uvec4 u = uvec4(s, uint(s.x) ^ uint(s.y), uint(s.x) + uint(s.y)); // Play with different values for 3rd and 4th params. Some hashes are okay with constants, most aren't.

		    return iqint2(u.xyz);
		}

//----------------------------------------------------------------------------------------

// vec3 RandomPosition = hash31(frameTimeCounter);
float vortexBoundRange = 300.0;
vec3 ManualLightPos = vec3(ORB_X, ORB_Y, ORB_Z);

vec3 LightSourcePosition(vec3 worldPos, vec3 cameraPos, float vortexBounds){

	// this is static so it can just sit in one place
	vec3 vortexPos = worldPos - vec3(0.0,200.0,0.0);

    vec3 lightningPos = worldPos - cameraPos - ManualLightPos;
    
	// snap-to coordinates in worldspace.
	float cellSize = 200.0;
    lightningPos += fract(cameraPos/cellSize)*cellSize - cellSize*0.5;

	// make the position offset to random places (RNG.xyz from non-clearing buffer).
	vec3 randomOffset = (texelFetch2D(colortex4,ivec2(2,1),0).xyz / 150.0) * 2.0 - 1.0;
	lightningPos -= randomOffset * 2.5;
	
	#ifdef THE_ORB
		cellSize = 200.0;
    	vec3 orbpos = worldPos - cameraPos - ManualLightPos;// - vec3(sin(frameTimeCounter), cos(frameTimeCounter), cos(frameTimeCounter))*100;
    	orbpos += fract(cameraPos/cellSize)*cellSize - cellSize*0.5;

		return orbpos;
	#else
		return mix(lightningPos, vortexPos, vortexBounds);
	#endif
}

float densityAtPosFog(in vec3 pos){
	pos /= 18.;
	pos.xz *= 0.5;

	vec3 p = floor(pos);
	vec3 f = fract(pos);

	f = (f*f) * (3.-2.*f);
	vec2 uv =  p.xz + f.xz + p.y * vec2(0.0,193.0);
	vec2 coord =  uv / 512.0;
	vec2 xy = texture2D(noisetex, coord).yx;
	return mix(xy.r,xy.g, f.y);
}

// Create a rising swirl centered around some origin.
void SwirlAroundOrigin(inout vec3 alteredOrigin, vec3 origin){

	float radiance = 2.39996 + alteredOrigin.y/1.5 + frameTimeCounter/50;
	mat2 rotationMatrix  = mat2(vec2(cos(radiance),  -sin(radiance)),  vec2(sin(radiance),  cos(radiance)));

    // make the swirl only happen within a radius
    float SwirlBounds = clamp(sqrt(length(vec3(origin.x, origin.y-100,origin.z)) / 200.0 - 1.0)  ,0.0,1.0);
    
    alteredOrigin.xz = mix(alteredOrigin.xz * rotationMatrix, alteredOrigin.xz, SwirlBounds);
}

// control where the fog volume should and should not be using a sphere.
void VolumeBounds(inout float Volume, vec3 Origin){

    vec3 Origin2 = (Origin - vec3(0,100,0));
	Origin2.y *= 0.8;
    float Center1 = length(Origin2);

    float Bounds = max(1.0 - Center1 / 75.0, 0.0) * 5.0;


    float radius = 150.0;
    float thickness = 50.0 * radius;
    float Torus =  (thickness - clamp( pow( length( vec2(length(Origin.xz) - radius, Origin2.y) ),2.0) - radius, 0.0, thickness) ) / thickness;
	
	Origin2.xz *= 0.5;
	Origin2.y -= 100;

	float orb = clamp((1.0 - length(Origin2) / 15.0) * 1.0,0.0,1.0);
    Volume = max(Volume - Bounds - Torus, 0);
	
}

// create the volume shape
float fogShape(in vec3 pos){

	float vortexBounds = clamp(vortexBoundRange - length(pos), 0.0,1.0);
	vec3 samplePos = pos*vec3(1.0,1.0/48.0,1.0);
	float fogYstart = -60;

	// this is below down where you fall to your death.
	float voidZone = max(exp2(-1.0 * sqrt(max(pos.y - -60,0.0))) ,0.0) ;

	// swirly swirly :DDDDDDDDDDD
    SwirlAroundOrigin(samplePos, pos);
	
	float noise = densityAtPosFog(samplePos * 12.0);
    float erosion = 1.0-densityAtPosFog((samplePos - frameTimeCounter/20) * (124 + (1-noise)*7));
    

	float clumpyFog = max(exp(noise * -mix(10,4,vortexBounds))*mix(2,1,vortexBounds) - erosion*0.3, 0.0);
    
	// apply limts
    VolumeBounds(clumpyFog, pos);


	return clumpyFog + voidZone;
}

float endFogPhase(vec3 LightPos){

    float mie = exp(length(LightPos) / -150);
    mie *= mie;
    mie *= mie;
    mie *= 100;

    return mie;
}

vec3 LightSourceColors(float vortexBounds, float lightningflash){

    // vec3 vortexColor = vec3(0.7,0.88,1.0); 
    // vec3 lightningColor = vec3(ORB_R,ORB_G,ORB_B);

    vec3 vortexColor = vec3(VORTEX_LIGHT_COL_R,VORTEX_LIGHT_COL_G,VORTEX_LIGHT_COL_B);
    vec3 lightningColor = vec3(END_LIGHTNING_COL_R,END_LIGHTNING_COL_G,END_LIGHTNING_COL_B) * lightningflash;

	#ifdef THE_ORB
		return vec3(ORB_R, ORB_G, ORB_B) * ORB_ColMult;
	#else
		return mix(lightningColor, vortexColor, vortexBounds);
	#endif
}

vec3 LightSourceLighting(vec3 startPos, vec3 lightPos, float noise, float density, vec3 lightColor, float vortexBound){

    float phase = endFogPhase(lightPos);
	float shadow = 0.0;

	for (int j = 0; j < 3; j++){
		vec3 shadowSamplePos = startPos - lightPos * (0.05 + j * (0.25 + noise*0.15));
		shadow += fogShape(shadowSamplePos);
	}

    vec3 finalLighting = lightColor * phase * exp(shadow * -10.0);

	finalLighting += lightColor * phase*phase * (1.0-exp((shadow*shadow*shadow) * vec3(0.6,2.0,2) * -1)) * (1.0 - exp(-density*density)); 

	return finalLighting;
}
//Mie phase function
float phaseEND(float x, float g){
    float gg = g * g;
    return (gg * -0.25 + 0.25) * pow(-2.0 * (g * x) + (gg + 1.0), -1.5) / 3.14;
}
// Fast 3D hardware-filtered value noise using noisetex (1.0 unit = 1 noise cell)
float endCloudNoise3D(in vec3 pos){
	vec3 p = floor(pos);
	vec3 f = fract(pos);
	f = f * f * (3.0 - 2.0 * f);

	vec2 uv = p.xz + f.xz + p.y * vec2(0.0, 193.0);
	vec2 coord = (uv + 0.5) / 512.0;
	vec2 xy = texture2D(noisetex, coord).yx;
	return mix(xy.r, xy.g, f.y);
}

// Procedural organic double-flicker storm lightning pulse (0..1)
float endStormFlash(float time, float seed, float period){
	float cycle = floor(time / period + seed * 7.31);
	float localT = fract(time / period + seed * 7.31) * period;
	float trigger = hash11(cycle * 13.7 + seed * 41.3);
	if (trigger < 0.25) return 0.0;
	float t0 = hash11(cycle * 29.1 + seed * 17.9) * (period * 0.62);
	float dt = localT - t0;
	if (dt < 0.0 || dt > 0.78) return 0.0;
	float f1 = exp(-dt * 10.0);
	float f2 = exp(-abs(dt - 0.15) * 19.0) * 0.90;
	float f3 = exp(-abs(dt - 0.32) * 15.0) * 0.50;
	return clamp(f1 + f2 + f3, 0.0, 1.35);
}

// Dual-lobe Henyey-Greenstein phase for crisp silver-cyan cloud rim scattering
float endCloudPhase(float cosTheta){
	float g1 = 0.62;
	float g2 = -0.25;
	float p1 = (1.0 - g1 * g1) / (4.0 * 3.14159 * pow(max(1.0 + g1 * g1 - 2.0 * g1 * cosTheta, 0.05), 1.5));
	float p2 = (1.0 - g2 * g2) / (4.0 * 3.14159 * pow(max(1.0 + g2 * g2 - 2.0 * g2 * cosTheta, 0.05), 1.5));
	return mix(p2, p1, 0.72) * 3.6;
}

// Endless Billowing 3D Volumetric Abyssal Cloud Ocean (Y in [-28, 60])
// Fills the entire void between the Main End Island and the Outer End Islands with sculpted rolling clouds!
float sampleEndAbyssOcean(in vec3 pos, in float time, out float topRidge){
	vec3 drift1 = vec3(time * 0.95, 0.0, time * 0.52);
	vec3 drift2 = vec3(-time * 0.55, 0.0, time * 0.78);

	// 3-octave true world-space cloud billows: ~110m macro ocean swells, ~44m cumulus billows, ~18m wispy crests
	float n1 = endCloudNoise3D((pos + drift1) * vec3(0.009, 0.022, 0.009));
	float n2 = endCloudNoise3D((pos + drift2) * vec3(0.023, 0.045, 0.023));
	float n3 = endCloudNoise3D((pos + drift1 * 1.4) * vec3(0.056, 0.085, 0.056));

	float fbm = n1 * 0.54 + n2 * 0.30 + n3 * 0.16;

	// Dramatic rolling cloud-top relief (Y ~ 24..56) so islands float right on top of billowing storm clouds
	float cloudTop = 30.0 + n1 * 22.0 + (n2 - 0.5) * 12.0 + (n3 - 0.5) * 5.0;
	float topMask = smoothstep(cloudTop + 5.0, cloudTop - 9.0, pos.y);
	float botMask = smoothstep(-28.0, 4.0, pos.y);

	// Deep valleys and tall fluffy crests
	float puffs = smoothstep(0.24, 0.74, fbm * 0.90 + 0.16 * topMask);
	float solidBase = smoothstep(22.0, -4.0, pos.y) * smoothstep(-28.0, -6.0, pos.y) * (0.55 + 0.45 * n1);

	topRidge = clamp((pos.y - (cloudTop - 16.0)) / 18.0, 0.0, 1.0) * (0.45 + 0.55 * n2);
	return max(topMask * botMask * puffs, solidBase);
}

// Fast 1-tap upward shadow sample for 3D volumetric cloud lighting
float sampleEndAbyssShadow(in vec3 pos, in float time){
	vec3 drift1 = vec3(time * 0.95, 0.0, time * 0.52);
	float n1 = endCloudNoise3D((pos + drift1) * vec3(0.009, 0.022, 0.009));
	float n2 = endCloudNoise3D((pos - drift1 * 0.6) * vec3(0.023, 0.045, 0.023));
	float cloudTop = 30.0 + n1 * 22.0 + (n2 - 0.5) * 12.0;
	return smoothstep(cloudTop + 4.0, cloudTop - 10.0, pos.y) * smoothstep(-28.0, 4.0, pos.y) * (0.45 + 0.55 * n1);
}

vec4 GetVolumetricFog(
	vec3 viewPosition,
	float dither,
	float dither2
){
	#ifndef TOGGLE_VL_FOG
		return vec4(0.0,0.0,0.0,1.0);
	#endif

	// -------------  RAY SETUP -------------
	vec3 wpos = mat3(gbufferModelViewInverse) * viewPosition + gbufferModelViewInverse[3].xyz;
	vec3 dVWorld = (wpos - gbufferModelViewInverse[3].xyz);
	float fullDist = length(dVWorld);
	vec3 viewDirW = dVWorld / max(fullDist, 0.0001);
	vec3 rayOrigin = gbufferModelViewInverse[3].xyz + cameraPosition;

	vec3 color = vec3(0.0);
	float absorbance = 1.0;

	vec3 bhLightDir = normalize(vec3(0.24, 0.64, -0.73));
	float bhDotV = clamp(dot(viewDirW, bhLightDir), -1.0, 1.0);
	float bhGlow = pow(bhDotV * 0.5 + 0.5, 2.8);

	// 3 independent animated volumetric storm lightning pockets flashing inside the endless cloud ocean!
	float flash1 = endStormFlash(frameTimeCounter, 0.17, 3.6);
	float flash2 = endStormFlash(frameTimeCounter, 0.53, 4.9);
	float flash3 = endStormFlash(frameTimeCounter, 0.89, 6.3);

	float az1 = floor(frameTimeCounter / 3.6) * 2.17;
	float az2 = floor(frameTimeCounter / 4.9) * 3.41 + 1.5;
	float az3 = floor(frameTimeCounter / 6.3) * 4.73;

	vec3 boltPos1 = vec3(cos(az1) * 240.0, 32.0, sin(az1) * 240.0);
	vec3 boltPos2 = vec3(cos(az2) * 480.0, 28.0, sin(az2) * 480.0);
	vec3 boltPos3 = cameraPosition + vec3(cos(az3) * 320.0, -35.0, sin(az3) * 320.0);

	// -------------  1. ENDLESS BILLOWING 3D VOLUMETRIC ABYSSAL CLOUD OCEAN (Y in [-28, 60], OUT TO 1850 BLOCKS) -------------
	// All 26 steps focus strictly inside the cloud ocean slab so there is NEVER an empty void gap between islands!
	const float SEA_MIN_Y = -28.0;
	const float SEA_MAX_Y = 60.0;
	const float SEA_MAX_DIST = 1850.0;

	float tStart = 0.0;
	float tEnd = -1.0;

	if (abs(viewDirW.y) > 0.0005) {
		float t1 = (SEA_MIN_Y - rayOrigin.y) / viewDirW.y;
		float t2 = (SEA_MAX_Y - rayOrigin.y) / viewDirW.y;
		tStart = max(min(t1, t2), 0.0);
		tEnd = max(t1, t2);
	} else if (rayOrigin.y >= SEA_MIN_Y && rayOrigin.y <= SEA_MAX_Y) {
		tStart = 0.0;
		tEnd = SEA_MAX_DIST;
	}

	tEnd = min(tEnd, min(fullDist, SEA_MAX_DIST));

	if (tEnd > tStart + 0.5) {
		const int SEA_STEPS = 26;
		float slabLen = tEnd - tStart;
		float prevT = tStart;

		for (int i = 0; i < SEA_STEPS; i++) {
			float u1 = float(i + 1) / float(SEA_STEPS);
			// Denser steps near entry into the cloud deck for razor-sharp billowing tops!
			float nextT = tStart + slabLen * pow(u1, 1.38);
			float stepLen = nextT - prevT;
			float sampleT = prevT + stepLen * dither;
			prevT = nextT;

			vec3 samplePos = rayOrigin + viewDirW * sampleT;
			float topRidge = 0.0;
			float density = sampleEndAbyssOcean(samplePos, frameTimeCounter, topRidge);

			if (density > 0.002) {
				float nearFade = smoothstep(3.0, 18.0, sampleT);
				float farFade = smoothstep(SEA_MAX_DIST, SEA_MAX_DIST * 0.62, sampleT);
				float sigma = density * nearFade * farFade * 0.095;

				if (sigma > 0.0001) {
					float stepTrans = exp(-sigma * stepLen);

					// 3D volumetric self-shadowing toward the zenith & Singularity light
					vec3 lightDir = normalize(vec3(-samplePos.x * 0.002, 1.0, -samplePos.z * 0.002));
					float shDens = sampleEndAbyssShadow(samplePos + lightDir * 14.0, frameTimeCounter);
					float lightTrans = exp(-shDens * 2.8);
					float scatter = clamp(lightTrans * (0.25 + 0.75 * topRidge), 0.0, 1.0);

					// Arctic-Abyss Cloud Sea Palette: Deep Midnight Teal troughs -> Stormy Slate -> Glowing Glacial Mist Crests!
					vec3 deepAbyss = vec3(0.025, 0.055, 0.105);
					vec3 midCloud  = vec3(0.14,  0.26,  0.40);
					vec3 crestMist = vec3(0.54,  0.74,  0.90);

					vec3 cloudCol = mix(deepAbyss, midCloud, smoothstep(0.0, 0.52, scatter));
					cloudCol = mix(cloudCol, crestMist, smoothstep(0.38, 1.0, scatter));

					// Luminous electric-cyan light reflection pooling across the clouds beneath the Main Island Singularity!
					float rFromOrigin = length(samplePos.xz);
					float singPool = exp(-rFromOrigin / 260.0) * (0.35 + 0.65 * lightTrans);
					cloudCol += vec3(0.16, 0.62, 1.05) * singPool * 0.58;

					// Forward-scattering sheen toward Gargantua Black Hole
					cloudCol *= (0.78 + 0.28 * bhGlow);

					// Volumetric Internal Storm Lightning flashing across the endless cloud ocean from beneath!
					#ifdef END_LIGHTNING
						float l1 = flash1 * exp(-length(samplePos - boltPos1) / 210.0);
						float l2 = flash2 * exp(-length(samplePos - boltPos2) / 260.0);
						float l3 = flash3 * exp(-length(samplePos - boltPos3) / 240.0);
						float totalLightning = (l1 + l2 + l3) * (0.45 + 0.90 * lightTrans);
						cloudCol += vec3(0.68, 0.95, 1.48) * totalLightning * 2.6;
					#endif

					color += cloudCol * (1.0 - stepTrans) * absorbance;
					absorbance *= stepTrans;

					if (absorbance < 0.015) break;
				}
			}
		}
	}

	// -------------  2. DEDICATED HIGH-RES BOSS-ARENA CONDUITS: 10 ARCHED PLASMA BEAMS + PILLAR CROWN FLARES -------------
	// Tightly intersected against the Pillar Arena Cylinder (rXZ <= 68, Y in [76, 192]) for silky, continuous, blazing arcs!
	float cylA = dot(viewDirW.xz, viewDirW.xz);
	float cylB = 2.0 * dot(rayOrigin.xz, viewDirW.xz);
	float cylC = dot(rayOrigin.xz, rayOrigin.xz) - 68.0 * 68.0;
	float cylDisc = cylB * cylB - 4.0 * cylA * cylC;

	if (cylDisc > 0.0 && cylA > 1e-6) {
		float sqrtD = sqrt(cylDisc);
		float tc1 = max((-cylB - sqrtD) / (2.0 * cylA), 0.0);
		float tc2 = min((-cylB + sqrtD) / (2.0 * cylA), min(fullDist, 650.0));

		if (tc2 > tc1 + 0.5) {
			const int ARC_STEPS = 20;
			float arcStep = (tc2 - tc1) / float(ARC_STEPS);
			vec3 arenaGlow = vec3(0.0);

			for (int a = 0; a < ARC_STEPS; a++) {
				float at = tc1 + (float(a) + dither) * arcStep;
				vec3 ap = rayOrigin + viewDirW * at;

				if (ap.y > 76.0 && ap.y < 190.0) {
					float pR = length(ap.xz);
					float h = clamp((ap.y - 84.0) / 100.0, 0.0, 1.0);
					float arcR = mix(43.0, 18.0, pow(h, 1.75)) + sin(h * 3.14159) * 10.5;
					float pAng = atan(ap.z, ap.x);
					float aUnwound = pAng - pow(h, 2.0) * 0.58;
					float sectorId = floor((aUnwound + 0.31415926) / 0.62831853);
					float dAng = mod(aUnwound + 0.31415926, 0.62831853) - 0.31415926;

					// Slight organic electric wiggle along each plasma conduit
					float wiggle = sin(h * 14.0 - frameTimeCounter * 4.5 + sectorId * 2.3) * 0.85;
					float arcDist = length(vec2(abs(dAng) * pR + wiggle * 0.35, abs(pR - arcR) + wiggle * 0.35));

					if (arcDist < 10.5) {
						float endFade = smoothstep(80.0, 89.0, ap.y) * smoothstep(189.0, 174.0, ap.y);
						// Bright energy surge pulses visibly racing up from the 10 pillars into the overhead singularity!
						float surgePhase = fract(h * 2.2 - frameTimeCounter * 0.75 + sectorId * 0.37);
						float surgeOrb = exp(-pow((surgePhase - 0.5) / 0.14, 2.0)) * 2.2;
						float flowWave = 0.72 + 0.28 * sin(h * 22.0 - frameTimeCounter * 6.0 + sectorId * 1.9);

						float coreArc = exp(-arcDist * 1.15) * (3.8 + surgeOrb);
						float midArc  = exp(-arcDist * 0.42) * 1.15;
						float auraArc = exp(-arcDist * 0.18) * 0.32;

						vec3 arcCol = vec3(0.92, 0.99, 1.55) * coreArc
						            + vec3(0.24, 0.86, 1.42) * midArc
						            + vec3(0.32, 0.52, 1.28) * auraArc;
						arenaGlow += arcCol * flowWave * endFade * arcStep * 0.062;
					}

					// Blazing Glacial-Cyan Plasma Crown Flares rising off the tops of all 10 Obsidian Pillars!
					if (ap.y > 76.0 && ap.y < 110.0) {
						float pAng0 = atan(ap.z, ap.x);
						float dAngP = mod(pAng0 + 0.31415926, 0.62831853) - 0.31415926;
						float crownDist = length(vec3(abs(dAngP) * pR, (ap.y - 90.0) * 0.65, abs(pR - 43.0)));
						if (crownDist < 9.5) {
							float flameTurb = endCloudNoise3D(vec3(ap.xz * 0.22, ap.y * 0.16 - frameTimeCounter * 2.2));
							float flare = exp(-crownDist * 0.45) * (0.55 + 0.90 * flameTurb);
							arenaGlow += mix(vec3(0.25, 0.85, 1.40), vec3(0.92, 0.98, 1.55), flare) * flare * arcStep * 0.085;
						}
					}
				}
			}
			color += arenaGlow * (0.45 + 0.55 * absorbance);
		}
	}

	// -------------  3. BLAZING DOUBLE-HELIX CENTRAL EXIT-PORTAL SUPERBEAM (0, 62 -> 184, 0) -------------
	float dirXZ2 = dot(viewDirW.xz, viewDirW.xz);
	if (dirXZ2 > 1e-6) {
		float tBeam = clamp(-dot(rayOrigin.xz, viewDirW.xz) / dirXZ2, 0.0, min(fullDist, 950.0));
		if (tBeam > 0.5 && tBeam < fullDist) {
			vec3 beamPt = rayOrigin + viewDirW * tBeam;
			if (beamPt.y > 58.0 && beamPt.y < 192.0) {
				float beamDist = length(beamPt.xz);
				if (beamDist < 34.0) {
					float vMask = smoothstep(58.0, 65.0, beamPt.y) * smoothstep(192.0, 174.0, beamPt.y);
					float helix1 = 0.72 + 0.28 * sin(beamPt.y * 0.48 - frameTimeCounter * 7.5);
					// Twin spiraling energy helices coiling upward around the central superbeam!
					float coilAng = beamPt.y * 0.26 - frameTimeCounter * 3.8;
					vec2 coilPos1 = vec2(cos(coilAng), sin(coilAng)) * 4.2;
					vec2 coilPos2 = -coilPos1;
					float dCoil = min(length(beamPt.xz - coilPos1), length(beamPt.xz - coilPos2));
					float coilGlow = exp(-dCoil * 1.05) * 2.6;

					// Impact plasma flare where the superbeam pierces the overhead singularity at Y ~ 180
					float impactDist = length(beamPt - vec3(0.0, 180.0, 0.0));
					float impactBloom = exp(-impactDist * 0.085) * 2.2;

					float beamCore = exp(-beamDist * 0.85) * 5.8;
					float beamMid  = exp(-beamDist * 0.28) * 1.65;
					float beamAura = exp(-beamDist * 0.11) * 0.55;
					vec3 beamCol = vec3(0.94, 0.99, 1.55) * (beamCore + coilGlow)
					             + vec3(0.24, 0.88, 1.42) * (beamMid + impactBloom)
					             + vec3(0.18, 0.48, 1.15) * beamAura;
					color += beamCol * vMask * helix1 * (0.45 + 0.55 * absorbance);
				}
			}
		}
	}

	// -------------  4. COLOSSAL 3D SWIRLING SINGULARITY VORTEX (SHREDDED PLASMA FILAMENTS & PHOTON RING) -------------
	if (abs(viewDirW.y) > 0.004) {
		float grazeFade = smoothstep(0.01, 0.14, abs(viewDirW.y));
		vec3 totalVortexGlow = vec3(0.0);
		float eyeHoleMin = 1.0;

		// 3 closely-stacked 3D funnel strata (Y = 176, 184, 193) with true log-spiral-advected plasma filaments
		for (int layer = 0; layer < 3; layer++) {
			float layerY = 176.0 + float(layer) * 8.5;
			float tVort = (layerY - rayOrigin.y) / viewDirW.y;
			if (tVort > 1.0 && tVort < min(fullDist, 1450.0)) {
				vec3 vp = rayOrigin + viewDirW * tVort;
				float vr = length(vp.xz);
				float layerScale = 0.88 + float(layer) * 0.18;
				float maxR = 205.0 * layerScale;

				if (vr < maxR) {
					float eyeR = 17.5 + float(layer) * 3.8;
					float logR = log(max(vr / eyeR, 0.12));

					// True differential Keplerian spiral twist: inner plasma spins MUCH faster than outer nebula!
					float spinSpeed = 1.15 - float(layer) * 0.18;
					float twistAng = -logR * 4.4 - frameTimeCounter * spinSpeed + float(layer) * 1.3;
					float ct = cos(twistAng);
					float st = sin(twistAng);
					vec2 swirledXZ = vec2(vp.x * ct - vp.z * st, vp.x * st + vp.z * ct);

					// Secondary faster counter-sheared coordinate for fine shredded energy threads
					float twistAng2 = -logR * 6.8 - frameTimeCounter * (spinSpeed * 1.55) - float(layer) * 0.9;
					float ct2 = cos(twistAng2);
					float st2 = sin(twistAng2);
					vec2 swirledXZ2 = vec2(vp.x * ct2 - vp.z * st2, vp.x * st2 + vp.z * ct2);

					// Organic multi-octave plasma gas + razor-sharp ridged lightning-like plasma filaments
					float gas1 = endCloudNoise3D(vec3(swirledXZ * 0.028, frameTimeCounter * 0.14 + float(layer) * 1.7));
					float gas2 = endCloudNoise3D(vec3(swirledXZ2 * 0.068, frameTimeCounter * 0.22));
					float ridge1 = 1.0 - abs(endCloudNoise3D(vec3(swirledXZ * 0.052 + vec2(gas1 * 2.4), float(layer) * 2.3)) * 2.0 - 1.0);
					float ridge2 = 1.0 - abs(endCloudNoise3D(vec3(swirledXZ2 * 0.115 - vec2(gas2 * 1.8), frameTimeCounter * 0.18)) * 2.0 - 1.0);

					float filaments = pow(clamp(ridge1, 0.0, 1.0), 3.6) * 1.55 + pow(clamp(ridge2, 0.0, 1.0), 4.8) * 1.95;
					float plasmaCloud = smoothstep(0.24, 0.80, gas1 * 0.62 + gas2 * 0.38);

					// Dark dust-lane cutouts carved into the accretion disk for intense cosmic contrast
					float darkCut = 1.0 - smoothstep(0.54, 0.84, endCloudNoise3D(vec3(swirledXZ * 0.044 + vec2(3.1, -2.2), 0.7))) * 0.62;

					float radialEnv = smoothstep(eyeR * 0.82, eyeR * 1.22, vr)
					                * exp(-max(vr - eyeR, 0.0) / (52.0 * layerScale))
					                * smoothstep(maxR, maxR * 0.55, vr);

					// Razor-thin crackling Photon Ring + tight inner accretion blaze right at the event horizon lip
					float vAng = atan(vp.z, vp.x);
					float ringFlicker = 0.72 + 0.28 * sin(vAng * 5.0 - frameTimeCounter * 2.8 + gas2 * 5.0);
					float photonRing = (layer == 1)
					    ? (exp(-pow((vr - 21.5) / 1.45, 2.0)) * 5.2 + exp(-pow((vr - 22.0) / 5.5, 2.0)) * 1.25) * ringFlicker
					    : 0.0;

					// Rapidly orbiting bright plasma sparks shredded near the inner rim
					float sparkField = smoothstep(0.84, 0.97, endCloudNoise3D(vec3(swirledXZ2 * 0.24, float(layer) * 3.1)));
					float sparks = sparkField * exp(-max(vr - eyeR, 0.0) / 28.0) * smoothstep(eyeR * 0.9, eyeR * 1.3, vr) * 3.2;

					// Cinematic Arctic-Abyss Accretion Palette:
					// Deep Sapphire-Indigo outer tendrils -> Electric Glacial Cyan plasma -> Blazing Diamond-White filaments!
					vec3 outerSapphire = vec3(0.12, 0.30, 0.88);
					vec3 midArcticCyan = vec3(0.18, 0.82, 1.38);
					vec3 hotDiamond    = vec3(0.92, 0.99, 1.58);
					vec3 deepVioletRim = vec3(0.38, 0.22, 0.85);

					vec3 baseCol = mix(midArcticCyan, outerSapphire, smoothstep(eyeR * 1.25, maxR * 0.58, vr));
					baseCol = mix(baseCol, deepVioletRim, smoothstep(0.55, 0.90, gas1) * smoothstep(eyeR * 1.6, maxR * 0.5, vr) * 0.48);

					vec3 layerCol = baseCol * plasmaCloud * darkCut * 1.15
					              + mix(midArcticCyan, hotDiamond, clamp(filaments * 0.55, 0.0, 1.0)) * filaments * darkCut
					              + hotDiamond * sparks;

					float layerWeight = (layer == 1) ? 1.0 : 0.58;
					totalVortexGlow += (layerCol * radialEnv + hotDiamond * photonRing) * layerWeight;

					if (layer == 1) {
						// Crisp pitch-dark event horizon core at the center of the singularity
						eyeHoleMin = smoothstep(15.5, 22.0, vr);
					}
				}
			}
		}

		absorbance *= mix(1.0, eyeHoleMin, grazeFade * 0.96);
		color += totalVortexGlow * grazeFade * (0.48 + 0.52 * absorbance);
	}

	// -------------  4B. TRUE 3D SPHERICAL SINGULARITY CORE + EINSTEIN CORONA + UPPER RELATIVISTIC JET AT (0, 184, 0) -------------
	// Visible from ALL 360-degree angles (below, side-on at Y=184, and above) so the beams never cut off in mid-air!
	vec3 singCenter = vec3(0.0, 184.0, 0.0);
	vec3 oc = rayOrigin - singCenter;
	float bSing = dot(oc, viewDirW);
	float tClosest = clamp(-bSing, 0.0, min(fullDist, 1450.0));
	if (tClosest > 1.0 && tClosest < fullDist) {
		vec3 closestPt = rayOrigin + viewDirW * tClosest;
		float dCenter = length(closestPt - singCenter);
		const float SING_RADIUS = 16.5;

		if (dCenter < 54.0) {
			vec3 relP = closestPt - singCenter;
			float nCorona = endCloudNoise3D(relP * 0.14 + vec3(frameTimeCounter * 0.45, -frameTimeCounter * 0.65, frameTimeCounter * 0.35));
			float nFine   = endCloudNoise3D(relP * 0.32 - vec3(frameTimeCounter * 0.80, frameTimeCounter * 0.55, 0.0));

			// Pitch-black 3D Event Horizon Sphere occluding the background & beams behind it
			float sphereOcc = smoothstep(SING_RADIUS - 1.2, SING_RADIUS + 1.8, dCenter);
			absorbance *= mix(0.02, 1.0, sphereOcc);

			// Razor-bright 3D Einstein Gravitational-Lensing Photon Ring wrapping around the dark sphere from ANY angle!
			float einsteinRing = exp(-pow((dCenter - (SING_RADIUS + 0.8)) / 1.4, 2.0)) * (4.2 + 1.2 * nFine);
			// Swirling volumetric glacial-cyan plasma corona enveloping the singularity sphere
			float outerCorona = exp(-max(dCenter - SING_RADIUS, 0.0) / 11.5) * smoothstep(54.0, 26.0, dCenter) * (0.55 + 0.85 * nCorona);
			// Equatorial lensing flare visible especially when viewing side-on near Y = 184!
			float eqBand = exp(-pow(relP.y / 5.5, 2.0)) * exp(-max(dCenter - SING_RADIUS, 0.0) / 22.0) * (0.65 + 0.70 * nFine);

			vec3 coreWhite = vec3(0.95, 0.99, 1.60);
			vec3 coreCyan  = vec3(0.22, 0.88, 1.48);
			vec3 coreDeep  = vec3(0.18, 0.42, 1.15);

			vec3 singGlow = coreWhite * einsteinRing
			              + mix(coreCyan, coreDeep, smoothstep(SING_RADIUS, 44.0, dCenter)) * (outerCorona * 1.45 + eqBand * 1.65);
			color += singGlow;
		}
	}

	// Upper Relativistic Polar Energy Jet blasting skyward out of the Singularity North Pole (Y = 196..360)
	if (dirXZ2 > 1e-6) {
		float tJet = clamp(-dot(rayOrigin.xz, viewDirW.xz) / dirXZ2, 0.0, min(fullDist, 1400.0));
		if (tJet > 1.0 && tJet < fullDist) {
			vec3 jetPt = rayOrigin + viewDirW * tJet;
			if (jetPt.y > 194.0 && jetPt.y < 370.0) {
				float jetH = (jetPt.y - 196.0) / 170.0;
				float jetDist = length(jetPt.xz);
				float jetWidth = 3.2 + jetH * 14.0;
				if (jetDist < jetWidth * 3.5) {
					float jetFade = smoothstep(194.0, 206.0, jetPt.y) * exp(-max(jetH, 0.0) * 2.4);
					float jetFlow = 0.65 + 0.35 * sin(jetPt.y * 0.32 - frameTimeCounter * 8.0);
					float jetCore = exp(-pow(jetDist / (jetWidth * 0.35), 2.0)) * 3.2;
					float jetAura = exp(-pow(jetDist / jetWidth, 2.0)) * 1.05;
					vec3 jetCol = vec3(0.90, 0.99, 1.55) * jetCore + vec3(0.24, 0.84, 1.42) * jetAura;
					color += jetCol * jetFade * jetFlow * (0.50 + 0.50 * absorbance);
				}
			}
		}
	}

	// -------------  5. ATMOSPHERIC ARCTIC-STEEL AERIAL PERSPECTIVE (KEEPING OVERHEAD RING CRISP) -------------
	float hazeDist = min(fullDist, 32.0 * 14.0);
	float avgY = rayOrigin.y + viewDirW.y * (hazeDist * 0.5);
	float hazeHeight = smoothstep(115.0, 34.0, avgY);
	float hazeNear = smoothstep(48.0, 140.0, hazeDist);
	float hazeAmount = 1.0 - exp(-hazeDist * 0.00075 * hazeHeight * hazeNear * max(END_HAZE_DENSTIY * 3.0, 0.35));
	vec3 hazeCol = mix(vec3(0.07, 0.15, 0.26), vec3(0.24, 0.44, 0.62), clamp(bhGlow * 0.55 + hazeHeight * 0.45, 0.0, 1.0)) * 0.64;
	#ifdef END_LIGHTNING
		hazeCol += vec3(0.36, 0.66, 0.96) * (flash1 + flash2) * 0.22;
	#endif
	color += hazeCol * hazeAmount * absorbance;
	absorbance *= (1.0 - hazeAmount);

	#if defined LPV_VL_FOG_ILLUMINATION && defined EXCLUDE_WRITE_TO_LUT
		float TorchBrightness_autoAdjust = mix(1.0, 30.0, clamp(exp(-10.0 * exposure), 0.0, 1.0)) / 5.0;
		float lpvDist = min(fullDist, 64.0);
		float lpvStep = lpvDist / 6.0;
		for (int k = 0; k < 6; k++) {
			float t = (float(k) + dither) * lpvStep;
			vec3 lpvW = gbufferModelViewInverse[3].xyz + viewDirW * t;
			color += LPV_FOG_ILLUMINATION(lpvW, lpvStep / max(lpvDist, 0.001), lpvDist) * TorchBrightness_autoAdjust * absorbance;
		}
	#endif

	return vec4(color, absorbance);
}

float GetCloudShadow(vec3 WorldPos, vec3 LightPos){
    float Shadow = 0.0;

	for (int i=0; i < 3; i++){

	    // vec3 shadowSamplePos = WorldPos - LightPos * (pow(i,0.75)*0.25); 
	    vec3 shadowSamplePos = WorldPos - LightPos * (0.01 + pow(i,0.75)*0.25); 
	    Shadow += fogShape(shadowSamplePos)*END_STORM_DENSTIY;
    }

	return clamp(exp2(Shadow * -5.0),0.0,1.0);
}