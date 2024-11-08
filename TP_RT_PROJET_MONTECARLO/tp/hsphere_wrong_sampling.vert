precision highp float;

uint seed=0;
uint hash( uint x ) {
    x += ( x << 10u );
    x ^= ( x >>  6u );
    x += ( x <<  3u );
    x ^= ( x >> 11u );
    x += ( x << 15u );
    return x;
}

uint hash( uvec2 v ) { return hash( v.x ^ hash(v.y)); }

float random()
{
 seed = seed*22695477u+1u;
 uint v = seed & 0xffffu;
 return float(v)/float(0xffffu);
}

const float M_PI = 3.14159265359;

vec3 sample_hemisphere()
{
	// Algo echantillonnage uniforme hemisphere:
	// Z <- rand entre ? et ?
	// beta <- Z : angle/plan_xy
	// alpha <- rand entre ? et ?
	// x,y,z <- alpha,beta : coord polaire -> cartesienne

	float a = 2.0*PI*random_float();

	float z = random_float();
	//float r = sqrt(1-z*z);
	float r = cos(asin(z));
	float b = 2.0*PI*random_float();


	// fake !!!!!!
	return vec3(r*cos(b) , r*sin(b) , z);
}

// D direction principale de l'hemisphere, normalisée
vec3 random_ray(in vec3 D)
{
	vec3 N = normalize(D);
	//vec3 U = cross(N , normalize(vec3(1,1,1)));
	vec3 U = normalize(cross(abs(N.z) < 0.9 ? vec3(0,0,1) : vec3(1,0,0) , N));
	vec3 V = cross(N,U);
	return mat3(U,V,N) * sample_hemisphere();
	//return normalize(N*random()+U*random()+V*random());

	// Algo orientation échantillon
	// choisir un W normalisé non colineaire à D
	// U orthogonal à D et W
	// V tq U,V,D repère ortho-normé direct
	// mettre  U,V,D dans une  matrice 3x3 de changement de repère M
	// multiplier votre echantillon par M pour bien l'orienter
	// ici par de matrice 4x4 car pas de translation
}


void main()
{
	// param de srand le nombre de random_float appelé dans le shader
	srand(3u);
	vec3 P = random_ray(normalize(normal));
	gl_Position = pvMatrix * vec4(P,1);
}