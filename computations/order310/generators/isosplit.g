#############################################################################
##  isosplit.g   IsoLiftSplit( S, T ): IsoLift after splitting off central direct factors C_3.
##
##  Call:   Read( "isolift.g" );;  Read( "isosplit.g" );;   res := IsoLiftSplit( S, T );;
##  Results as for IsoLift: a checked isomorphism S -> T, false (not isomorphic), or a string (no answer).
##
##  IL_SplitCentral( S ): zs = central elements of order 3 whose images form a basis of the image of Omega_1(Z(S)) in
##  S/Phi(S); Z0 = < zs > (elementary abelian, Z0 meets Phi(S) trivially); M = the preimage of a complement of that image in
##  S/Phi(S) (so M contains Phi(S) and is normal). Then S = M x Z0. Returns rec( M, zs, r ) with r = rank(Z0) (or fail if the
##  check |M| |Z0| = |S|, M meet Z0 = 1 fails; never seen).
##  r is an isomorphism invariant, M has no direct factor C_3 (else r would be larger), so by Krull-Remak-Schmidt S and T
##  are isomorphic iff r(S) = r(T) and M(S), M(T) are isomorphic. IsoLiftSplit returns false if r differs, IsoLift( S, T )
##  if r = 0, and otherwise runs IsoLift on the groups M; a found isomorphism of the M is extended by zs(S) -> zs(T) and
##  the result is checked on S (GroupHomomorphismByImages + IsBijective).
##  Why: Aut(S/S_i) contains the large group of maps between M and Z0, which makes the orbits in IsoLift much larger.
##  Validation: 80 pairs at 3^10 with known answers (40 isomorphic, 40 not; 9 of them with r > 0): all correct.
#############################################################################
IL_SplitCentral := function(S)
  local F, Z1, hom, Q, pQ, W, Wb, zs, M, comp, B, v, i;
  F := FrattiniSubgroup(S); Z1 := Omega(Centre(S), 3, 1);
  hom := NaturalHomomorphismByNormalSubgroup(S, F); Q := Image(hom); pQ := Pcgs(Q);
  W := List(GeneratorsOfGroup(Z1), z -> ExponentsOfPcElement(pQ, ImagesRepresentative(hom, z)) * One(GF(3)));
  if W = [] then return rec(M := S, zs := [], r := 0); fi;
  Wb := BaseMat(W);
  if Wb = [] then return rec(M := S, zs := [], r := 0); fi;
  zs := List(Wb, w -> First(AsList(Z1), z -> ExponentsOfPcElement(pQ, ImagesRepresentative(hom, z)) * One(GF(3)) = w));
  B := ShallowCopy(Wb); comp := [];
  for i in [1 .. Length(pQ)] do
    v := ListWithIdenticalEntries(Length(pQ), Zero(GF(3))); v[i] := One(GF(3));
    if RankMat(Concatenation(B, [v])) > Length(B) then Add(B, v); Add(comp, v); fi;
  od;
  M := PreImage(hom, Subgroup(Q, List(comp, c -> PcElementByExponents(pQ, List(c, IntFFE)))));
  if Size(M) * 3^Length(zs) <> Size(S) or Size(Intersection(M, Subgroup(S, zs))) <> 1 then return fail; fi;
  return rec(M := M, zs := zs, r := Length(zs));
end;
IsoLiftSplit := function(S, T)
  local a, b, iS, iT, isoM, gm, im, h;
  a := IL_SplitCentral(S); b := IL_SplitCentral(T);
  if a = fail or b = fail then return IsoLift(S, T); fi;
  if a.r <> b.r then return false; fi;
  if a.r = 0 then return IsoLift(S, T); fi;
  iS := IsomorphismPcGroup(a.M); iT := IsomorphismPcGroup(b.M);
  isoM := IsoLift(Image(iS), Image(iT));
  if isoM = false then return false; fi;
  if IsString(isoM) then return isoM; fi;
  gm := List(Pcgs(a.M), x -> x);
  im := List(gm, x -> PreImagesRepresentative(iT, ImagesRepresentative(isoM, ImagesRepresentative(iS, x))));
  h := GroupHomomorphismByImages(S, T, Concatenation(gm, a.zs), Concatenation(im, b.zs));
  if h = fail or not IsBijective(h) then return "verifyfail"; fi;
  return h;
end;
