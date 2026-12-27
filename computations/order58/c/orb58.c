/* orb58.c  Orbits of a matrix group H on invariant subspaces Y of M^* (row vectors over GF(5)).

   M^* is the direct sum of the homogeneous components M_1, .., M_r of an element al; H permutes the components (H normalizes <al>).  A type is a
   vector (i_1, .., i_r), i_j = dim( Y cap M_j ), sum = s <= 3; every invariant Y is the direct sum of the Y cap M_j.  All coordinates are with
   respect to a basis adapted to the components.  For a component with f_j = 1 all subspaces are invariant; for f_j > 1 (an irreducible factor
   of degree f_j) only i_j = 0 and i_j = f_j occur here, and Y cap M_j = <v, v al, ..>.

   input (text): r s ngens ntypes n
     for every component: e_j f_j ; if f_j > 1 the e_j x e_j matrix of al on M_j ; the e_j x n matrix of the values of the basis on the nucleus
     for every generator: the images pi(1..r) (0-based) and for every j the e_j x e_pi(j) block
     the types (closed under the permutations)
   output: one line per orbit of admissible Y (Y cap N^0 = 0): number of the type, size of the orbit, the basis of Y component by component
           (digits; rows separated by ',' ; components separated by ';')
   usage: orb58 < in > out                                                                                                          */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
typedef uint64_t u64; typedef uint32_t u32; typedef unsigned __int128 u128;
#define MAXR 8
#define MAXG 40
static int R,S,NG,NT,N; static int e[MAXR],f[MAXR]; static int al[MAXR][16][16]; static int nv[MAXR][16][64];
static int pi_[MAXG][MAXR]; static int bl[MAXG][MAXR][16][16]; static int (*typ)[MAXR];
/* vectors: nibbles, coordinate 0 in the highest used nibble so that the numerical order is lexicographic */
#define THREE 0x3333333333333333ULL
#define EIGHT 0x8888888888888888ULL
static inline u64 add5(u64 a,u64 b){ u64 s=a+b; u64 t=((s+THREE)&EIGHT)>>3; return s-5*t; }
static inline u64 mul5(u64 a,int c){ switch(c){ case 0: return 0; case 1: return a; case 2: return add5(a,a); case 3: return add5(add5(a,a),a); default: { u64 b=add5(a,a); return add5(b,b);} } }
static const int inv5[5]={0,1,3,2,4};
static inline int dig(u64 v,int en,int j){ return (v>>(4*(en-1-j)))&15; }
/* tables for v -> v*block : chunks of 3 coordinates */
static u64 *tab[MAXG][MAXR]; /* tab[g][j][chunk*4096+x] */
static void mktab(int g,int j){ int en=e[j],k=pi_[g][j],em=e[k]; int nc=(en+2)/3; tab[g][j]=malloc(sizeof(u64)*4096*nc); u64 row[16];
  for(int a=0;a<en;a++){ row[a]=0; for(int b=0;b<em;b++) row[a]|=(u64)bl[g][j][a][b]<<(4*(em-1-b)); }
  for(int c=0;c<nc;c++) for(int x=0;x<4096;x++){ u64 s=0; int ok=1; for(int t=0;t<3;t++){ int d=(x>>(4*t))&15; if(d>4){ok=0;break;} int co=en-1-(3*c+t); if(d && co<0){ok=0;break;} if(d) s=add5(s,mul5(row[co],d)); } tab[g][j][c*4096+x]=ok?s:0; } }
