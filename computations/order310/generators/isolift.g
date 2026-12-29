#############################################################################
##  isolift.g   IsoLift( S, T ): isomorphism test for finite 3-groups S, T given as pc groups.
##
##  Call:   LoadPackage( "autpgrp" );; LoadPackage( "datastructures" );;  Read( "isolift.g" );;   res := IsoLift( S, T );;
##  Tested with GAP 4.16.1, autpgrp 1.12.0, datastructures 0.4.3. Only for p = 3 (GF(3) is fixed in IL_Canon and IL_Key).
##  Uses internal functions of autpgrp (InitAutomorphismGroupOver, PGFingerprint, PGMatrixOrbitStabilizer, PGMultList,
##  LinearActionAutGrp, InduceAutGroup, AddInfoCover, SubstituteDef, IncorporateCentralRelations,
##  RenumberHighestWeightGenerators, SumMat@AutPGrp) and sets the autpgrp flags CHOP_MULT := true, NICE_STAB := true,
##  USE_LABEL := false (the values that AutomorphismGroupPGroup sets itself).
##
##  Method: the algorithm of AutomorphismGroupPGroup (autpgrp) is run for S, and T is carried along. S_i, T_i: the lower
##  exponent-3 central series. Start: an element of GL(d,3) that maps the labelled points of S/Phi(S) to those of
##  T/Phi(T) (labels by PGFingerprint, as in autpgrp). Step i: the 3-covering group P of S/S_i maps onto S/S_(i+1) and,
##  through the isomorphism S/S_i -> T/T_i found so far, onto T/T_(i+1); the two kernels are allowable subgroups U_S, U_T.
##  An isomorphism S/S_i -> T/T_i lifts to S/S_(i+1) -> T/T_(i+1) iff it maps U_S to U_T. IsoLift searches Aut(S/S_i)
##  (computed as in autpgrp) for an element mapping U_S to U_T, with an orbit-transporter along the same series of
##  subspaces that PGOrbitStabilizerBySeries uses; the stabiliser of U_S is Aut(S/S_(i+1)) for the next step.
##
##  Results:
##    a group homomorphism S -> T: the groups are isomorphic. It is always checked at the end (GroupHomomorphismByImages on the generators, then
##       IsBijective), so this answer is proved.
##    false: not isomorphic. Either an invariant differs (order, rank, the sizes in the lower exponent-3 central series, the labelled
##       partition of the points of S/Phi(S)), or at some step U_T is not in the orbit of U_S under Aut(S/S_i), so that
##       S/S_(i+1) and T/T_(i+1) are not isomorphic. There is no certificate for this answer: it rests on the correctness of the program.
##    a string: no answer. "limit": an orbit got more than IL_LIMIT (10^6) points. "noepi", "verifyfail": should not
##       happen (never seen). Nothing is decided then. (iso.g adds a time limit for each pair.)
##  IL_STATS.maxorb, IL_STATS.steps: largest orbit and number of orbit steps (set IL_STATS := rec( maxorb := 0,
##  steps := 0 ) before a call to measure it).
##
##  Experience at 3^9 and 3^10: 147 pairs whose answer was known from canonical codes (100 isomorphic, 47 not): all
##  answers correct, at most 3.8 s per pair, largest orbit 1162. It gives "limit" on groups like UT_3(27) (exponent 3,
##  Z = S' = Phi of order 27), where Aut is too large for orbits of subspaces.
#############################################################################
LoadPackage("autpgrp"); LoadPackage("datastructures");
IL_LIMIT := 1000000;
IL_STATS := rec(maxorb := 0, steps := 0);
IL_Canon := function(B)
  local C;
  if Length(B) = 0 then return []; fi;
  C := MutableCopyMat(B);
  TriangulizeMat(C);
  C := Filtered(C, v -> not IsZero(v));
  if Length(C) = 0 then return []; fi;
  return ImmutableMatrix(GF(3), C);
end;
IL_Key := C -> List(C, v -> NumberFFVector(v, 3));
IL_Transporter := function(A, R, RT)
  local gens, mats, start, target, kt, orbit, parent, via, H, i, k, img, ki, n, path, j;
  start := IL_Canon(R); target := IL_Canon(RT);
  if start = target then return []; fi;
  if Length(start) <> Length(target) then return fail; fi;
  gens := Concatenation(A.glAutos, A.agAutos);
  mats := List(gens, x -> x!.mat);
  kt := IL_Key(target);
  orbit := [start]; parent := [0]; via := [0];
  H := HashMap(); H[IL_Key(start)] := 1;
  i := 1;
  while i <= Length(orbit) do
    for k in [1..Length(gens)] do
      if not IsInt(mats[k]) then
        img := IL_Canon(orbit[i] * mats[k]);
        ki := IL_Key(img);
        if not IsBound(H[ki]) then
          Add(orbit, img); Add(parent, i); Add(via, k); n := Length(orbit); H[ki] := n;
          if ki = kt then
            if n > IL_STATS.maxorb then IL_STATS.maxorb := n; fi;
            path := []; j := n;
            while j > 1 do Add(path, via[j]); j := parent[j]; od;
            return Reversed(path);
          fi;
          if n > IL_LIMIT then return "limit"; fi;
        fi;
      fi;
    od;
    i := i + 1;
  od;
  if Length(orbit) > IL_STATS.maxorb then IL_STATS.maxorb := Length(orbit); fi;
  return fail;
