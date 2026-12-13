// Exact certificates for Section 6 of Draft/weighted_unit_manuscript.tex.
// Run natively with Magma -n -S 1 -b scripts/verify-weighted-gras.m.
// The twenty input rows are the current invariant-order catalogue. Their global
// completeness is an imported manuscript theorem, not a computational claim here.
// All arithmetic is exact; no search bound or GRH assumption is used.
SetSeed(1);
SetQuitOnError(true);
GetVersion();
Q := Rationals();
Z := Integers();

RF<tt,zz> := RationalFunctionField(Q,2);
ft := func<z | z^3-tt*z^2-(tt+3)*z-1>;
assert zz^3*ft(-(zz+1)/zz) eq ft(zz);

PA<A,B> := PolynomialRing(Q,2);
C := 1-A^3-B^3;
k := A+B;
eliminant := (C-3*A^2)*(B+1)+(C-3*B^2)*(A+1)-3*(A+1)*(B+1);
assert eliminant eq (k^2+k+1)*(3*A*B-(k^2+k+1));
assert k^2+k+1-3*A*B eq (A+1)^2+(B+1)^2-(A+1)*(B+1);
print "SHANKS_AND_BOTH_TRACE_IDENTITIES_PASSED";

RF<r,a,s> := RationalFunctionField(Q,3);
for n in [-1,1] do
    sr := -n-1/r;
    s2r := -1/(r+n);
    assert -n-1/sr eq s2r and -n-1/s2r eq r;
    v := (1-a*r)/s;
    sv := (1-a*sr)/s;
    q := (a^2+n*a+1)/s;
    assert sv eq q+a*v/r;
    up := 1/sv;
    vp := v/(r*sv);
    assert q*up+a*vp eq 1 and up/vp eq r/v;
    sigma2vp := (1-a*s2r)/(s2r*(1-a*r));
    assert sigma2vp eq -n-1/vp;
end for;
for e in [-1,1] do
    tv := -e-1/r;
    u := (1-s*r)/a;
    tu := (1-s*tv)/a;
    p := (s^2+e*s+1)/a;
    assert tu eq p+s*u/r;
end for;
print "GALOIS_AND_WEIGHT_TRANSFORMATION_IDENTITIES_PASSED";

PC<a,s,E,F> := PolynomialRing(Q,4);
for n,e in [-1,1] do
    c := n*e;
    Tu := -e*E*s^2+2*a*e*F*s+3*n*a^2;
    Bu := e*F*s+3*n*a;
    Tv := e*(3*s^2-2*a*s*E+a^2*F);
    Bv := e*(3*s-a*E);
    assert n*Tu+Bu+3 eq -c*(s^2*E-s*(2*a+n)*F-3*c*(a^2+n*a+1));
    assert e*Tv+Bv+3 eq -(a*(2*s+e)*E-a^2*F-3*(s^2+e*s+1));
end for;
print "COEFFICIENT_CRITERION_IDENTITIES_PASSED";