static inline u64 app(int g,int j,u64 v){ u64 s=0; u64 *t=tab[g][j]; while(v){ s=add5(s,t[v&4095]); v>>=12; t+=4096; } return s; }
/* base-5 value of a nibble vector */
static u32 val4[65536]; static u64 p5[28];
static inline u64 tonum(u64 v){ return val4[v&65535]+625ULL*(val4[(v>>16)&65535]+625ULL*(val4[(v>>32)&65535]+625ULL*val4[v>>48])); }
static inline int lead(u64 v,int en){ return en-1-((63-__builtin_clzll(v))>>2); } /* position of the first non-zero coordinate */
/* reduced echelon form of i rows; returns 0 if the rank is smaller */
static inline int rref(u64 *w,int i,int en){
  for(int a=0;a<i;a++){ int b=-1; int bl_=99; for(int c=a;c<i;c++) if(w[c]){ int l=lead(w[c],en); if(l<bl_){bl_=l;b=c;} } if(b<0) return 0; u64 t=w[a]; w[a]=w[b]; w[b]=t;
    int d=dig(w[a],en,bl_); if(d!=1) w[a]=mul5(w[a],inv5[d]); for(int c=0;c<i;c++) if(c!=a){ int d2=dig(w[c],en,bl_); if(d2) w[c]=add5(w[c],mul5(w[a],5-d2)); } }
  return 1; }
/* rank of a subspace given by its reduced echelon form (f = 1), dimension i <= 3, in GF(5)^en */
static u64 off1[MAXR][16],off2[MAXR][16][16],off3[MAXR][16][16][16]; static u64 cntsub[MAXR][4];
static void mkoff(int j){ int en=e[j]; u64 o=0; cntsub[j][0]=1; for(int a=en-1;a>=0;a--){ off1[j][a]=o; o+=p5[en-1-a]; } cntsub[j][1]=o; o=0;
  for(int a=0;a<en;a++) for(int b=a+1;b<en;b++){ off2[j][a][b]=o; o+=p5[(en-1-a-1)]*p5[en-1-b]; } cntsub[j][2]=o; o=0;
  for(int a=0;a<en;a++) for(int b=a+1;b<en;b++) for(int c=b+1;c<en;c++){ off3[j][a][b][c]=o; o+=p5[en-1-a-2]*p5[en-1-b-1]*p5[en-1-c]; } cntsub[j][3]=o; }
static inline u64 delnum(u64 v,int en,int a,int b){ /* base-5 number of the coordinates after position a, with position b (> a) removed */
  int r=en-1-a; u64 m=(r>=16)?~0ULL:((1ULL<<(4*r))-1); v&=m; if(b>=0){ int q=en-1-b; u64 lo=v&((1ULL<<(4*q))-1); u64 hi=v>>(4*(q+1)); v=(hi<<(4*q))|lo; } return tonum(v); }
static inline u64 rnk(int j,int i,const u64 *w){ int en=e[j]; if(i==0) return 0; if(i==1){ int a=lead(w[0],en); return off1[j][a]+delnum(w[0],en,a,-1); }
  if(i==2){ int a=lead(w[0],en),b=lead(w[1],en); return off2[j][a][b]+delnum(w[0],en,a,b)*p5[en-1-b]+delnum(w[1],en,b,-1); }
  { int a=lead(w[0],en),b=lead(w[1],en),c=lead(w[2],en); /* remove b and c from row 0, c from row 1 */
    u64 v=w[0]; int q=en-1-c; u64 lo=v&((1ULL<<(4*q))-1),hi=v>>(4*(q+1)); v=(hi<<(4*q))|lo; /* now a vector of length en-1, b unchanged position */
    u64 r0=delnum(v,en-1,a,b), r1=delnum(w[1],en,b,c), r2=delnum(w[2],en,c,-1); return off3[j][a][b][c]+(r0*p5[en-1-b-1]+r1)*p5[en-1-c]+r2; } }
