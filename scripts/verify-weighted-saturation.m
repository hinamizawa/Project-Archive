// Exact checks for Sections 7--10 and Appendices B and C of
// Draft/weighted_unit_manuscript.tex. Reconstructed on 18 October 2026.
// Exact integer/rational arithmetic; no numerical unit-group algorithms.
// Native invocation: magma -n -S 1 -b this_file.m
SetSeed(1);
SetQuitOnError(true);
print "MAGMA_VERSION", GetVersion();
Z := Integers(); Q := Rationals();
QX<X> := PolynomialRing(Q);
function CubicDisc(E,F,c)
    return E^2*F^2-4*F^3+4*c*E^3-18*c*E*F-27;
end function;
function DirectFailure(a,s,E,F)
    r := Q!s/a;
    return F+E eq 1 or F-E eq 1 or
        Abs(3*r^2-2*E*r+F) le Abs(E-3*r)+1+2*a or
        Abs(E-r) le 4*a or Abs(E-2*r) le 5/2;
end function;

tuples := 0; tests := 0; survivors := [];
for a in [2..100] do
    for n in [-1,1] do
        for s in Divisors(Abs(n*a^3-1)) do
            if s le a or GCD(a,s) ne 1 then continue; end if;
            for e in [-1,1] do
                if (e*s^3-1) mod a ne 0 then continue; end if;
                tuples +:= 1;
                c := n*e;
                assert (s^3-e+c*a^3) mod (a*s) eq 0;
                t := (s^3-e+c*a^3) div (a*s);
                E0 := (t*InverseMod(s,a)) mod a;
                r := Q!s/a; q := Q!(e-c*a^3)/(a^2*s); d := 2*a+1;
                assert Abs(q) lt 1 and q/r lt r;
                L := (q-r-d)/(r-1);
                U := Max((d+q+r)/(r+1),(d+q-r)/(r-1));
                intervals := [<2*r+L,2*r+U>,<r-4*a,r+4*a>,<2*r-5/2,2*r+5/2>];
                Es := { Z | };
                for I in intervals do
                    ks := Ceiling((I[1]-E0)/a); ke := Floor((I[2]-E0)/a);
                    Es join:= { E0+a*k:k in [ks..ke] };
                end for;
                // Independently compare to the original sufficient inequalities
                // at all lattice points between outer endpoints, plus two outside.
                low := Min([I[1]:I in intervals]); high := Max([I[2]:I in intervals]);
                for k in [Floor((low-E0)/a)-2..Ceiling((high-E0)/a)+2] do
                    E := E0+a*k; F := (s*E-t) div a;
                    assert (s*E-t) mod a eq 0;
                    assert DirectFailure(a,s,E,F) eq (E in Es);
                end for;
                tests +:= #Es;
                for E in Sort(Setseq(Es)) do
                    F := (s*E-t) div a;
                    D := CubicDisc(E,F,c);
                    if D gt 0 and IsSquare(D) then
                        P := X^3+E*X^2+F*X-c;
                        if IsIrreducible(P) then
                            Append(~survivors,[a,s,n,e,E,F]);
                        end if;
                    end if;
                end for;
            end for;
        end for;
    end for;
end for;
print "RESIDUAL_COUNTS", tuples, tests, #survivors;
assert tuples eq 658 and tests eq 25076 and #survivors eq 27;
assert Max([v[1]:v in survivors]) eq 14;
invariant := [
[2,3,-1,-1,4,3],[2,3,-1,1,5,6],[2,3,-1,-1,0,-3],
[2,7,1,-1,2,-5],[2,7,1,-1,6,9],[2,9,-1,-1,5,2],
[2,9,-1,-1,9,20],[3,7,-1,1,6,9],[3,13,1,1,9,20],
[3,14,-1,-1,9,20],[4,5,-1,1,-1,-2],[4,9,1,1,2,-1],
[4,13,-1,1,5,6],[5,9,-1,-1,1,-2],[5,14,-1,-1,4,3],
[7,9,1,1,-2,-5],[9,13,1,1,4,3],[9,14,1,-1,5,6],
[13,61,1,1,9,20],[14,61,-1,-1,9,20]
];
proper := [
[2,9,-1,-1,-3,-34,37,11,5], [2,7,1,1,1,-9,7,8,14],
[3,13,1,1,-6,-45,9,73,24], [4,5,-1,1,-9,-12,9,17,16],
[7,86,-1,1,3,-114,117,21,6], [7,57,1,1,24,129,9,111,36],
[13,14,-1,1,-88,-95,7,1247,84]
];
assert SequenceToSet(survivors) eq SequenceToSet(invariant cat [p[1..6]:p in proper]);
for p in invariant do
    a,s,n,e,E,F := Explode(p);
    assert CubicDisc(E,F,n*e) in [49,81,361];