end;
# transporter by series (mirrors PGOrbitStabilizer + PGOrbitStabilizerBySeries); replaces A by Stab_A(U).
# returns a list of automorphisms whose PGMultList maps U to UT, or fail / "limit"
IL_TransporterBySeries := function(A, baseU, baseUT, baseN)
  local u, l, U, UT, baseM, glMats, agMats, mats, modu, chop, s, betas, T, TT, i, S, R, j, V, W, RT, w, gens, matb;
  u := Length(baseU);
  if Length(baseUT) <> u then return fail; fi;
  U := IL_Canon(baseU); UT := IL_Canon(baseUT);
  if u = 0 or ( A.glOrder = 1 and Length( A.agOrder ) = 0 ) then
    if U = UT then return []; else return fail; fi;
  fi;
  l := Length(baseU[1]);
  if l = u then return []; fi;
  baseM := IdentityMat(l, A.field);
  glMats := List(A.glAutos, x -> x!.mat);
  agMats := List(A.agAutos, x -> x!.mat);
  mats := Filtered(Concatenation(glMats, agMats), x -> x <> 1);
  modu := GModuleByMats(mats, l, A.field);
  chop := [[], baseN, baseM];
  if CHOP_MULT then chop := BasesCompositionSeriesThrough(modu, chop[2]); fi;
  s := Length(chop);
  betas := [];
  T := [];
  for i in [1..s-1] do
    S := ShallowCopy(T);
    T := SumIntersectionMat(baseU, chop[i+1])[2];
    TT := SumIntersectionMat(UT, chop[i+1])[2];
    if Length(T) <> Length(TT) then return fail; fi;
    if Length(S) < Length(T) then
      R := chop[i+1];
      for j in Reversed([1..i]) do
        V := ShallowCopy(R);
        R := ValueGlobal("SumMat@AutPGrp")(T, chop[j]);
        if Length(R) < Length(V) then
          W := ValueGlobal("SumMat@AutPGrp")(S, chop[j]);
          if Length(R) > Length(W) then
            RT := ValueGlobal("SumMat@AutPGrp")(TT, chop[j]);
            IL_STATS.steps := IL_STATS.steps + 1;
            w := IL_Transporter(A, R, RT);
            if w = fail or w = "limit" then return w; fi;
            if Length(w) > 0 then
              gens := Concatenation(A.glAutos, A.agAutos);
              matb := Product(List(w, k -> gens[k]!.mat));
              UT := IL_Canon(UT * matb^-1);
              TT := SumIntersectionMat(UT, chop[i+1])[2];
              Add(betas, PGMultList(gens{w}));
            fi;
            PGMatrixOrbitStabilizer(A, V, W, R);
          fi;
        fi;
      od;
    fi;
  od;
  if U <> UT then return fail; fi;
  return Reversed(betas);
end;
IL_Partition := function(G, pcgsG, r)
  local p, pcgsN, pcgs, norm, labels, cells, i, min, tup, pos;
  p := PrimePGroup(G);
  pcgsN := InducedPcgsByPcSequenceNC(pcgsG, pcgsG{[r+1..Length(pcgsG)]});
  pcgs := pcgsG mod pcgsN;
  norm := NormedRowVectors(GF(p)^r);
  labels := []; cells := [];
  for i in [1..Length(norm)] do
    min := InducedPcgsByBasis(pcgs, [norm[i]]);
    tup := PGFingerprint(G, SubgroupByPcgs(G, min));
    pos := Position(labels, tup);
    if pos = fail then Add(labels, tup); Add(cells, [i]); else Add(cells[pos], i); fi;
  od;
  return rec(norm := norm, labels := labels, cells := cells);