static inline u64 numto(u64 x,int len){ u64 v=0; for(int t=0;t<len;t++){ v|=(x%5)<<(4*t); x/=5; } return v; }
static inline u64 ins(u64 v,int q){ /* insert a zero nibble at position q (from the right) */ u64 lo=v&((1ULL<<(4*q))-1),hi=v>>(4*q); return (hi<<(4*(q+1)))|lo; }
static void unrnk(int j,int i,u64 x,u64 *w){ int en=e[j]; if(i==0) return;
  if(i==1){ int a=0; for(a=0;a<en;a++) if(x>=off1[j][a] && x<off1[j][a]+p5[en-1-a]) break; w[0]=(1ULL<<(4*(en-1-a)))|numto(x-off1[j][a],en-1-a); return; }
  if(i==2){ int A=-1,B=-1; for(int a=0;a<en && A<0;a++) for(int b=a+1;b<en;b++){ u64 sz=p5[en-2-a]*p5[en-1-b]; if(x>=off2[j][a][b] && x<off2[j][a][b]+sz){A=a;B=b;break;} } x-=off2[j][A][B]; u64 y=x%p5[en-1-B]; x/=p5[en-1-B];
    w[1]=(1ULL<<(4*(en-1-B)))|numto(y,en-1-B); w[0]=(1ULL<<(4*(en-1-A)))|ins(numto(x,en-2-A),en-1-B); return; }
  { int A=-1,B=-1,C=-1; for(int a=0;a<en && A<0;a++) for(int b=a+1;b<en && A<0;b++) for(int c=b+1;c<en;c++){ u64 sz=p5[en-3-a]*p5[en-2-b]*p5[en-1-c]; if(x>=off3[j][a][b][c] && x<off3[j][a][b][c]+sz){A=a;B=b;C=c;break;} } x-=off3[j][A][B][C];
    u64 r2=x%p5[en-1-C]; x/=p5[en-1-C]; u64 r1=x%p5[en-2-B]; x/=p5[en-2-B];
    w[2]=(1ULL<<(4*(en-1-C)))|numto(r2,en-1-C); w[1]=(1ULL<<(4*(en-1-B)))|ins(numto(r1,en-2-B),en-1-C);
    u64 v=numto(x,en-3-A); v=ins(v,en-1-B-1); v=ins(v,en-1-C); w[0]=(1ULL<<(4*(en-1-A)))|v; return; } }
/* components with f > 1 : list of the subspaces <v, v al, ..> sorted by the first row */
static u64 *flist[MAXR]; static u64 fcnt[MAXR];
static u64 alapp(int j,u64 v){ int en=e[j]; u64 s=0; for(int a=0;a<en;a++){ int d=dig(v,en,a); if(d){ u64 row=0; for(int b=0;b<en;b++) row|=(u64)al[j][a][b]<<(4*(en-1-b)); s=add5(s,mul5(row,d)); } } return s; }
static void fspan(int j,u64 v,u64 *w){ w[0]=v; for(int a=1;a<f[j];a++) w[a]=alapp(j,w[a-1]); if(!rref(w,f[j],e[j])){ fprintf(stderr,"rank\n"); exit(2);} }
static void mkf(int j){ u64 c=0; int en=e[j]; u64 tot=(p5[en]-1)/(p5[f[j]]-1); flist[j]=malloc(sizeof(u64)*(tot+1)); u64 w[4];
  for(int a=en-1;a>=0;a--) for(u64 x=0;x<p5[en-1-a];x++){ u64 v=(1ULL<<(4*(en-1-a)))|numto(x,en-1-a); fspan(j,v,w); if(w[0]==v) flist[j][c++]=v; }
  if(c!=tot){ fprintf(stderr,"component %d: %llu subspaces, expected %llu\n",j,(unsigned long long)c,(unsigned long long)tot); exit(2);} fcnt[j]=c; }
static u64 frank(int j,u64 v){ u64 lo=0,hi=fcnt[j]; while(hi-lo>1){ u64 m=(lo+hi)/2; if(flist[j][m]<=v) lo=m; else hi=m; } if(flist[j][lo]!=v){ fprintf(stderr,"frank\n"); exit(2);} return lo; }
static u64 sizecomp(int j,int i){ if(i==0) return 1; if(f[j]==1) return cntsub[j][i]; if(i==f[j]) return fcnt[j]; return 0; }
static void getsub(int j,int i,u64 x,u64 *w){ if(i==0) return; if(f[j]==1) unrnk(j,i,x,w); else fspan(j,flist[j][x],w); }
static u64 ranksub(int j,int i,u64 *w){ if(i==0) return 0; if(f[j]==1) return rnk(j,i,w); return frank(j,w[0]); }
static u64 image(int g,int j,int i,const u64 *w){ if(i==0) return 0; u64 z[4]; int k=pi_[g][j]; for(int a=0;a<i;a++) z[a]=app(g,j,w[a]); if(!rref(z,i,e[k])){ fprintf(stderr,"singular block\n"); exit(2);} return ranksub(k,i,z); }
/* admissible: the i x n matrix of values has rank i */
static int adm(int j,int i,const u64 *w){ if(i==0) return 1; int A[4][64]; for(int a=0;a<i;a++) for(int c=0;c<N;c++){ int s=0; for(int b=0;b<e[j];b++) s+=dig(w[a],e[j],b)*nv[j][b][c]; A[a][c]=s%5; }
  int rk=0; for(int c=0;c<N && rk<i;c++){ int p=-1; for(int a=rk;a<i;a++) if(A[a][c]){p=a;break;} if(p<0) continue; if(p!=rk) for(int d=0;d<N;d++){int t=A[p][d];A[p][d]=A[rk][d];A[rk][d]=t;} int iv=inv5[A[rk][c]];
    for(int a=rk+1;a<i;a++) if(A[a][c]){ int q=(5-(A[a][c]*iv)%5)%5; for(int d=0;d<N;d++) A[a][d]=(A[a][d]+q*A[rk][d])%5; } rk++; } return rk==i; }