end for;
for p in proper do
    a,s,n,e,E,F,f,J,M := Explode(p);
    assert CubicDisc(E,F,n*e) eq (f*J)^2;
end for;
for p in survivors do print "SURVIVOR", p; end for;
print "RESIDUAL_ENUMERATION_AND_CATALOGUE_MATCH_PASS";

// Appendix B. Columns include eps polynomials; r and r+1 signs/exponents;
// pair exponent matrix; upper triangular column HNF.
epsdata := [
<[2,7],(X-1)/2,(X^2-5)/4,-1,[1,-1,0],[1,0,-1],[7,4,0,2],[7,4,0,2]>,
<[3,13],(2*X^2-29*X-26)/73,(-3*X^2+7*X+39)/73,0,[1,-1,1],[-1,0,1],[9,6,-5,-6],[24,3,0,1]>,
<[4,5],(-4*X^2+39*X+23)/17,(-4*X^2+39*X+6)/17,0,[-1,-1,1],[1,-1,0],[-1,2,6,4],[8,5,0,2]>,
<[7,86],(2*X^2+7*X-214)/21,(X^2+14*X-2)/21,9,[-1,-1,-1],[1,-1,0],[-5,-4,-1,-2],[6,5,0,1]>,
<[7,57],(4*X^2+79*X+208)/111,(-X^2+8*X+170)/111,0,[-1,-1,-1],[1,0,-1],[-6,-1,-12,-8],[9,5,0,4]>,
<[13,14],(-22*X^2+1917*X+1535)/1247,(17*X^2-1538*X+571)/1247,-1,[-1,-1,-1],[-1,-1,0],[-7,-12,7,0],[12,5,0,7]>
];
cosets := 0;
for datum in epsdata do
    p := [p:p in proper|p[1..2] eq datum[1]][1];
    a,s,n,e,E,F,f,J,M := Explode(p);
    P := X^3+E*X^2+F*X-n*e;
    K<x> := NumberField(P);
    u := x/(a*x+s); v := 1/(a*x+s);
    assert Norm(u) eq n and Norm(v) eq e and a*u+s*v eq 1;
    ep := [Evaluate(datum[i],x):i in [2,3]];
    assert &and[IsIntegral(z) and Abs(Norm(z)) eq 1:z in ep];
    m := datum[4]; rcols := datum[5]; rpcols := datum[6];
    rr := rcols[1]*ep[1]^rcols[2]*ep[2]^rcols[3];
    rp := rpcols[1]*ep[1]^rpcols[2]*ep[2]^rpcols[3];
    assert rr+1 eq rp;
    assert rr^3-m*rr^2-(m+3)*rr-1 eq 0;
    assert MinimalPolynomial(rr) eq X^3-m*X^2-(m+3)*X-1;
    assert (m^2+3*m+9)^2 eq f^2;
    RT := Matrix(Z,2,2,[rcols[2],rpcols[2],rcols[3],rpcols[3]]);
    assert Abs(Determinant(RT)) eq 1;
    Mat := Matrix(Z,2,2,datum[7]); HNF := Matrix(Z,2,2,datum[8]);
    assert u eq ep[1]^Mat[1,1]*ep[2]^Mat[2,1];
    assert v eq ep[1]^Mat[1,2]*ep[2]^Mat[2,2];
    assert Abs(Determinant(Mat)) eq M and Determinant(HNF) eq M;
    Change := Matrix(Q,Mat)^(-1)*Matrix(Q,HNF);
    assert &and[Denominator(z) eq 1:z in Eltseq(Change)];
    assert Abs(Determinant(Change)) eq 1;
    good := [];
    for i in [0..HNF[1,1]-1] do
        for j in [0..HNF[2,2]-1] do
            z := ep[1]^i*ep[2]^j;
            denoms := [Denominator(b):b in Eltseq(z)];
            print "COSET_DENOMINATORS", [a,s,i,j], denoms;
            if &and[d eq 1:d in denoms] then Append(~good,[i,j]); end if;
        end for;
    end for;
    assert good eq [[0,0]];
    cosets +:= M;
    O := MaximalOrder(K);
    assert Discriminant(O) eq f^2;
    print "APPENDIX_B_ROW_PASS", a,s,"Shanks",m,"J",J,"M",M,"hR",#good;
