# order 3^10: x(w), v(s), z(y), u(t), d(r) with s,t,w,y,r in GF(9);  beta(r) = b1 r + b2 r^3
# [v(s),u(t)]=d(st), [z(y),x(w)]=d(y w^3), [u(t),x(w)]=d(b1 t^3 w), [v(s),x(w)]=u(sw) z(beta(s^3 w)) d(s^2 w + b1 s^3 w^4 - b2 s w^6), x(w)^3=d(c w^3)
SizeScreen([4096,24]); SetPrintFormattingStatus("*stdout*",false); LoadPackage("polycyclic",false);
F9:=GF(9); om:=Z(9); co:=function(al) local i,j; for i in [0..2] do for j in [0..2] do if i*om^0+j*om=al then return [i,j]; fi; od; od; end;
LogF:=function(al) if IsZero(al) then return "0"; else return Concatenation("w",String(LogFFE(al,om))); fi; end;
Model10:=function(b1,b2,c) local coll,bas,i,j,W,q,beta,o; o:=0*om; bas:=[om^0,om];
 W:=function(z,u,d) local l,k,e; l:=[]; for k in [[5,z],[7,u],[9,d]] do e:=co(k[2]); if e[1]<>0 then Append(l,[k[1],e[1]]); fi; if e[2]<>0 then Append(l,[k[1]+1,e[2]]); fi; od; return l; end;
 beta:=r->b1*r+b2*r^3; q:=function(s,w) return s^2*w+b1*s^3*w^4-b2*s*w^6; end;
 coll:=FromTheLeftCollector(10); for i in [1..10] do SetRelativeOrder(coll,i,3); od;
 for i in [1,2] do SetPower(coll,i,W(o,o,c*bas[i]^3)); for j in [1,2] do
   SetConjugate(coll,2+j,i,Concatenation([2+j,1],W(beta(bas[j]^3*bas[i]),bas[j]*bas[i],q(bas[j],bas[i]))));
   SetConjugate(coll,4+j,i,Concatenation([4+j,1],W(o,o,bas[j]*bas[i]^3)));
   SetConjugate(coll,6+j,i,Concatenation([6+j,1],W(o,o,b1*bas[j]^3*bas[i])));
   SetConjugate(coll,6+j,2+i,Concatenation([6+j,1],W(o,o,-bas[i]*bas[j]))); od; od;
 UpdatePolycyclicCollector(coll); if not IsConfluent(coll) then return fail; fi;
 return PcGroupFpGroup(Image(IsomorphismFpGroup(PcpGroupByCollectorNC(coll)))); end;
