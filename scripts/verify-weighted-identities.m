// Exact symbolic identities for Draft/weighted_unit_manuscript.tex.
SetSeed(1);
SetQuitOnError(true);
print "Magma",GetVersion();
// Bounded norms. First eliminate the inverse trace on the signed norm line.
Q:=Rationals();
P<x,y,n,t>:=PolynomialRing(Q,4);
K:=FieldOfFractions(P);
u:=x^3; v:=y^3;
s:=K!(n-u+v+x^2*y*t)/(x*y^2);
delta:=func<T,S | T^2*S^2-4*(T^3+S^3)+18*T*S-27>;
quad:=x^4*y^2*t^2+x^2*y*(n-3*u-v)*t+(u-2*n)*(2*u-v);
L:=4*x^2*y*(v-n)*(n+u)*(u+v);
J:=4*((u+v)^2*(n*(u-v)-2*u*v)-(u*n+v^2)*(n-v)*(n+u));
traceL:=L; traceJ:=J;
assert (x*y)^6*delta(t,s)-quad^2 eq L*t+J;
assert Evaluate(J,[x,y,v,t]) eq -4*v*(u+v)^3;
assert Evaluate(J,[x,y,-u,t]) eq -4*u*(u+v)^3;
assert Evaluate(J,[-y,y,n,t]) eq 4*v*(n-v)^3;
assert delta(t,-t-3) eq (t^2+3*t+9)^2;
assert 1+5+9+32+96 eq 143 and 144 le 2^12 and 2393 lt 2^12;
assert 24^2 lt 3*14^2;

// The vanishing divisor N=-(Y-X)^3. Both neighboring-square comparisons.
P<X,Y,k>:=PolynomialRing(Q,3);
U:=X+Y; D:=Y-X; prod:=X*Y;
T:=3+Y*k; S:=3+X*k;
assert X^3-X^2*Y*T+X*Y^2*S-Y^3 eq -D^3;
V:=(prod*k+U)^2-4*U*D^2*k-U^2-27*D^2;
assert delta(T,S) eq k^2*V;
assert k^2*V-(k*(prod*k+U)-2)^2 eq 4*U*k*(1-D^2*k^2)-28*D^2*k^2-4;
// Divide the inequalities by U^2*b or U^2 and use U>=101, D^2<U/100.
assert (1-1/10100)/2-2/101-5/101^2 gt 2/5;
assert 4/100+1/3+27/(300*101) lt 2/5;
assert 8/100+4/101+28/10100+4/101^2 lt 1/5;
// The orbit in the invariant-order argument preserves the absolute value of the form.
F:=func<m,X,Y | X^3-m*X^2*Y-(m+3)*X*Y^2-Y^3>;
assert F(k,-Y,X+Y) eq -F(k,X,Y);
assert Matrix(Integers(),2,2,[0,-1,1,1])^3 eq -IdentityMatrix(Integers(),2);
// log(100+3/2)>4.51. Bound the tail of the exponential series for e.
assert &+[1/Factorial(i): i in [0..5]]+7/(6*Factorial(6)) lt 272/100;
assert (272/100)^451 lt (203/2)^100 and 451-344 eq 214/2;
print "BOUNDED_NORM_IDENTITIES_PASS";

