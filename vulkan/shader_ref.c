/* Independent CPU implementations of the fixed-point shaders for verification.
 * Prints an FNV-1a checksum and optionally writes a PPM preview. No Vulkan dependency.
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <inttypes.h>
#include <string.h>

typedef struct { int x, y, z; } Vec;
static int minmax(int x, int lo, int hi) { return x < lo ? lo : x > hi ? hi : x; }
static unsigned isqrt_u(unsigned x) {
    unsigned r = 0, bit = 1u << 30;
    while (bit > x) bit >>= 2;
    for (; bit; bit >>= 2) {
        if (x >= r + bit) { x -= r + bit; r = (r >> 1) + bit; }
        else r >>= 1;
    }
    return r;
}
static Vec add(Vec a, Vec b) { return (Vec){a.x+b.x,a.y+b.y,a.z+b.z}; }
static Vec sub(Vec a, Vec b) { return (Vec){a.x-b.x,a.y-b.y,a.z-b.z}; }
static Vec scale(Vec a, int k, int d) { return (Vec){a.x*k/d,a.y*k/d,a.z*k/d}; }
static int length(Vec a) { return (int)isqrt_u((unsigned)(a.x*a.x+a.y*a.y+a.z*a.z)); }
static Vec unit(Vec a) { int l = length(a); return scale(a,1024,l ? l : 1); }
static int dot(Vec a, Vec b) { return (a.x*b.x+a.y*b.y+a.z*b.z)/1024; }
static int sphere(Vec p, Vec c, int r) { return length(sub(p,c))-r; }
static int distance_scene(Vec p, int *material) {
    int d = p.y+1000, v;
    *material = 0;
    v = sphere(p,(Vec){-1150,-150,100},850);
    if (v < d) { d=v; *material=1; }
    v = sphere(p,(Vec){850,-250,-350},750);
    if (v < d) { d=v; *material=2; }
    v = sphere(p,(Vec){0,-550,1350},450);
    if (v < d) { d=v; *material=3; }
    int radial = (int)isqrt_u((unsigned)(p.x*p.x+(p.z+1900)*(p.z+1900)));
    v = (int)isqrt_u((unsigned)((radial-900)*(radial-900)+(p.y-50)*(p.y-50)))-200;
    if (v < d) { d=v; *material=4; }
    return d;
}
static int dist(Vec p) { int m; return distance_scene(p,&m); }
static Vec normal_at(Vec p, int material) {
    if (material==0) return (Vec){0,1024,0};
    if (material==1) return unit(sub(p,(Vec){-1150,-150,100}));
    if (material==2) return unit(sub(p,(Vec){850,-250,-350}));
    if (material==3) return unit(sub(p,(Vec){0,-550,1350}));
    int radial=(int)isqrt_u((unsigned)(p.x*p.x+(p.z+1900)*(p.z+1900)));
    if (radial<1) radial=1;
    Vec center={p.x*900/radial,50,-1900+(p.z+1900)*900/radial};
    return unit(sub(p,center));
}
static int tile(int x) { return x >= 0 ? x/700 : -((-x+699)/700); }
static uint32_t pack(Vec c) {
    return (uint32_t)minmax(c.x,0,255) | ((uint32_t)minmax(c.y,0,255)<<8) |
           ((uint32_t)minmax(c.z,0,255)<<16) | UINT32_C(0xff000000);
}
static uint32_t pixel(int x, int y, int n) {
    Vec ray = unit((Vec){(2*x+1-n)*1024/n,(n-2*y-1)*1024/n-384,-1536});
    Vec eye={0,1400,5200}, p=eye;
    int t=0, mat=-1;
    for (int i=0; i<96 && t<14000; ++i) {
        p=add(eye,scale(ray,t,1024));
        int d=distance_scene(p,&mat);
        if (d<12) break;
        mat=-1; t += d > 1 ? d : 1;
    }
    if (mat < 0) {
        int a=minmax((ray.y+1024)/2,0,1024);
        return pack(add((Vec){22,31,54},scale((Vec){92,119,145},a,1024)));
    }
    Vec normal=normal_at(p,mat), light=unit((Vec){-700,1300,900});
    Vec origin=add(p,scale(normal,24,1024));
    int shadow=1024, st=16;
    for (int i=0; i<32 && st<7000; ++i) {
        int d=dist(add(origin,scale(light,st,1024)));
        if (d<12) { shadow=256; break; }
        st += d>8 ? d : 8;
    }
    int ao=minmax(dist(add(p,scale(normal,96,1024)))*256/96,96,256);
    int diffuse=dot(normal,light); if (diffuse<0) diffuse=0;
    diffuse=diffuse*shadow/1024;
    int spec=dot(normal,unit(sub(light,ray))); if (spec<0) spec=0;
    for (int i=0; i<4; ++i) spec=spec*spec/1024;
    spec=spec*shadow/1024;
    Vec base;
    switch (mat) {
    case 0: base=((tile(p.x)+tile(p.z))&1) == 0 ? (Vec){175,181,190} : (Vec){64,75,92}; break;
    case 1: base=(Vec){216,62,44}; break;
    case 2: base=(Vec){28,175,160}; break;
    case 3: base=(Vec){230,165,38}; break;
    default: base=(Vec){138,86,213}; break;
    }
    int brightness=(96+diffuse*800/1024)*ao/256;
    return pack(add(scale(base,brightness,1024),scale((Vec){150,150,150},spec,1024)));
}
static uint32_t wave(int x) {
    int t=x&255;
    return (uint32_t)(t<128 ? t*2 : (255-t)*2);
}
static uint32_t fractal_pixel(int x, int y, int n) {
    const int q=8192;
    int cx=-230*q/100+x*3*q/n, cy=-3*q/2+y*3*q/n;
    int a=0,b=0,k=0;
    for (; k<512; ++k) {
        if (a>2*q || a< -2*q || b>2*q || b< -2*q) break;
        int aa=a*a, bb=b*b;
        if (aa+bb>4*q*q) break;
        int next=(aa-bb)/q+cx;
        b=(2*a*b)/q+cy;
        a=next;
    }
    if (k==512) return UINT32_C(0xff100a18);
    return wave(k*5+32) | (wave(k*5+105)<<8) | (wave(k*5+170)<<16) | UINT32_C(0xff000000);
}
int main(int argc, char **argv) {
    if ((argc != 3 && argc != 4) || (strcmp(argv[2],"scene") && strcmp(argv[2],"fractal"))) return 2;
    char *end=NULL; long n=strtol(argv[1],&end,10);
    if (!*argv[1] || *end || n<8 || n>2048) return 2;
    FILE *preview=NULL;
    if (argc == 4) {
        preview=fopen(argv[3],"wb");
        if (!preview || fprintf(preview,"P6\n%ld %ld\n255\n",n,n) < 0) return 2;
    }
    uint64_t h=UINT64_C(14695981039346656037);
    for (int y=0; y<n; ++y) for (int x=0; x<n; ++x) {
        uint32_t c=!strcmp(argv[2],"scene") ? pixel(x,y,(int)n) : fractal_pixel(x,y,(int)n);
        for (int b=0; b<4; ++b) { h ^= (c>>(8*b))&255u; h *= UINT64_C(1099511628211); }
        if (preview) {
            unsigned char rgb[3]={c&255u,(c>>8)&255u,(c>>16)&255u};
            if (fwrite(rgb,1,3,preview) != 3) return 2;
        }
    }
    if (preview && fclose(preview)) return 2;
    printf("%016" PRIx64 "\n",h);
    return 0;
}