end for;
assert cosets eq 180;
print "SIX_ROW_COSET_SATURATION_PASS", cosets;

// Explicit local maximality evidence for conductor 117; no GRH dependency.
K<x> := NumberField(X^3+3*X^2-114*X+1);
b := [K!1,x,(19+14*x+x^2)/21];
B := Matrix(Q,3,3,&cat[Eltseq(z):z in b]);
for z in b do assert IsIntegral(z); end for;
for z,w in b do
    coords := Vector(Q,Eltseq(z*w))*B^(-1);
    assert &and[Denominator(c) eq 1:c in Eltseq(coords)];
end for;
TraceMat := Matrix(Q,3,3,[Trace(z*w):z,w in b]);
assert Determinant(TraceMat) eq 117^2;
assert Abs(Determinant(B)) eq 1/21;
z3 := 2*b[1]-2*b[2]-2*b[3]; z13 := 6*b[1]-2*b[2]-2*b[3];
assert MinimalPolynomial(z3) eq X^3+12*X^2-1044*X+168;
assert MinimalPolynomial(z13) eq X^3-1092*X+4472;
for data in [<z3,3>,<z13,13>] do
    poly := MinimalPolynomial(data[1]); pr := data[2];
    assert &and[(Z!Coefficient(poly,i)) mod pr eq 0:i in [0..2]];
    assert (Z!Coefficient(poly,0)) mod pr^2 ne 0;
end for;
w := -(x^2+7*x-65)/7;
assert w^2 eq 7*x+86 and IsIntegral(w) and Abs(Norm(w)) eq 1;
assert not &and[Denominator(c) eq 1:c in Eltseq(w)];
print "CONDUCTOR_117_LOCAL_MAXIMALITY_AND_SQUARE_ROOT_PASS";

// Conductor 37: power basis, exact input identities, and residue kernel.
K<t> := NumberField(X^3-X^2-12*X-11);
assert Discriminant(MinimalPolynomial(t)) eq 37^2;
ep1 := 9+2*t-t^2; ep2 := 1+t; r := t^2-3*t-6;
assert IsIntegral(ep1) and IsIntegral(ep2) and Abs(Norm(ep1)) eq 1 and Abs(Norm(ep2)) eq 1;
assert MinimalPolynomial(r) eq X^3-4*X^2-7*X-1;
assert r eq ep1^-1*ep2^-1 and r+1 eq -ep1^-1;
u := 1625+369*t-171*t^2; v := -361-82*t+38*t^2;
eta := 180+41*t-19*t^2;
assert eta eq u+4*v-1 and u eq 9*eta+5 and v eq -2*eta-1;
assert 2*u+9*v eq 1 and Norm(u) eq -1 and Norm(v) eq -1;
assert ep1^3 eq -u*ep2 and ep1 eq -v*ep2^2;
assert MinimalPolynomial(u/v) eq X^3-3*X^2-34*X-1;
Basis := Matrix(Q,3,3,&cat[Eltseq(z):z in [K!1,eta,eta^2]]);
assert Abs(Determinant(Basis)) eq 11;
for z in [K!1,eta,eta^2] do
    cc := Eltseq(z); assert (Z!(cc[2]+cc[3])) mod 11 eq 0;
