Read("model.g"); F:=AsList(F9); U:=Filtered(F,y->not IsZero(y)); el:=F;
cls:=[]; reps:=[]; for b1 in F do for b2 in F do for c in F do 
  t:=Set(Concatenation(List([1,3],f->List(U,m->[b1^f/m,b2^f*m,c^f*m^2])))); if t[1]=[b1,b2,c] then Add(reps,t[1]); fi; od; od; od;
bij:=t->Length(Set(F,r->t[1]*r+t[2]*r^3))=9;
r1:=Filtered(reps,bij); Print("classes of triples ",Length(reps)," with beta bijective ",Length(r1),"\n");
ok:=0; inv:=[]; for t in r1 do G:=Model10(t[1],t[2],t[3]); if G<>fail and Size(G)=3^10 then ok:=ok+1; Add(inv,[NilpotencyClassOfGroup(G),Exponent(G),Size(Centre(G)),Size(DerivedSubgroup(G)),AbelianInvariants(G)]); fi; od;
Print("consistent, of order 3^10: ",ok," of ",Length(r1),"\n",Collected(inv),"\n"); 
PrintTo("reps.txt",List(r1,t->List(t,LogF)),"\n"); QUIT;
