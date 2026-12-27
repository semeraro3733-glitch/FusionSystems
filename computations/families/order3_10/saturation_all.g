Read("saturation.g"); F:=AsList(F9);; U:=Filtered(F,y->not IsZero(y));; reps:=[];;
for b1 in F do for b2 in F do for c in F do t:=Set(Concatenation(List([1,3],f->List(U,m->[b1^f/m,b2^f*m,c^f*m^2])))); if t[1]=[b1,b2,c] and Length(Set(F,r->b1*r+b2*r^3))=9 then Add(reps,t[1]); fi; od; od; od;
for i in Filtered([1..Length(reps)],i->i mod 4=K) do Print("#",i," "); go(reps[i][1],reps[i][2],reps[i][3]); od; Print("FIN\n"); QUIT;