static u32 *par; static inline u32 find(u32 x){ while(par[x]!=x){ par[x]=par[par[x]]; x=par[x]; } return x; }
int main(void){ p5[0]=1; for(int i=1;i<28;i++) p5[i]=5*p5[i-1]; for(int x=0;x<65536;x++){ int v=0; for(int t=3;t>=0;t--) v=5*v+((x>>(4*t))&15); val4[x]=v; }
  if(scanf("%d %d %d %d %d",&R,&S,&NG,&NT,&N)!=5) return 1; if(R>MAXR||NG>MAXG||N>64){ fprintf(stderr,"limits\n"); return 1; }
  #define RD(x) if(scanf("%d",&(x))!=1){ fprintf(stderr,"input\n"); return 1; }
  for(int j=0;j<R;j++){ RD(e[j]); RD(f[j]); if(e[j]>16){ fprintf(stderr,"component too large\n"); return 1;} if(f[j]>1) for(int a=0;a<e[j];a++) for(int b=0;b<e[j];b++) RD(al[j][a][b]); for(int a=0;a<e[j];a++) for(int c=0;c<N;c++) RD(nv[j][a][c]); }
  for(int g=0;g<NG;g++){ for(int j=0;j<R;j++) RD(pi_[g][j]); for(int j=0;j<R;j++) for(int a=0;a<e[j];a++) for(int b=0;b<e[pi_[g][j]];b++) RD(bl[g][j][a][b]); }
  typ=calloc(NT,sizeof(*typ)); for(int t=0;t<NT;t++) for(int j=0;j<R;j++) RD(typ[t][j]);
  int need[MAXR]; memset(need,0,sizeof need); for(int t=0;t<NT;t++) for(int j=0;j<R;j++) if(typ[t][j]) need[j]=1;
  for(int j=0;j<R;j++) if(e[j]){ if(f[j]==1) mkoff(j); else if(need[j]) mkf(j); }
  for(int g=0;g<NG;g++) for(int j=0;j<R;j++) if(e[j]) mktab(g,j);
  u64 *offt=malloc(sizeof(u64)*(NT+1)); offt[0]=0; for(int t=0;t<NT;t++){ u64 z=1; for(int j=0;j<R;j++) z*=sizecomp(j,typ[t][j]); offt[t+1]=offt[t]+z; }
  u64 tot=offt[NT]; if(tot>4000000000ULL){ fprintf(stderr,"too many subspaces: %llu\n",(unsigned long long)tot); return 3; }
  int *tim=malloc(sizeof(int)*NT*(NG+1)); for(int g=0;g<NG;g++) for(int t=0;t<NT;t++){ int q[MAXR]; memset(q,0,sizeof q); for(int j=0;j<R;j++) q[pi_[g][j]]=typ[t][j]; int k; for(k=0;k<NT;k++){ int ok=1; for(int j=0;j<R;j++) if(typ[k][j]!=q[j]) ok=0; if(ok) break; } if(k==NT){ fprintf(stderr,"types not closed\n"); return 4; } tim[g*NT+t]=k; }
  par=malloc(sizeof(u32)*tot); if(!par){ fprintf(stderr,"memory\n"); return 5; } for(u64 x=0;x<tot;x++) par[x]=(u32)x;
  for(int t=0;t<NT;t++){ int act[4],na=0; for(int j=0;j<R;j++) if(typ[t][j]) act[na++]=j;
    /* images of the factors: tables if there are at least two factors */
    u64 sz[4]; for(int a=0;a<na;a++) sz[a]=sizecomp(act[a],typ[t][act[a]]);
    for(int g=0;g<NG;g++){ int t2=tim[g*NT+t]; u64 mult[MAXR]; { u64 z=1; for(int j=R-1;j>=0;j--){ mult[j]=z; z*=sizecomp(j,typ[t2][j]); } }
      if(na==1){ int j=act[0],i=typ[t][j]; u64 w[4]; for(u64 x=0;x<sz[0];x++){ getsub(j,i,x,w); u64 y=offt[t2]+image(g,j,i,w)*mult[pi_[g][j]]; u32 a=find((u32)(offt[t]+x)),b=find((u32)y); if(a<b) par[b]=a; else if(b<a) par[a]=b; } }
      else { u32 *im[4]; for(int a=0;a<na;a++){ int j=act[a],i=typ[t][j]; im[a]=malloc(sizeof(u32)*sz[a]); u64 w[4]; for(u64 x=0;x<sz[a];x++){ getsub(j,i,x,w); im[a][x]=(u32)image(g,j,i,w); } }
        u64 x=offt[t]; if(na==2){ u64 m0=mult[pi_[g][act[0]]],m1=mult[pi_[g][act[1]]]; for(u64 x0=0;x0<sz[0];x0++){ u64 y0=offt[t2]+im[0][x0]*m0; for(u64 x1=0;x1<sz[1];x1++,x++){ u32 a=find((u32)x),b=find((u32)(y0+im[1][x1]*m1)); if(a<b) par[b]=a; else if(b<a) par[a]=b; } } }
        else { u64 m0=mult[pi_[g][act[0]]],m1=mult[pi_[g][act[1]]],m2=mult[pi_[g][act[2]]]; for(u64 x0=0;x0<sz[0];x0++) for(u64 x1=0;x1<sz[1];x1++){ u64 y0=offt[t2]+im[0][x0]*m0+im[1][x1]*m1; for(u64 x2=0;x2<sz[2];x2++,x++){ u32 a=find((u32)x),b=find((u32)(y0+im[2][x2]*m2)); if(a<b) par[b]=a; else if(b<a) par[a]=b; } } }
        for(int a=0;a<na;a++) free(im[a]); } } }
  /* orbit sizes */
  u32 *siz=calloc(tot,sizeof(u32)); if(!siz){ fprintf(stderr,"memory\n"); return 5; } for(u64 x=0;x<tot;x++) siz[find((u32)x)]++;
  u64 norb=0,adY=0,allorb=0; for(int t=0;t<NT;t++) for(u64 x=offt[t];x<offt[t+1];x++) if(par[x]==x){ allorb++; u64 y=x-offt[t]; u64 idx[MAXR]; for(int j=R-1;j>=0;j--){ u64 z=sizecomp(j,typ[t][j]); idx[j]=y%z; y/=z; }
      int ok=1; u64 w[MAXR][4]; for(int j=0;j<R && ok;j++) if(typ[t][j]){ getsub(j,typ[t][j],idx[j],w[j]); ok=adm(j,typ[t][j],w[j]); } if(!ok) continue;
      norb++; adY+=siz[x]; printf("%d %u ",t,siz[x]); for(int j=0;j<R;j++){ if(j) putchar(';'); for(int a=0;a<typ[t][j];a++){ if(a) putchar(','); for(int b=0;b<e[j];b++) putchar('0'+dig(w[j][a],e[j],b)); } } putchar('\n'); }
  printf("# orbits %llu admissible %llu of %llu subspaces, all orbits %llu\n",(unsigned long long)norb,(unsigned long long)adY,(unsigned long long)tot,(unsigned long long)allorb); return 0; }
