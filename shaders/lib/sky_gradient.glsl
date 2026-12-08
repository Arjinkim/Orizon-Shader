#define ffstep(x,y) clamp((y - x) * 1e35,0.0,1.0)

vec3 drawSun(float cosY, float sunInt,vec3 nsunlight,vec3 inColor, int dayNum){
	float sunDisc = pow(smoothstep(cos(0.0093084168595*2.75),cos(0.0093084168595*1.75),cosY), 2.2);
	// Natural solar corona & soft atmospheric glow sized so volumetric clouds physically occlude the sun
	float corona = pow(clamp(cosY, 0.0, 1.0), 180.0) * 1.35;
	float wideGlow = pow(clamp(cosY, 0.0, 1.0), 22.0) * 0.14;

	#if CELESTIAL_EVENT_MODE == 1 || CELESTIAL_EVENT_MODE == 3
		#if CELESTIAL_EVENT_MODE == 3
			float eclipseActive = 1.0;
		#else
			float eclipseActive = (mod(float(dayNum), 8.0) > 3.5 && mod(float(dayNum), 8.0) < 4.5) ? 1.0 : 0.0;
		#endif
		if (eclipseActive > 0.5) {
			// Dark lunar silhouette occulting the sun disc + blazing golden diamond-ring corona
			float occult = smoothstep(cos(0.0093084168595*2.15), cos(0.0093084168595*1.65), cosY);
			float ring = exp(-pow((acos(clamp(cosY, -1.0, 1.0)) - 0.0175) / 0.0032, 2.0));
			float eclipseCorona = pow(clamp(cosY, 0.0, 1.0), 180.0) * 2.2;
			vec3 ringCol = vec3(1.4, 0.72, 0.22) * (ring * 18.0 + eclipseCorona);
			return inColor * (1.0 - occult * 0.96) + nsunlight * (ringCol + wideGlow * 0.45);
		}
	#endif

	return inColor + nsunlight * (sunDisc * 26.0 + corona + wideGlow);
}

