LoadPackage("FusionSystems",false); Read("model.g");
go:=function(b1,b2,c) local S,g,x,v,z,u,d,la,th,E,ge,opp,autE,inn,Fu,t0,A,r;
 S:=Model10(b1,b2,c); g:=GeneratorsOfGroup(S); 
 x:=w->g[1]^co(w)[1]*g[2]^co(w)[2]; v:=w->g[3]^co(w)[1]*g[4]^co(w)[2]; z:=w->g[5]^co(w)[1]*g[6]^co(w)[2]; u:=w->g[7]^co(w)[1]*g[8]^co(w)[2]; d:=w->g[9]^co(w)[1]*g[10]^co(w)[2];
 la:=om; # al=la^-1, ga=la^3: mu=al*ga^3=la^8=1; kappa=al^2 ga^-2=la^-8=1
 th:=GroupHomomorphismByImages(S,S,g,[x(la^3),x(la^3*om),v(la^-1),v(la^-1*om),z(om^0),z(om),u(la^2),u(la^2*om),d(la),d(la*om)]);
 Print(List([b1,b2,c],LogF)," |S| 3^",Length(Pcgs(S))," Lambda acts: ",th<>fail and IsBijective(th)," order ",Order(th),"\n");
 ge:=[v(om^0),v(om),d(om^0),d(om),z(om^0),z(om)]; E:=Subgroup(S,ge); inn:=List(g,y->ConjugatorAutomorphismNC(S,y));
 opp:=List([om^0,om],t->GroupHomomorphismByImages(E,E,ge,[ge[1],ge[2],d(om^0)*v(t),d(om)*v(om*t),ge[5],ge[6]]));
 autE:=Concatenation(opp,List([u(om^0),u(om)],y->GroupHomomorphismByImages(E,E,ge,List(ge,e->e^y))),[GroupHomomorphismByImages(E,E,ge,List(ge,e->Image(th,e)))]);
 Print("|E| = 3^",LogInt(Size(E),3)," |N_S(E)| = 3^",LogInt(Size(Normalizer(S,E)),3)," C_S(E)=E ",Centralizer(S,E)=E," |Aut_F(E)| ",Size(Group(autE)),"\n");
 t0:=Runtime(); Fu:=FusionSystem(S,Concatenation(inn,[th]),[E],[autE]); r:=FS_IsSaturatedWithReason(Fu); Print("saturated: ",r," focal = S: ",FocalSubgroup(Fu)=S," ",Runtime()-t0," ms\n"); end;