end;
IL_PartitionTransporter := function(PS, PT, r, p)
  local order, k, L, cS, cT, hom, G, x, cur, y;
  if Set(PS.labels) <> Set(PT.labels) then return fail; fi;
  order := [];
  for k in [1..Length(PS.labels)] do
    L := PS.labels[k];
    cS := PS.cells[k]; cT := PT.cells[Position(PT.labels, L)];
    if Length(cS) <> Length(cT) then return fail; fi;
    Add(order, [Length(cS), cS, cT]);
  od;
  Sort(order, function(a, b) return a[1] < b[1]; end);
  hom := ActionHomomorphism(GL(r, p), PS.norm, OnLines, "surjective");
  G := Image(hom);
  x := (); cur := G;
  for k in [1..Length(order) - 1] do
    y := RepresentativeAction(cur, OnSets(order[k][2], x), order[k][3], OnSets);
    if y = fail then return fail; fi;
    x := x * y;
    cur := Stabilizer(cur, order[k][3], OnSets);
  od;
  return PreImagesRepresentative(hom, x);
end;
IsoLift := function(S, T)
  local p, r, pcgs, pcgsT, first, firstT, PS, PT, g, tg, A, F, Q, i, P, M, N, U, baseU, baseN, gensP, pcgsM, posM, posG,
        Ti1, Ti, natT, imgsT, d, NT, pcgsNT, E, baseUT, res, alpha, hom;
  p := PrimePGroup(S); r := RankPGroup(S);
  if Size(S) <> Size(T) or RankPGroup(T) <> r then return false; fi;
  CHOP_MULT := true; NICE_STAB := true; USE_LABEL := false;
  pcgs := SpecialPcgs(S); pcgsT := SpecialPcgs(T);
  first := LGFirst(pcgs); firstT := LGFirst(pcgsT);
  if first <> firstT then return false; fi;
  PS := IL_Partition(S, pcgs, r); PT := IL_Partition(T, pcgsT, r);
  g := IL_PartitionTransporter(PS, PT, r, p);
  if g = fail then return false; fi;
  tg := List([1..r], j -> Product([1..r], k -> pcgsT[k]^IntFFE(g[j][k])));
  A := InitAutomorphismGroupOver(S);
  F := Range(IsomorphismFpGroupByPcgs(pcgs, "f"));
  Q := PQuotient(F, p, 1);
  for i in [2..Length(first)-1] do
    P := PCover(Q); M := PMultiplicator(Q, P); N := Nucleus(Q, P); U := AllowableSubgroup(Q, P);
    AddInfoCover(Q, P, M, U);
    LinearActionAutGrp(A, P, M);
    baseN := List(GeneratorsOfGroup(N), x -> ExponentsOfPcElement(Pcgs(M), x)) * One(A.field);
    baseU := List(GeneratorsOfGroup(U), x -> ExponentsOfPcElement(Pcgs(M), x)) * One(A.field);
    baseU := EcheloniseMat(baseU);
    # T side: epimorphism P -> T/T_(i+1) on the defining generators, kernel in M
    Ti1 := SubgroupByPcgs(T, InducedPcgsByPcSequenceNC(pcgsT, pcgsT{[first[i+1]..Length(pcgsT)]}));
    Ti := SubgroupByPcgs(T, InducedPcgsByPcSequenceNC(pcgsT, pcgsT{[first[i]..Length(pcgsT)]}));
    natT := NaturalHomomorphismByNormalSubgroup(T, Ti1);
    gensP := GeneratorsOfGroup(P);
    imgsT := List(tg, x -> ImagesRepresentative(natT, x));
    for d in P!.definitions do
      if not IsNegRat(d) then Add(imgsT, SubstituteDef(d, imgsT, p)); fi;
    od;
    pcgsM := Pcgs(M);
    posM := List(pcgsM, x -> Position(gensP, x));
    posG := Filtered([1..Length(gensP)], k -> not k in posM);
    NT := Image(natT, Ti);
    pcgsNT := Pcgs(NT);
    E := List(imgsT{posM}, x -> ExponentsOfPcElement(pcgsNT, x)) * One(A.field);
    if RankMat(E) <> Length(pcgsNT) then return "noepi"; fi;
    baseUT := NullspaceMat(E);
    if Length(baseUT) <> Length(baseU) then return false; fi;
    res := IL_TransporterBySeries(A, baseU, baseUT, baseN);
    if res = fail then return false; fi;
    if res = "limit" then return "limit"; fi;
    if Length(res) = 0 then alpha := A.one; else alpha := PGMultList(res); fi;
    tg := List([1..r], j -> PreImagesRepresentative(natT, MappedPcElement(alpha!.baseimgs[j], alpha!.pcgs, imgsT{posG})));
    IncorporateCentralRelations(Q);
    RenumberHighestWeightGenerators(Q);
    A := InduceAutGroup(A, Q, P, M, U);
  od;
  hom := GroupHomomorphismByImages(S, T, pcgs{[1..r]}, tg);
  if hom = fail or not IsBijective(hom) then return "verifyfail"; fi;
  return hom;
end;