vec3 drawMoon(vec3 PlayerPos, vec3 WorldSunVec, vec3 Color, inout vec3 occludeStars, int dayNum){
	float lunarDist = dot(WorldSunVec + PlayerPos, PlayerPos);
	float Shape = clamp((exp(1.0 + -1000.0 * lunarDist) - 1.5), 0.0, 25.0);
	occludeStars *= max(1.0 - Shape * 6.0, 0.0);

	float shape2 = pow(exp(Shape * -10.0), 0.15) * 255.0;
	vec3 sunNormal = vec3(dot(WorldSunVec + PlayerPos, vec3(shape2, 0.0, 0.0)), dot(PlayerPos + WorldSunVec, vec3(0.0, shape2, 0.0)), -dot(WorldSunVec, PlayerPos) * 15.0);

	// Moon phase illumination vectors
	vec3[8] phase = vec3[8](
		vec3( -1.0,	 -0.5,	 1.0	),
		vec3( -1.0,	 -0.5,	 0.35	),
		vec3( -1.0,	 -0.5,   0.2	),
		vec3( -1.0,	 -0.5,   0.1	),
		vec3(  1.0,	 0.25,	-1.0	),
		vec3(  1.0,	 0.25,	 0.1	),
		vec3(  1.0,	 0.25,	 0.2	),
		vec3(  1.0,	 0.25,	 0.35	)
	);
	vec3 LightDir = phase[moonPhase];

	// Procedural Lunar Surface (Lunar Maria & Highland Craters)
	vec2 discUV = sunNormal.xy * 0.06;
	float craterNoise = sin(discUV.x * 14.0 + 1.2) * cos(discUV.y * 12.0 - 0.8) 
	                  + sin(discUV.x * 29.0 - discUV.y * 23.0) * 0.45
	                  + sin(discUV.x * 55.0 + discUV.y * 48.0) * 0.25;
	float lunarMaria = clamp(0.72 + 0.28 * sin(craterNoise * 2.2), 0.45, 1.0);

	// Scale halo naturally with Minecraft moonPhase (0 = Full Moon, 4 = New Moon)
	// so a New Moon never casts a bright spotlight halo behind a dark silhouette
	float phaseFullness = abs(float(moonPhase) - 4.0) / 4.0; // 1.0 = Full, 0.0 = New
	float haloScale = mix(0.10, 1.0, phaseFullness);

	// Multi-layer Celestial Moonlight Radiance & Atmospheric Halos
	float innerCorona = exp(-abs(lunarDist) * 180.0) * 0.045 * haloScale;
	float midHalo     = exp(-abs(lunarDist) * 32.0)  * 0.020 * haloScale;
	float outerAura   = exp(-abs(lunarDist) * 7.5)   * 0.008 * haloScale;

	vec3 moonGlowColor = mix(Color, vec3(0.72, 0.86, 1.08), 0.65);

	#if CELESTIAL_EVENT_MODE == 1 || CELESTIAL_EVENT_MODE == 2
		#if CELESTIAL_EVENT_MODE == 2
			float bloodMoonActive = 1.0;
		#else
			float bloodMoonActive = (mod(float(dayNum), 8.0) < 0.5) ? 1.0 : 0.0;
		#endif
		if (bloodMoonActive > 0.5) {
			Color = mix(Color, Color * vec3(2.4, 0.22, 0.14) + vec3(0.45, 0.04, 0.02), 0.92);
			moonGlowColor = vec3(1.65, 0.18, 0.10);
			innerCorona *= 2.4;
			midHalo *= 2.8;
			outerAura *= 3.2;
		}
	#endif

	vec3 lunarHalo = moonGlowColor * (innerCorona + midHalo + outerAura);

	float moonPhaseLighting = pow(clamp(dot(sunNormal, LightDir) / 5.0, 0.0, 1.5), 5.0);
	// Soft silvery earthshine on the shadowed side + delicate glowing rim on New Moon
	float earthshine = 0.035 * lunarMaria;
	float rimGlow = clamp(Shape * 4.0 * pow(shape2 / 200.0, 2.0), 0.0, 1.0) * mix(0.025, 0.008, phaseFullness);
	vec3 moonDisc = Shape * (moonPhaseLighting * lunarMaria + earthshine) * Color + moonGlowColor * rimGlow;

	return moonDisc + lunarHalo;
}

const float pi = 3.141592653589793238462643383279502884197169;



float w0(float a)
{
    return (1.0/6.0)*(a*(a*(-a + 3.0) - 3.0) + 1.0);
}

float w1(float a)
{
    return (1.0/6.0)*(a*a*(3.0*a - 6.0) + 4.0);
}

float w2(float a)
{
    return (1.0/6.0)*(a*(a*(-3.0*a + 3.0) + 3.0) + 1.0);
}

float w3(float a)
{
    return (1.0/6.0)*(a*a*a);
}

float g0(float a)
{
    return w0(a) + w1(a);
}

float g1(float a)
{
    return w2(a) + w3(a);
}

float h0(float a)
{
    return -1.0 + w1(a) / (w0(a) + w1(a));
}

float h1(float a)
{
    return 1.0 + w3(a) / (w2(a) + w3(a));
}

