# S_b = exp(L_b): L_b over GF(5), basis v(s),x(w),u(t),d(r), s,w,t,r in GF(25):
# [v(s),x(w)]=u(sw), [v(s),u(t)]=d(st), [u(t),x(w)]=d(b (tw)^5); class 3 < 5, so BCH gives a group.
LoadPackage("anupq",false);; LoadPackage("autpgrp",false);;
F:=GF(25);; F25:=F;; w0:=Z(25);; bas:=[w0^0,w0];; B:=Basis(F,bas);; one:=One(GF(5));;
co:=function(z) return List(Coefficients(B,z),IntFFE); end;;
# order of the basis: x1 x2 v1 v2 u1 u2 d1 d2  (positions)
br:=function(b,X,Y)   # X,Y = [x,v,u,d] in F^4
  local r; r:=[Zero(F),Zero(F),Zero(F),Zero(F)];
  r[3]:=X[2]*Y[1]-Y[2]*X[1];
  r[4]:=X[2]*Y[3]-Y[2]*X[3] + b*((X[3]*Y[1])^5-(Y[3]*X[1])^5);
  return r; end;;
mul:=function(b,X,Y) local c,i2,i12; c:=br(b,X,Y); i2:=(2*one)^-1; i12:=(12*one)^-1;   # BCH to class 3
  return X+Y+i2*c+i12*(br(b,X,c)-br(b,Y,c)); end;;
# matrix/permutation-free construction: pc presentation via collection of normal forms
E0:=[Zero(F),Zero(F),Zero(F),Zero(F)];;
gens:=[];; for i in [1..4] do for z in bas do e:=ShallowCopy(E0); e[i]:=z; Add(gens,e); od; od;;
inv:=X->-X;;
expo:=function(b,X) # exponents of X as g1^e1...g8^e8
  local r,ex,i,k,g; r:=X; ex:=[]; for i in [1..4] do 
     # peel off the two generators of layer i
     k:=co(r[i]); Append(ex,k);
     g:=mul(b,k[1]*gens[2*i-1],k[2]*gens[2*i]); r:=mul(b,-g,r); od;
  if r<>E0 then Error("peel"); fi; return ex; end;;
mk:=function(b) local Fr,co1,i,j,c,ex,wd,X;
  Fr:=FreeGroup(8); co1:=SingleCollector(Fr,List([1..8],i->5));
  for i in [1..8] do for j in [1..i-1] do  # g_i^g_j
     X:=mul(b,mul(b,-gens[j],gens[i]),gens[j]); ex:=expo(b,X);
     wd:=Product([1..8],k->Fr.(k)^ex[k]); SetConjugate(co1,i,j,wd); od; od;
  return GroupByRws(co1); end;;
