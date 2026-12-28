/* second_orbits.c    Second enumeration of the groups S of order 5^8 (results: second_enumeration.txt), second way: the orbits of N_A(T) on the T-invariant subspaces Y of dimension s of the dual space of M (see second_automorphisms.g).

   gcc -O2 -o second_orbits second_orbits.c ;  second_orbits [LIMIT] < jobs     (started by second_automorphisms.py; a job with more than LIMIT subspaces gives only the line "BIG id number of subspaces")

   Input, for every T:  J id s m e0 e1 e2 e3 mask nN nG ngen cond nY      e_j = dimension of the eigenspace of T for the eigenvalue 2^j in GF(5); the basis is adapted to the eigenspaces;
                                                                          mask: bit j is set if 2^j is an eigenvalue on P (only the Y which give the eigenvalues 2, 3, 4 on S are taken; mask 14: no condition)
      nN rows: basis of N^0;   nG rows: basis of the annihilator of the last term of the lower central series, cond = 1: Y is not contained in it, cond = 2: Y is contained in it (this gives the class of S);
      ngen matrices m x m: generators of N_A(T);   nY times: size of the orbit (from the list) and the s rows of Y.
   Output:  R id subspaces orbits nY different bad size        orbits = number of orbits of allowable Y with the condition cond;  different = number of different orbits among the nY entries of the list;
                                                                bad = number of entries which are not T-invariant of dimension s, not allowable or without the condition;  size = number of entries with a wrong size of the orbit

   Every T-invariant subspace Y = Y0+Y1+Y2+Y3 (Yj in the eigenspace j) has an exact number (from the pivots and the free entries of the reduced echelon forms of the Yj); the orbits are found by union-find on these numbers, 4 bytes for each subspace.
   The conditions are tested for one representative of every orbit. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
typedef uint64_t U; typedef uint32_t u32; typedef signed char V;
static int m,s,e[4],off[5],blk[32],nN,nG,ngen,exP,cond,nY;
static int cmpU(const void*a,const void*b){U x=*(const U*)a,y=*(const U*)b;return x<y?-1:x>y;} static V N[32][32],G[32][32],g[128][32][32]; static const int inv5[5]={0,1,3,2,4};
static int rref(V *a,int r,int c){int i,j,k,p,rk=0;for(p=0;p<c&&rk<r;p++){for(i=rk;i<r&&!a[i*32+p];i++);if(i==r)continue;if(i!=rk)for(j=0;j<c;j++){V t=a[i*32+j];a[i*32+j]=a[rk*32+j];a[rk*32+j]=t;}int q=inv5[a[rk*32+p]];if(q!=1)for(j=0;j<c;j++)a[rk*32+j]=a[rk*32+j]*q%5;for(k=0;k<r;k++)if(k!=rk&&a[k*32+p]){q=5-a[k*32+p];for(j=0;j<c;j++)a[k*32+j]=(a[k*32+j]+q*a[rk*32+j])%5;}rk++;}return rk;}
/* packed vectors: 4 bits per coordinate, coordinate 0 of the block at the highest used position; block dimension at most 16 */
static inline U add(U a,U b){U t=a+b;U k=((t+0x3333333333333333ULL)&0x8888888888888888ULL)>>3;return t-k*5;}
static inline U mul(U a,int c){switch(c){case 0:return 0;case 1:return a;case 2:return add(a,a);case 3:return add(add(a,a),a);default:{U b=add(a,a);return add(b,b);}}}
/* Grassmannians: for block dimension n and r: pivot sets and offsets */
typedef struct {int n,r,cnt;int piv[1100][3];U offs[1100];int fcol[1100][3][16],fn[1100][3];int id[1<<16];U size;} Gr; static Gr *gr[17][4]; static U p5[28];
static Gr *mk(int n,int r){if(gr[n][r])return gr[n][r];Gr *q=calloc(1,sizeof(Gr));q->n=n;q->r=r;memset(q->id,-1,sizeof q->id);U o=0;int a[3];int tot=0;
  for(int mask=0;mask<(1<<n);mask++){if(__builtin_popcount(mask)!=r)continue;int k=0;for(int i=0;i<n;i++)if(mask>>i&1)a[k++]=i;if(tot==1100){puts("pivots");exit(1);}int f=0;for(int i=0;i<r;i++){q->piv[tot][i]=a[i];int c=0;for(int j=a[i]+1;j<n;j++)if(!(mask>>j&1))q->fcol[tot][i][c++]=j;q->fn[tot][i]=c;f+=c;}q->offs[tot]=o;o+=p5[f];q->id[mask]=tot;tot++;}
  q->cnt=tot;q->size=o;gr[n][r]=q;return q;}