vec4 texture2D_bicubic(sampler2D tex, vec2 uv)
{
	vec4 texelSize = vec4(texelSize,1.0/texelSize);
	uv = uv*texelSize.zw;
	vec2 iuv = floor( uv );
	vec2 fuv = fract( uv );

    float g0x = g0(fuv.x);
    float g1x = g1(fuv.x);
    float h0x = h0(fuv.x);
    float h1x = h1(fuv.x);
    float h0y = h0(fuv.y);
    float h1y = h1(fuv.y);

	vec2 p0 = (vec2(iuv.x + h0x, iuv.y + h0y) - 0.5) * texelSize.xy;
	vec2 p1 = (vec2(iuv.x + h1x, iuv.y + h0y) - 0.5) * texelSize.xy;
	vec2 p2 = (vec2(iuv.x + h0x, iuv.y + h1y) - 0.5) * texelSize.xy;
	vec2 p3 = (vec2(iuv.x + h1x, iuv.y + h1y) - 0.5) * texelSize.xy;

    return g0(fuv.y) * (g0x * texture2D(tex, p0)  +
                        g1x * texture2D(tex, p1)) +
           g1(fuv.y) * (g0x * texture2D(tex, p2)  +
                        g1x * texture2D(tex, p3));
}
vec4 texture2D_bicubic_offset(sampler2D tex, vec2 uv, float noise, float scale)
{
	float offsets = noise * (2.0 * 3.141592653589793238462643383279502884197169);
	vec2 circleOffsets = vec2(sin(offsets), cos(offsets)) * scale;
	
	#ifdef SCREENSHOT_MODE
		circleOffsets = vec2(0.0);
	#endif
	
	vec4 texelSize = vec4(texelSize,1.0/texelSize);
	uv = (uv + texelSize.xy)*texelSize.zw;
	
	vec2 iuv = floor( uv + circleOffsets );
	vec2 fuv = fract( uv + circleOffsets );

    float g0x = g0(fuv.x);
    float g1x = g1(fuv.x);
    float h0x = h0(fuv.x);
    float h1x = h1(fuv.x);
    float h0y = h0(fuv.y);
    float h1y = h1(fuv.y);

	vec2 p0 = (vec2(iuv.x + h0x, iuv.y + h0y) - 0.5) * (texelSize.xy);
	vec2 p1 = (vec2(iuv.x + h1x, iuv.y + h0y) - 0.5) * (texelSize.xy);
	vec2 p2 = (vec2(iuv.x + h0x, iuv.y + h1y) - 0.5) * (texelSize.xy);
	vec2 p3 = (vec2(iuv.x + h1x, iuv.y + h1y) - 0.5) * (texelSize.xy);

    return (g0(fuv.y) * (g0x * texture2D(tex, p0)  +
                        g1x * texture2D(tex, p1)) +
           g1(fuv.y) * (g0x * texture2D(tex, p2)  +
                        g1x * texture2D(tex, p3)));
}

vec2 sphereToCarte(vec3 dir) {
    float lonlat = clamp(atan(-dir.x, -dir.z), -pi, pi);
    return vec2(lonlat * (0.5/pi) +0.5,0.5*dir.y+0.5);
}

vec3 skyFromTex(vec3 pos,sampler2D sampler){
	vec2 p = sphereToCarte(pos);
	return texture2D(sampler,p*texelSize*256.+vec2(18.5,1.5)*texelSize).rgb;
}
vec3 skyFromTexLOD(vec3 pos,sampler2D sampler, float LOD){
	vec2 p = sphereToCarte(pos);
	return texture2DLod(sampler,p*texelSize*256.+vec2(18.5,1.5)*texelSize,LOD).rgb;
}
vec4 skyCloudsFromTex(vec3 pos,sampler2D sampler){
	vec2 p = sphereToCarte(pos);
	return texture2D(sampler,p*texelSize*256.+vec2(18.5+257.,1.5)*texelSize);
}
vec4 skyCloudsFromTexLOD(vec3 pos,sampler2D sampler, float LOD){
	vec2 p = sphereToCarte(pos);
	return texture2DLod(sampler,p*texelSize*256. + vec2(18.5 + 257., 1.5)*texelSize,LOD);
}

vec4 skyCloudsFromTexLOD2(vec3 pos,sampler2D sampler, float LOD){
	vec2 p = sphereToCarte(pos);
	return texture2DLod(sampler,p*texelSize*256. + vec2(256.0 - 256.0*0.12,1.5)*texelSize,LOD);
}