PX<X> := PolynomialRing(Q);
// Columns: a,s,n,e,E,F,c,field conductor,expected normalized trace_u,trace_v.
invariantRows := [
    [2,3,-1,-1,4,3,1,7,-3,-10],
    [2,3,-1,1,5,6,-1,7,-3,-10],
    [2,3,-1,-1,0,-3,1,9,-21,6],
    [2,7,1,-1,2,-5,-1,19,291,54],
    [2,7,1,-1,6,9,-1,9,-3,6],
    [2,9,-1,-1,5,2,1,19,-345,54],
    [2,9,-1,-1,9,20,1,7,-183,-10],
    [3,7,-1,1,6,9,-1,9,-3,-21],
    [3,13,1,1,9,20,1,7,335,-3],
    [3,14,-1,-1,9,20,1,7,-346,-3],
    [4,5,-1,1,-1,-2,-1,7,81,102],
    [4,9,1,1,2,-1,1,7,-183,102],
    [4,13,-1,1,5,6,-1,7,335,102],
    [5,9,-1,-1,1,-2,1,7,-183,81],
    [5,14,-1,-1,4,3,1,7,-346,81],
    [7,9,1,1,-2,-5,1,19,-345,291],
    [9,13,1,1,4,3,1,7,335,-183],
    [9,14,1,-1,5,6,-1,7,-346,-183],
    [13,61,1,1,9,20,1,7,-3,335],
    [14,61,-1,-1,9,20,1,7,-3,-346]
];
assert #invariantRows eq 20;
selected := [];
unitSumCount := 0;
overlapCount := 0;
for row in invariantRows do
    a,s,n,e,E,F,c,fK,expectedU,expectedV := Explode(row);
    assert c eq n*e;
    fx := X^3+E*X^2+F*X-c;
    assert IsIrreducible(fx) and Discriminant(fx) eq fK^2;
    K<x> := NumberField(fx);
    u := x/(a*x+s);
    v := 1/(a*x+s);
    assert IsIntegral(u) and IsIntegral(v);
    assert Norm(u) eq n and Norm(v) eq e and a*u+s*v eq 1;
    traceU := Trace(n*u+1/(n*u));
    traceV := Trace(e*v+1/(e*v));
    assert traceU eq expectedU and traceV eq expectedV;
    criterionU := s^2*E-s*(2*a+n)*F-3*c*(a^2+n*a+1);
    criterionV := a*(2*s+e)*E-a^2*F-3*(s^2+e*s+1);
    assert traceU+3 eq -c*criterionU and traceV+3 eq -criterionV;
    assert not (traceU eq -3 and traceV eq -3);
    assert Norm(u+v) eq e*(1-E+F+c);
    unitSum := Abs(Norm(u+v)) eq 1;
    if unitSum then unitSumCount +:= 1; end if;
    if traceU eq -3 then
        assert (a^2+n*a+1) mod s eq 0;
        q := (a^2+n*a+1) div s;
        assert 1 le q and q lt a;
        su := -n-1/u;
        sv := q+a*v/u;
        sx := su/sv;
        assert Evaluate(fx,sx) eq 0;
        sig := hom<K->K | sx>;
        assert sig(u) eq su and sig(v) eq sv;
        assert sig(sig(sig(x))) eq x and sig(x) ne x;
        assert &and[Denominator(co) eq 1:co in Eltseq(sig(x))];
        up := 1/sig(v);
        vp := v/(u*sig(v));
        assert q*up+a*vp eq 1 and up/vp eq x;
        assert Norm(up) eq e and Norm(vp) eq n;
        assert Trace(n*vp+1/(n*vp)) eq -3;
        assert sig(sig(vp)) eq -n-1/vp;
        assert v eq 1/sig(sig(up));
        assert Trace(n*u) eq (1-3*a^2-n*a^3-e*s^3)/(a*(a+n));
        print "FIRST_INPUT_TRACE",a,s,E,F,c,"q",q;
    end if;
    if traceV eq -3 then
        assert (s^2+e*s+1) mod a eq 0;
        p := (s^2+e*s+1) div a;
        tv := -e-1/v;
        tu := p+s*u/v;
        tx := tu/tv;
        assert Evaluate(fx,tx) eq 0;
        tau := hom<K->K | tx>;
        assert tau(u) eq tu and tau(v) eq tv;
        assert tau(tau(tau(x))) eq x and tau(x) ne x;
        assert &and[Denominator(co) eq 1:co in Eltseq(tau(x))];
        print "SECOND_INPUT_TRACE",a,s,E,F,c,"p",p;
    end if;
    if traceU eq -3 or traceV eq -3 then
        Append(~selected,<a,s,n,e,E,F>);
        if unitSum then overlapCount +:= 1; end if;
    end if;
end for;
assert #selected eq 8 and unitSumCount eq 12 and overlapCount eq 2;
assert #selected+unitSumCount-overlapCount eq 18;
// This row has q=1 and invariant maximal order but neither trace condition.
counterexample := invariantRows[3];
assert counterexample[1..6] eq [2,3,-1,-1,0,-3];
assert (2^2-2+1) mod 3 eq 0 and counterexample[9..10] eq [-21,6];
print "TWENTY_ROW_CLASSIFICATION_AND_OVERLAP_CHECKS_PASSED";

function Shanks(t)
    return X^3-t*X^2-(t+3)*X-1;
end function;

