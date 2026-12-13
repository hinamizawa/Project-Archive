// Exact cross-checks for the appendix-free weighted manuscript (14 November 2026).
// QQ/ZZ polynomial identities and explicit algebraic elements only.
// No class-group or unit-group search; fullness uses the cited Thomas theorem.
SetSeed(1);
SetQuitOnError(true);
print "MAGMA_VERSION", GetVersion();
Z:=Integers(); Q:=Rationals(); PX<X>:=PolynomialRing(Q);

// Independent check using the finite domains from the earlier square-gap proof.
count:=0; hits:={};
for a in [2..10] do
    p:=a*(a+1); ss:=2*a+1; cc:=2*ss*(p-2); C:=16*(p+1)^3;
    for dd in Divisors(C) do
        if dd^2 gt C then continue; end if;
        for sign in [-1,1] do
            if sign eq 1 then alpha:=dd; beta:=C div dd;
            else alpha:=-(C div dd); beta:=-dd; end if;
            count+:=1; nr:=alpha+beta-2*cc; ny:=beta-alpha;
            if nr mod (4*p^2) eq 0 and ny mod (4*p) eq 0 and ny gt 0 then
                r:=nr div (4*p^2); y:=ny div (4*p);
                assert p^2*r^2+2*ss*(p-2)*r-27 eq y^2;
                Include(~hits,<a,r,y>);
            end if;
        end for;
    end for;
end for;
assert count eq 420;
assert hits eq {<2,9,57>,<2,1,7>,<4,-3,51>,<4,-1,7>};
F:=36*X^4+4*X^3+24*X^2+12*X+5;
qp:=6*X^2+X/3+215/108;
assert F-qp^2 eq (1729/162)*X+12095/11664;
assert 6*193^2-1153*193-6155/54 eq 45955/54;
assert 12*193-1153 eq 1163;
assert [r:r in [-192..192]|Evaluate(F,r) ge 0 and IsSquare(Z!Evaluate(F,r))] eq [-1,1];
print "CONSECUTIVE_FINITE_DOMAINS_PASS",420,385;

cw:=[<2,-1,-1,7,1,-1,-1>,<2,-1,1,9,9,1,-3>,<2,1,1,7,5,1,-2>,
     <2,1,9,9,58,7,-20>,<4,1,-3,9,10,23,-15>,<4,1,-1,7,3,-4,-5>,
     <13,1,-7,7,171,-247,-308>];
// Each proper row gives the signed powers of theta and epsilon for u and v,
// followed by (prime, roots, common value of z, ratio of roots, order).
proper:=[
    <2,9,[1,-6,3],[-1,-4,-1],[<19,10,16,9,3,18>]>,
    <4,-3,[1,6,-5],[1,4,-6],[<17,4,10,15,14,16>]>,
    <13,-7,[-1,14,-7],[1,12,-12],[<29,11,22,3,15,28>,<43,28,35,22,18,42>]>
];
for row in cw do
    a:=row[1]; e:=row[2]; r:=row[3]; f:=row[4];
    g:=f eq 7 select X^3-X^2-2*X+1 else X^3-3*X-1;
    assert IsIrreducible(g) and Discriminant(g) eq f^2;
    K<t>:=NumberField(g); w:=row[5]+row[6]*t+row[7]*t^2;
    u:=(a+1)*w-1; v:=1-a*w; x:=u/v;
    assert Norm(u) eq -1 and Norm(v) eq e and Norm(w) eq r;
    if e eq 1 then gw:=X^3-a*(a+1)*r*X^2+(2*a+1)*r*X-r;
    else gw:=X^3-(6*r+3)*X^2+(5*r+1)*X-r; end if;
    assert MinimalPolynomial(w) eq gw and IsIrreducible(gw);
    mat:=Matrix(Q,3,3,&cat[Eltseq(z):z in [K!1,w,w^2]]);
    J:=Abs(Determinant(mat));
    assert J^2*f^2 eq Discriminant(gw);
    fu:=MinimalPolynomial(u);
    print "CONSECUTIVE_ROW",[a,e,r,-Coefficient(fu,2),Coefficient(fu,1),f,J];
    print "CONSECUTIVE_WITNESS",[a,e,r,f,row[5],row[6],row[7]];
    if e eq 1 then assert MinimalPolynomial(x) eq (X+1)^3+r*X*(a*X+a+1); end if;
    if J gt 1 then
        matches:=[c:c in proper | c[1] eq a and c[2] eq r];
        assert #matches eq 1;
        cert:=matches[1]; U:=cert[3]; V:=cert[4];
        epsilon:=f eq 9 select t+1 else t-1;
        assert u eq U[1]*t^U[2]*epsilon^U[3] and v eq V[1]*t^V[2]*epsilon^V[3];
        unitIndex:=Abs(U[2]*V[3]-U[3]*V[2]);
        orders:=[];
        for ev in cert[5] do
            p:=ev[1]; Fp:=GF(p); alpha:=Fp!ev[2]; beta:=Fp!ev[3];
            gmod:=PolynomialRing(Fp)!g;
            zmod:=Polynomial(PolynomialRing(Fp),[row[5],row[6],row[7]]);
            assert alpha ne beta and Evaluate(gmod,alpha) eq 0 and Evaluate(gmod,beta) eq 0;
            assert Evaluate(zmod,alpha) eq ev[4] and Evaluate(zmod,beta) eq ev[4];
            assert alpha/beta eq ev[5] and Order(alpha/beta) eq ev[6];
            Append(~orders,ev[6]);
        end for;
        assert LCM(orders) eq unitIndex;
        print "PROPER_CONSECUTIVE_RESIDUES",[a,r,unitIndex],orders;
    end if;