Q:=Rationals(); R<a,s,B,E>:=PolynomialRing(Q,4); F:=FieldOfFractions(R);
a:=F!a;s:=F!s;B:=F!B;E:=F!E;
for n,e in [-1,1] do
  c:=n*e; gamma:=(1-n*a^3-e*s^3)/a; T:=a*B+gamma;
  Du:=T^2*B^2-4*B^3-4*n*T^3+18*n*T*B-27;
  L:=gamma-2/a-2*n*a^2;
  C:=-4*n*a*gamma+2*gamma/a^2+5*n-2/a^3-2*a^3;
  QB:=a*B^2+L*B+C;
  h:=4*(1+n*a^3)*(1+e*s^3)*(n*a^3-e*s^3)/a^4;
  j:=-4*n*gamma^3-27-C^2;
  assert Du-QB^2 eq h*B+j;
  // Here n=N(u), e=N(v). The signed reciprocal n/u has norm one.
  // Use the free variable E to check its entire cubic before fixing a ratio.
  assert -n*E^3*((n/E)^3-T*(n/E)^2+B*(n/E)-n) eq E^3-B*E^2+n*T*E-1;
  assert (n*a)^3-B*(n*a)^2+n*T*(n*a)-1 eq -e*s^3;
  assert delta(B,n*T) eq Du;
  // Specialize the general trace identity at (n*a,1,-e*s^3,B).
  args:=[n*a,F!1,-e*s^3,B];
  assert Evaluate(quad,args) eq a^3*QB;
  assert Evaluate(traceL,args) eq a^6*h and Evaluate(traceJ,args) eq a^6*j;
  assert a^3*QB+2*e*s^3 eq a^2*(a^2*B^2-(3*n*a^3+1+e*s^3)*B
                                     +a*(2*a^3+4*n*e*s^3-n));
  t:=(s^3-e+c*a^3)/(a*s); FF:=(s*E-t)/a;
  BB:=e*s*FF+3*a*n; TT:=a*BB+gamma;
  Duu:=TT^2*BB^2-4*BB^3-4*n*TT^3+18*n*TT*BB-27;
  Dx:=E^2*FF^2-4*FF^3+4*c*E^3-18*c*E*FF-27;
  assert Duu eq s^6*Dx;
  // Along the ratio line the normalized square has leading term a*s*z^2.
  Rz<z>:=PolynomialRing(F);
  Ez:=E+a*z; Fz:=FF+s*z; Bz:=BB+e*s^2*z;
  Qz:=(1/s^3)*(a*Bz^2+L*Bz+C);
  Dz:=Ez^2*Fz^2-4*Fz^3+4*c*Ez^3-18*c*Ez*Fz-27;
  assert Degree(Qz) eq 2 and LeadingCoefficient(Qz) eq a*s;
  assert s^6*(Dz-Qz^2) eq h*Bz+j;
  // Proposition 5.2 uses the traces (F,-cE) of c/t and the signed norm n.
  signedY:=-c*s;
  assert a^3-a^2*signedY*Fz+a*signedY^2*(-c*Ez)-signedY^3 eq n;
  assert delta(Fz,-c*Ez) eq Dz;
  ratioArgs:=[Rz!a,Rz!signedY,Rz!n,Fz];
  ratioQuad:=Evaluate(quad,ratioArgs);
  assert (a*s)^6*Dz-ratioQuad^2 eq Evaluate(traceL,ratioArgs)*Fz+Evaluate(traceJ,ratioArgs);
  // The quotient by a^2 is an integer polynomial in a, signedY and Fz.
  assert ratioQuad+2*e*s^3 eq a^2*(a^2*signedY^2*Fz^2
      +signedY*(n-3*a^3-signedY^3)*Fz+a*(2*a^3-signedY^3-4*n));
  // Lemma 7.2 gives the same quadratic by matching the quartic in z.
  ratioL:=Coefficient(Dz,3)/(2*a*s);
  ratioC:=(Coefficient(Dz,2)-ratioL^2)/(2*a*s);
  assert ratioQuad eq (a*s)^3*(a*s*z^2+ratioL*z+ratioC);
  // Determining coefficients of v=(1-a*u)/s gives the stated integrality progression.
  Tv:=(3-a*T)/s; Bv:=(3-2*a*T+a^2*B)/s^2;
  assert Bv eq (3-2*a*gamma-a^2*B)/s^2;
  assert (1-a*T+a^2*B-a^3*n)/s^3 eq e;
end for;
print "RATIO_DISCRIMINANT_AND_QB_IDENTITIES_PASS";