end for;
F11 := GF(11); FF<Y> := PolynomialRing(F11);
assert (Y^3-Y^2-12*Y-11) eq Y*(Y-4)*(Y-8);
vals := [];
for z in [ep1,ep2] do
    co := Eltseq(z);
    rr := (&+[F11!co[i+1]*(F11!4)^i:i in [0..2]])/(&+[F11!co[i+1]*(F11!8)^i:i in [0..2]]);
    Append(~vals,Z!rr); assert Order(rr) eq 5;
end for;
assert vals eq [9,3];
assert Abs(Determinant(Matrix(Z,2,2,[3,1,-1,-2]))) eq 5;
print "CONDUCTOR_37_RESIDUE_SATURATION_PASS",vals;

// Extreme sector: symbolic polynomial/rational identities and finite domain.
QA<a> := PolynomialRing(Q);
G := a^5-a^4-5*a^3-3*a^2+3*a+2;
assert Evaluate(G,a+3) eq a^5+14*a^4+73*a^3+168*a^2+147*a+11;
specializations := 0;
for e in [-1,1] do
    J := e eq -1 select [-4..3] else [-3..4];
    for j in J do
        E := a^2+a*j; F := (a^3+e)*j-e*a;
        D := CubicDisc(E,F,-1);
        if j eq 0 then
            assert D eq -3*a^6-14*e*a^3-27;
            continue;
        end if;
        qj := Abs(j) in [1,2] select 1 else (Abs(j) eq 3 select 3 else 2);
        qq := Sign(j)*(j*a^5-j^2*a^4-e*a^3+4*e*j*a^2-(e*j^2+2/(Q!j))*a-1);
        rem := (8*j^2-4*e/(Q!j))*a^4-8*j^3*a^3-(8*e*j+4/(Q!j^2))*a^2+(28*e*j^2-4/(Q!j))*a-4*e*j^3-28;
        assert D eq qq^2+rem;
        assert &and[Denominator(b) eq 1:b in Coefficients(qj*qq)];
        mins := [Min(Coefficients(Evaluate(z,a+101))):z in [qq,rem,qq-qj*rem]];
        assert &and[z gt 0:z in mins];
        print "TAIL_COEFFICIENT_MINIMA",e,j,qj,mins;
        for ai in [3..100] do
            spec := Z!Evaluate(D,ai);
            assert spec lt 0 or not IsSquare(spec);
            specializations +:= 1;
        end for;
    end for;
    assert CubicDisc(2*a^2,a^4,-1) eq 4*a^6-27;
    // Verify the exact failure set by original source inequalities on a broad
    // bounded window. The uniform proof is in Section 10 of the manuscript.
    for ai in [3..120] do
        si := ai^3+e;
        for ji in [-2*ai-10..3*ai+10] do
            Ei := ai^2+ai*ji; Fi := si*ji-e*ai;
            assert DirectFailure(ai,si,Ei,Fi) eq (ji in J or ji eq ai);
        end for;
    end for;
end for;
assert specializations eq 1372;
print "EXTREME_SYMBOLIC_AND_FINITE_CHECKS_PASS",specializations;

RF<a,j,x> := RationalFunctionField(Q,3);
for e in [-1,1] do
    PP := x^3+(a^2+a*j)*x^2+((a^3+e)*j-e*a)*x+1;
    if e eq -1 then
        lam := -x-a^2; p := j-2*a; k := a^2*p+a^3+1;
        assert lam^3-(a*lam+1)*(p*lam+k) eq -PP;
        assert a*lam+1 eq -(a*x+a^3-1) and lam+a^2 eq -x;
    else
        lam := x+a^2; p := 2*a-j; k := -a^2*p+a^3-1;
        assert lam^3-(a*lam+1)*(p*lam+k) eq PP;
        assert a*lam+1 eq a*x+a^3+1 and lam-a^2 eq x;
    end if;
end for;
print "THOMAS_EXTREME_SUBSTITUTIONS_PASS";
print "ALL_FRESH_SATURATION_CHECKS_PASS";
quit;