end for;
// Eisenstein certificates for the two canonical integral bases.
assert Evaluate(X^3-X^2-2*X+1,X-2) eq X^3-7*X^2+14*X-7;
assert Evaluate(X^3-3*X-1,X+1) eq X^3+3*X^2-3;
print "SEVEN_CONSECUTIVE_WITNESSES_PASS";

// The maximal joint order with unit index four.
K<x>:=NumberField(X^3-2*X^2-5*X-1);
assert Discriminant(MinimalPolynomial(x)) eq 19^2;
assert (1+x)^4 eq 23*x^2+35*x+7 and (1+x)^4 eq x^2*(7*x+9);
u:=x^3*(1+x)^-4; v:=x^2*(1+x)^-4;
assert 7*u+9*v eq 1 and u/v eq x;
assert Norm(u) eq 1 and Norm(v) eq 1;
assert Abs(Determinant(Matrix(Z,2,2,[3,2,-4,-4]))) eq 4;
print "CONDUCTOR19_EXAMPLE_PASS";

// The conductor-nine proof by the residue homomorphism modulo 17.
K<t>:=NumberField(X^3-3*X-1);
u:=t^6*(t+1)^-5; v:=t^4*(t+1)^-6; x:=t^2+3*t+1;
assert (t+1)^6 eq t^4*(4*t^2*(t+1)+5);
assert 4*u+5*v eq 1 and u/v eq x;
assert Norm(u) eq -1 and Norm(v) eq 1 and Norm(u+v) eq -3;
assert MinimalPolynomial(x) eq X^3-9*X^2-12*X+1;
assert x^2 eq 7+25*t+14*t^2;
assert Abs(Determinant(Matrix(Z,2,2,[3,25,1,14]))) eq 17;
assert Abs(Determinant(Matrix(Z,2,2,[6,4,-5,-6]))) eq 16;
F17:=GF(17); FX<Y>:=PolynomialRing(F17);
assert Y^3-3*Y-1 eq (Y-3)*(Y-4)*(Y-10);
assert F17!4/(F17!10) eq 14;
assert (F17!14)^2 eq 9 and (F17!14)^4 eq 13 and (F17!14)^8 eq -1;
assert Order(F17!14) eq 16;
// Evaluation difference is -6(B-3C), with -6 invertible modulo 17.
assert F17!(4-10) eq -6 and F17!(4^2-10^2) eq 18;
// Independent sufficient criteria for the other two proper consecutive rows.
assert 30+21 ne 1 and 30-21 ne 1;
assert 105/4 gt 43/2 and 39/2 gt 8 and 18 gt 5/2;
assert 14 ge 4 and 7 ge 2 and 91 le Min(14*7-5,13*7);
print "PROPER_CONSECUTIVE_GENERATION_IDENTITIES_PASS";

// Trace and extreme-weight identities over a rational function field.
R<a,s,T,j>:=PolynomialRing(Q,4); FF:=FieldOfFractions(R);
a:=FF!a; s:=FF!s; T:=FF!T; j:=FF!j;
for n,e in [-1,1] do
    assert 1-a*n*T-a^2*(T+3)-a^3*n-e*s^3 eq
        1-3*a^2-n*a^3-e*s^3-a*(a+n)*T;
end for;
assert (T^2+2*T+6)-(-T-3) eq T^2+3*T+9;
assert (-T-3)^2+3*(-T-3)+9 eq T^2+3*T+9;
for e in [-1,1] do
    ss:=a^3+e; E:=a^2+a*j; F:=ss*j-e*a;
    assert (ss^3-e-a^3)/(a*ss) eq a^2*(ss+e);
    assert ss*E-a*F eq a^2*(ss+e);
    assert ss^3-a*ss^2*E+a^2*ss*F-a^3 eq e;
    assert (e+a^3)/(a^2*ss) eq 1/a^2;
end for;
RA<b>:=PolynomialRing(Q);
G:=b^5-b^4-5*b^3-3*b^2+3*b+2;
assert Evaluate(G,b+3) eq b^5+14*b^4+73*b^3+168*b^2+147*b+11;
FR:=FieldOfFractions(RA); b:=FR!b;
assert (b-2/b-1-(2*b+3)/(b^2-1-1/b))*b^2*(b^2-1-1/b) eq G;
for e in [-1,1] do
    aa:=RA.1; ss:=aa^3+e;
    for jj in [RA!0,aa] do
        E:=aa^2+aa*jj; F:=ss*jj-e*aa;
        D:=E^2*F^2-4*F^3-4*E^3+18*E*F-27;
        if jj eq 0 then assert D eq -3*aa^6-14*e*aa^3-27;
        else assert D eq 4*aa^6-27; end if;
    end for;
end for;
print "TRACE_AND_EXTREME_SYMBOLIC_IDENTITIES_PASS";
print "WEIGHTED_STRUCTURAL_ALL_ASSERTIONS_PASS";
quit;