R<a,r,X>:=PolynomialRing(Q,3); P:=a*(a+1); S:=2*a+1;
Dc:=P^2*r^2+2*S*(P-2)*r-27;
// In the positive second-norm case let z=u+v, r=N(z), eta=-v/u.
// N(1-X*z)-1 has the three roots 0, a, a+1.
assert 1-P*r*X+S*r*X^2-r*X^3 eq 1-r*X*(X-a)*(X-a-1);
// Clear the denominator in z=(eta-1)/((a+1)*eta-a) to get the cubic of eta.
den:=(a+1)*X-a;
Te:=3+(a+1)*r; Se:=3+a*r;
assert (X-1)^3-P*r*(X-1)^2*den+S*r*(X-1)*den^2-r*den^3
       eq X^3-Te*X^2+Se*X-1;
assert a^3-a^2*(a+1)*Te+a*(a+1)^2*Se-(a+1)^3 eq -1;
// N(1-eta)=N(z/u)=-r identifies the parameter k=r in the cube identity.
assert Se-Te eq -r;
assert Evaluate(V,[a,a+1,r]) eq Dc and delta(Te,Se) eq r^2*Dc;
print "WEIGHTED_TRACE_AND_CUBE_SPECIALIZATIONS_PASS";
assert P^2*S^2*r^4-4*S^3*r^3-4*P^3*r^4+18*P*S*r^3-27*r^2 eq r^2*Dc;
// Odd squares bracketing Dc for r <= -2 and r >= 2 in Section 6.1.
W0:=P*r+S;
assert W0^2-Dc eq 4*S*r+S^2+27;
assert (W0+2)^2-Dc eq 4*(P+S)*(1+r)+32;
assert (W0-2)^2-Dc eq 4*(P-S)*(1-r)+32;
assert Dc-(W0-4)^2 eq (8*P-4*S)*(r-2)+12*P-44;
assert Evaluate(Dc,[a,R!1,X]) eq (P+S-2)^2-32;
assert Evaluate(Dc,[a,R!(-1),X]) eq (P-S-2)^2-32;
assert Evaluate(Dc,[a,R!2,X]) eq (2*P+S-1)^2-(6*S+29);
assert Evaluate(Dc,[a,R!(-2),X]) eq (2*P-S-1)^2+(6*S-29);
// The discriminant quartic's double-square factorization uses C=16(P+1)^3.
cc:=2*S*(P-2); assert cc^2+108*P^2 eq 16*(P+1)^3;
// Substitution w=(x+1)/(a*x+a+1) has numerator exactly the claimed ratio polynomial.
A:=a*X+a+1;
assert (X+1)^3-P*r*(X+1)^2*A+S*r*(X+1)*A^2-r*A^3 eq (X+1)^3+r*X*A;
// lambda=-w, r=-k; use formal r as k here.
assert X^3-r*P*X^2-r*S*X-r eq X^3-r*(a*X+1)*((a+1)*X+1);
// For r=+/-1, reciprocal inverse polynomial.
for rr in [-1,1] do
  assert -Q!rr*(1-P*rr*X+S*rr*X^2-rr*X^3) eq X*(X-a)*(X-a-1)-rr;
end for;
print "CONSECUTIVE_SYMBOLIC_IDENTITIES_PASS";

R<r,X>:=PolynomialRing(Q,2);
g:=X^3-(63*r-8)*X^2+(16*r-1)*X-r;
gz:=X^3-(63*r-11)/2*X^2+(9-55*r)/2*X-(6*r-1);
assert Evaluate(g,[r,2*X+1])/8 eq gz;
T:=(63*r-11)/2;B:=(9-55*r)/2;N:=6*r-1;
D:=T^2*B^2-4*B^3-4*N*T^3+18*N*T*B-27*N^2;
Q2:=3969*r^4-568*r^3+958*r^2-264*r+17;
assert D eq Q2/16;
q2:=63*r^2-284*r/63+1860823/250047;
assert Q2-q2^2 eq -3101834240*r/15752961-2399762699776/62523502209;
print "GAP2_SYMBOLIC_IDENTITIES_PASS";
print "FRESH_IDENTITIES_ALL_ASSERTIONS_PASS";
quit;