// Columns: base parameter, conductor, target parameter, A, B, module index.
witnesses := [[-1,7,12,-3,4,13], [0,9,54,-5,3,19], [-1,7,1259,-11,3,97]];
for datum in witnesses do
    tb,f,t,A,B,Ipsi := Explode(datum);
    K<r> := NumberField(Shanks(tb));
    O := MaximalOrder(K);
    assert Discriminant(O) eq f^2 and Discriminant(Shanks(tb)) eq f^2;
    CG,cmap := ClassGroup(O: Proof := "Full");
    U,m := UnitGroup(O);
    assert Invariants(U) eq [2,0,0];
    eta := -(r+1);
    assert Norm(r) eq 1 and Norm(eta) eq 1;
    cc := [Eltseq((O!z)@@m):z in [r,eta]];
    assert &and[#c eq 3:c in cc];
    C := Matrix(Z,2,2,[cc[1][2],cc[2][2],cc[1][3],cc[2][3]]);
    assert Abs(Determinant(C)) eq 1;
    sig := hom<K->K | eta/r>;
    assert sig(eta) eq 1/r and sig(sig(sig(r))) eq r and sig(r) ne r;
    psi := r^A*eta^B;
    assert IsIntegral(psi) and Norm(psi) eq 1;
    assert Trace(psi) eq t and Trace(1/psi) eq -t-3;
    assert MinimalPolynomial(psi) eq Shanks(t);
    assert sig(psi) eq r^(-A-B)*eta^A;
    D := Matrix(Z,2,2,[A,-A-B,B,A]);
    assert Determinant(D) eq A^2+A*B+B^2 and Determinant(D) eq Ipsi;
    pp := [Eltseq((O!z)@@m):z in [psi,sig(psi)]];
    PD := Matrix(Z,2,2,[pp[1][2],pp[2][2],pp[1][3],pp[2][3]]);
    assert PD eq C*D and Abs(Determinant(PD)) eq Ipsi;
    print "CERTIFIED_REPRESENTATIVE",datum,"class number",#CG,"basis determinant",Determinant(C);
end for;

// Columns: a,s,n,e,E,F,input (1=u,2=v),target t,M,module index.
traceRows := [
    [2,3,-1,-1,4,3,1,12,5,13],
    [2,3,-1,1,5,6,1,12,6,13],
    [2,7,1,-1,6,9,1,54,4,19],
    [3,7,-1,1,6,9,1,54,6,19],
    [3,13,1,1,9,20,2,12,8,13],
    [3,14,-1,-1,9,20,2,12,7,13],
    [13,61,1,1,9,20,1,1259,20,97],
    [14,61,-1,-1,9,20,1,1259,21,97]
];
assert [<d[1],d[2],d[3],d[4],d[5],d[6]>:d in traceRows] eq selected;
for row in traceRows do
    a,s,n,e,E,F,which,t,M,Ipsi := Explode(row);
    fx := X^3+E*X^2+F*X-n*e;
    assert IsIrreducible(fx);
    K<x> := NumberField(fx);
    u := x/(a*x+s);
    v := 1/(a*x+s);
    rawpsi := which eq 1 select n*u else e*v;
    assert Norm(rawpsi) eq 1 and Trace(rawpsi+1/rawpsi) eq -3;
    inv := Trace(rawpsi) lt -1;
    psi := inv select 1/rawpsi else rawpsi;
    assert Trace(psi) eq t and MinimalPolynomial(psi) eq Shanks(t);
    datum := [d:d in witnesses|d[3] eq t][1];
    tb,f,tw,A,B,Iw := Explode(datum);
    assert Iw eq Ipsi;
    rr := [z[1]:z in Roots(Shanks(tb),K)];
    assert #rr eq 3;
    images := [z^A*(-(z+1))^B:z in rr];
    assert #SequenceToSet(images) eq 3 and psi in images;
    // Independently recertify M so this input has no dependency on old run logs.
    O := MaximalOrder(K);
    assert Discriminant(O) eq f^2 and Discriminant(fx) eq f^2;
    CG,cmap := ClassGroup(O: Proof := "Full");
    U,m := UnitGroup(O);
    assert Invariants(U) eq [2,0,0];
    cc := [Eltseq((O!z)@@m):z in [u,v]];
    C := Matrix(Z,2,2,[cc[1][2],cc[2][2],cc[1][3],cc[2][3]]);
    assert Abs(Determinant(C)) eq M and M gt 1;
    assert GCD(M,Ipsi) eq 1;
    oppositeWeight := which eq 1 select s else a;
    assert Trace((rawpsi^2-1/rawpsi)/f) eq oppositeWeight^3;
    assert (t^2+3*t+9)/f eq oppositeWeight^3;
    print "CERTIFIED_TRACE_ROW",row,"raw trace",Trace(rawpsi),"inverted",inv;
    print "PAIR_INDEX",M,"MODULE_INDEX",Ipsi,"GALOIS_CLOSURE_INDEX",GCD(M,Ipsi),"GRAS_CUBE_PARAMETER",oppositeWeight;
end for;
print "WEIGHTED_GRAS_ALL_CHECKS_PASSED";
quit;