static inline int dig(U a,int n,int i){return (a>>(4*(n-1-i)))&15;}
/* rank of the r-dimensional subspace spanned by w[0..r-1] (changed to reduced echelon form) */
static inline U rankW(Gr *q,U *w){int r=q->r,n=q->n;if(r==0)return 0;int mask=0,pv[3];for(int i=0;i<r;i++){int b=-1,bp=99;for(int k=i;k<r;k++)if(w[k]){int p=n-1-(63-__builtin_clzll(w[k]))/4;if(p<bp){bp=p;b=k;}}if(b<0){puts("rank");exit(1);}U t=w[b];w[b]=w[i];w[i]=mul(t,inv5[dig(t,n,bp)]);pv[i]=bp;mask|=1<<bp;for(int k=0;k<r;k++)if(k!=i){int c=dig(w[k],n,bp);if(c)w[k]=add(w[k],mul(w[i],5-c));}}
  int id=q->id[mask];U x=0;for(int i=0;i<r;i++){int *fc=q->fcol[id][i],f=q->fn[id][i];for(int j=0;j<f;j++)x=x*5+dig(w[i],n,fc[j]);}return q->offs[id]+x;}
static void unrankW(Gr *q,U x,U *w){int r=q->r,n=q->n;if(r==0)return;int lo=0,hi=q->cnt-1;while(lo<hi){int md=(lo+hi+1)/2;if(q->offs[md]<=x)lo=md;else hi=md-1;}x-=q->offs[lo];for(int i=r-1;i>=0;i--){w[i]=1ULL<<(4*(n-1-q->piv[lo][i]));for(int j=q->fn[lo][i]-1;j>=0;j--){w[i]|=(x%5)<<(4*(n-1-q->fcol[lo][i][j]));x/=5;}}}
static u32 *uf;static inline u32 fnd(u32 x){while(uf[x]!=x){uf[x]=uf[uf[x]];x=uf[x];}return x;}
static U *ct[4][4];   /* chunk tables: block j, chunk c: 65536 packed images */
int main(int ac,char **av){U LIM=ac>1?strtoull(av[1],0,10):1000000000ULL;char id[64],c;int i,j,k,x;p5[0]=1;for(i=1;i<28;i++)p5[i]=5*p5[i-1];for(i=0;i<4;i++)for(j=0;j<4;j++)ct[i][j]=malloc(65536*sizeof(U));
 while(scanf(" %c",&c)==1){if(c!='J'){puts("format");return 1;}if(scanf("%63s%d%d%d%d%d%d%d%d%d%d%d%d",id,&s,&m,e,e+1,e+2,e+3,&exP,&nN,&nG,&ngen,&cond,&nY)!=13||m>31||ngen>127||s>3){puts("size");return 1;}
  off[0]=0;for(i=0;i<4;i++){if(e[i]>16){puts("block");return 1;}off[i+1]=off[i]+e[i];for(j=off[i];j<off[i+1];j++)blk[j]=i;}if(off[4]!=m){puts("dims");return 1;}memset(N,0,sizeof N);memset(G,0,sizeof G);
  for(i=0;i<nN;i++)for(j=0;j<m;j++){if(scanf("%d",&x)!=1)return 1;N[i][j]=x;}for(i=0;i<nG;i++)for(j=0;j<m;j++){if(scanf("%d",&x)!=1)return 1;G[i][j]=x;}for(k=0;k<ngen;k++)for(i=0;i<m;i++)for(j=0;j<m;j++){if(scanf("%d",&x)!=1)return 1;g[k][i][j]=x;}
  U *ysz=malloc((nY+1)*sizeof(U)),*yr=malloc((nY+1)*sizeof(U));V *yv=malloc((size_t)(nY+1)*s*m);for(i=0;i<nY;i++){unsigned long long z;if(scanf("%llu",&z)!=1)return 1;ysz[i]=z;for(j=0;j<s*m;j++){if(scanf("%d",&x)!=1)return 1;yv[(size_t)i*s*m+j]=x;}}
  /* parts */ int R[64][4],np=0;U po[65];static int pid[4][4][4][4];memset(pid,-1,sizeof pid);U tot=0;int r[4];
  for(r[0]=0;r[0]<=s&&r[0]<=e[0];r[0]++)for(r[1]=0;r[0]+r[1]<=s&&r[1]<=e[1];r[1]++)for(r[2]=0;r[0]+r[1]+r[2]<=s&&r[2]<=e[2];r[2]++){r[3]=s-r[0]-r[1]-r[2];if(r[3]>e[3])continue;x=exP;for(j=0;j<4;j++)if(r[j])x|=1<<j;if((x&14)!=14)continue;U z=1;for(j=0;j<4;j++)z*=mk(e[j],r[j])->size;memcpy(R[np],r,sizeof r);pid[r[0]][r[1]][r[2]][r[3]]=np;po[np]=tot;tot+=z;np++;}po[np]=tot;
  if(tot>LIM||tot>4294967295ULL){printf("BIG %s %llu\n",id,(unsigned long long)tot);fflush(stdout);free(ysz);free(yr);free(yv);continue;}uf=malloc((tot+1)*sizeof(u32));if(!uf){puts("memory");return 1;}for(U q=0;q<tot;q++)uf[q]=q;
  for(k=0;k<ngen;k++){int sg[4];for(j=0;j<4;j++){sg[j]=-1;for(i=off[j];i<off[j+1];i++)for(x=0;x<m;x++)if(g[k][i][x]){if(sg[j]<0)sg[j]=blk[x];else if(sg[j]!=blk[x]){puts("blocks");return 1;}}if(e[j]==0)continue;if(e[sg[j]]!=e[j]){puts("block dimension");return 1;}}
    /* empty blocks: complete sg to a permutation of the blocks */ {int us=0;for(j=0;j<4;j++)if(e[j])us|=1<<sg[j];for(j=0;j<4;j++)if(!e[j]){for(i=0;us>>i&1;i++);sg[j]=i;us|=1<<i;if(e[i]){puts("empty block");return 1;}}if(us!=15){puts("perm");return 1;}}
    for(j=0;j<4;j++){U im[16];int n=e[j];for(i=0;i<n;i++){im[i]=0;for(x=0;x<n;x++)im[i]|=(U)g[k][off[j]+i][off[sg[j]]+x]<<(4*(n-1-x));}
      for(int ch=0;ch*4<n;ch++){U *T=ct[j][ch];for(int v=0;v<65536;v++){U y=0;int ok=1;for(int b=0;b<4;b++){int d=v>>(4*b)&15;if(!d)continue;int po4=ch*4+b;if(d>4||po4>=n){ok=0;break;}y=add(y,mul(im[n-1-po4],d));}T[v]=ok?y:~0ULL;}}}
    for(int p=0;p<np;p++){int *rr=R[p],r2[4];for(j=0;j<4;j++)r2[sg[j]]=rr[j];int p2=pid[r2[0]][r2[1]][r2[2]][r2[3]];if(p2<0){puts("part");return 1;}Gr *A[4],*B[4];U sz[4];for(j=0;j<4;j++){A[j]=mk(e[j],rr[j]);sz[j]=A[j]->size;}for(j=0;j<4;j++)B[j]=mk(e[j],r2[j]);
      /* image ranks for the factors: small factors by tables */ U *tb[4];int big=-1;for(j=0;j<4;j++){tb[j]=0;if(sz[j]>1&&(big<0||sz[j]>sz[big]))big=j;}
      for(j=0;j<4;j++){if(j==big)continue;tb[j]=malloc(sz[j]*sizeof(U));for(U q=0;q<sz[j];q++){U w[3];unrankW(A[j],q,w);for(i=0;i<rr[j];i++){U y=0;for(int ch=0;ch*4<e[j];ch++)y=add(y,ct[j][ch][w[i]>>(16*ch)&65535]);w[i]=y;}tb[j][q]=rankW(B[sg[j]],w);}}
      U mu[4],mu2[4];mu[3]=1;mu2[3]=1;for(j=2;j>=0;j--){mu[j]=mu[j+1]*sz[j+1];mu2[j]=mu2[j+1]*B[j+1]->size;}if(big<0)big=0;
      int o1=big==0?1:0,o2=big<=1?2:1,o3=big<=2?3:2;for(U q=0;q<sz[big];q++){U y0;if(tb[big])y0=tb[big][q];else{U w[3];unrankW(A[big],q,w);for(i=0;i<rr[big];i++){U y=0;for(int ch=0;ch*4<e[big];ch++)y=add(y,ct[big][ch][w[i]>>(16*ch)&65535]);w[i]=y;}y0=rankW(B[sg[big]],w);}
        U s0=po[p]+q*mu[big],d0=po[p2]+y0*mu2[sg[big]];for(U a=0;a<sz[o1];a++)for(U b=0;b<sz[o2];b++)for(U d=0;d<sz[o3];d++){U f=s0+a*mu[o1]+b*mu[o2]+d*mu[o3],t=d0+tb[o1][a]*mu2[sg[o1]]+tb[o2][b]*mu2[sg[o2]]+tb[o3][d]*mu2[sg[o3]];u32 u=fnd(f),v=fnd(t);if(u<v)uf[v]=u;else uf[u]=v;}}
      for(j=0;j<4;j++)free(tb[j]);}}
  /* representatives */ U orb=0;int p=0;for(U q=0;q<tot;q++){if(uf[q]!=q)continue;while(q>=po[p+1])p++;U z=q-po[p];V t[64*32],w0[8*32];memset(w0,0,sizeof w0);int row=0;U id4[4];for(j=3;j>=0;j--){U sz=mk(e[j],R[p][j])->size;id4[j]=z%sz;z/=sz;}for(j=0;j<4;j++){U w[3];unrankW(mk(e[j],R[p][j]),id4[j],w);for(i=0;i<R[p][j];i++,row++)for(x=0;x<e[j];x++)w0[row*32+off[j]+x]=dig(w[i],e[j],x);}
    memset(t,0,sizeof t);memcpy(t,w0,s*32);memcpy(t+s*32,N,nN*32);if(rref(t,s+nN,m)!=s+nN)continue;memcpy(t,w0,s*32);memcpy(t+s*32,G,nG*32);if((rref(t,s+nG,m)==nG)!=(cond==2))continue;orb++;}
  /* the entries of the list */ U nb=0,ns=0,nd=0;for(int y=0;y<nY;y++){V t[64*32],w0[8*32];memset(w0,0,sizeof w0);for(i=0;i<s;i++)for(x=0;x<m;x++)w0[i*32+x]=yv[(size_t)y*s*m+i*m+x];yr[y]=~0ULL;int ok=rref(w0,s,m)==s;int rr[4]={0,0,0,0};U w[4][3];memset(w,0,sizeof w);
    for(i=0;ok&&i<s;i++){int pv=0;while(!w0[i*32+pv])pv++;int b=blk[pv];for(x=0;x<m;x++)if(w0[i*32+x]&&blk[x]!=b)ok=0;if(!ok)break;for(x=0;x<e[b];x++)w[b][rr[b]]|=(U)w0[i*32+off[b]+x]<<(4*(e[b]-1-x));rr[b]++;}
    if(ok){memset(t,0,sizeof t);memcpy(t,w0,s*32);memcpy(t+s*32,N,nN*32);if(rref(t,s+nN,m)!=s+nN)ok=0;memset(t,0,sizeof t);memcpy(t,w0,s*32);memcpy(t+s*32,G,nG*32);if((rref(t,s+nG,m)==nG)!=(cond==2))ok=0;}
    int pp=ok?pid[rr[0]][rr[1]][rr[2]][rr[3]]:-1;if(pp<0){nb++;continue;}U z=0;for(j=0;j<4;j++){Gr *q=mk(e[j],rr[j]);z=z*q->size+rankW(q,w[j]);}yr[y]=fnd(po[pp]+z);}
  {U *so=malloc((nY+1)*sizeof(U)),*cn=calloc(nY+1,sizeof(U));memcpy(so,yr,nY*sizeof(U));qsort(so,nY,sizeof(U),cmpU);for(i=0;i<nY;i++)if(so[i]!=~0ULL&&(i==0||so[i]!=so[i-1]))so[nd++]=so[i];
   unsigned char *bm=calloc(tot/8+1,1);for(U q=0;q<nd;q++)bm[so[q]>>3]|=1<<(so[q]&7);for(U q=0;q<tot;q++){U r0=fnd(q);if(bm[r0>>3]>>(r0&7)&1){U lo=0,hi=nd-1;while(lo<hi){U md=(lo+hi)/2;if(so[md]<r0)lo=md+1;else hi=md;}cn[lo]++;}}
   for(i=0;i<nY;i++)if(yr[i]!=~0ULL){U lo=0,hi=nd-1;while(lo<hi){U md=(lo+hi)/2;if(so[md]<yr[i])lo=md+1;else hi=md;}if(cn[lo]!=ysz[i])ns++;}free(so);free(cn);free(bm);}

  printf("R %s %llu %llu %d %llu %llu %llu\n",id,(unsigned long long)tot,(unsigned long long)orb,nY,(unsigned long long)nd,(unsigned long long)nb,(unsigned long long)ns);fflush(stdout);free(uf);free(ysz);free(yr);free(yv);}return 0;}
