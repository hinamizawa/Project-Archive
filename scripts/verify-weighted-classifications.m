// Exact checks for Sections 3--5 and Appendices A and C of
// Draft/weighted_unit_manuscript.tex. Reconstructed on 18 October 2026.
// Finite domains are justified by the manuscript's cutoff and factor arguments.
// Coefficient rings ZZ, QQ, exact integer squares and algebraic number fields.
SetSeed(1);
SetQuitOnError(true);
print "Magma", GetVersion();
Z:=Integers(); Q:=Rationals(); PK<k>:=PolynomialRing(Q);
PX<X>:=PolynomialRing(Q);

function Disc(E,F,c)
  return E^2*F^2-4*F^3+4*c*E^3-18*c*E*F-27;
end function;

function Matched(D)
  A:=Q!Isqrt(Z!Coefficient(D,4)); assert A^2 eq Coefficient(D,4);
  L:=Coefficient(D,3)/(2*A);
  C:=(Coefficient(D,2)-L^2)/(2*A);
  qp:=A*k^2+L*k+C;
  res:=D-qp^2; assert Degree(res) le 1;
  h:=Coefficient(res,1); j:=Coefficient(res,0);
  q:=LCM(Denominator(L),Denominator(C));
  G:=GCD(q,Z!(q*L)); r0:=(Z!(q*C)) mod G;
  d0:=Minimum(r0,G-r0); assert d0 gt 0;
  return A,L,C,h,j,q,G,d0;
end function;

function Boundary(D,N)
  A,L,C,h,j,q,G,d0:=Matched(D); delta:=Q!d0/q;
  H:=Abs(L)+Abs(h)/(2*delta);
  K:=Abs(C)+Abs(j)/(2*delta)+delta/2;
  vals:=[A*N^2-Abs(L)*N-Abs(C)-delta,
          2*A*N-Abs(L),A*N^2-H*N-K,2*A*N-H];
  assert &and[v gt 0:v in vals];
  return [Q!q,Q!G,Q!d0] cat vals;
end function;

function RatioData(a,s,n,e)
  assert GCD(a,s) eq 1 and (n*a^3-1) mod s eq 0 and (e*s^3-1) mod a eq 0;
  c:=n*e; t:=(s^3-e+c*a^3) div (a*s);
  E0:=(t*InverseMod(s,a)) mod a; F0:=(s*E0-t) div a;
  D:=Disc(E0+a*k,F0+s*k,c);
  return E0,F0,D;
end function;

procedure VerifyPair(a,s,n,e,E,F)
  c:=n*e; P:=X^3+E*X^2+F*X-c;
  assert IsIrreducible(P); D:=Z!Discriminant(P); assert D gt 0 and IsSquare(D);
  K<x>:=NumberField(P); v:=1/(a*x+s); u:=x*v;
  assert Norm(u) eq n and Norm(v) eq e and a*u+s*v eq 1;
  fu:=MinimalPolynomial(u); fv:=MinimalPolynomial(v);
  assert &and[Denominator(z) eq 1:z in Coefficients(fu) cat Coefficients(fv)];
  O:=MaximalOrder(K); DK:=Z!Discriminant(O); J:=Isqrt(D div DK);
  assert J^2*DK eq D and IsSquare(DK);
  assert Discriminant(fu) eq s^6*D and Discriminant(fv) eq a^6*D;
  print "ROW", [a,s,n,e,E,F,c,Isqrt(DK),J], "T,B", [-Coefficient(fu,2),Coefficient(fu,1)];
end procedure;

small:=[
<2,3,-1,-1,0,-3,100>,<2,3,-1,1,1,0,14>,
<2,9,-1,-1,1,-16,138>,<2,9,-1,1,0,-20,171>,
<2,7,1,-1,0,-12,106>,<2,7,1,1,1,-9,136>,
<3,2,-1,-1,0,-2,97>,<3,4,-1,1,0,-1,32>,
<3,7,-1,1,0,-5,83>,<3,14,-1,-1,0,-22,153>,
<3,28,-1,1,0,-87,2365>,<3,2,1,-1,0,1,14>,
<3,13,1,1,0,-19,1535>,<3,26,1,-1,0,-75,2040>,
<4,5,-1,1,3,3,63>,<4,13,-1,1,1,-7,207>,
<4,65,-1,1,0,-264,16917>,<4,3,1,-1,3,3,30>,
<4,7,1,-1,2,1,43>,<4,9,1,1,2,-1,50>,
<4,21,1,1,3,-12,351>,<4,63,1,-1,0,-248,15892>];
print "SMALL-WEIGHT INVENTORY AND FULL CUTOFF ENUMERATION";
for a in [2..4] do
  tuples:={};
  for n in [-1,1] do
    for s in Divisors(Abs(n*a^3-1)) do
      if s le 1 then continue; end if;
      for e in [-1,1] do
        if GCD(a,s) eq 1 and (e*s^3-1) mod a eq 0 then Include(~tuples,<a,s,n,e>); end if;
      end for;
    end for;
  end for;
  assert tuples eq {<r[1],r[2],r[3],r[4]>:r in small|r[1] eq a};
  count:=0; hits:=0; zero:=[];
  for row in small do
    if row[1] ne a then continue; end if;
    s:=row[2]; n:=row[3]; e:=row[4]; N:=row[7];
    E0,F0,D:=RatioData(a,s,n,e);
    assert E0 eq row[5] and F0 eq row[6];
    b:=Boundary(D,N);
    print "CUTOFF",[a,s,n,e,E0,F0,N],b;
    print "GCD(D,Dprime)",GCD(D,Derivative(D));
    for ki in [-N+1..N-1] do
      count+:=1; d:=Z!Evaluate(D,ki);
      if d eq 0 then Append(~zero,<s,n,e,ki>); end if;
      if d gt 0 and IsSquare(d) then
        E:=E0+a*ki; F:=F0+s*ki; P:=X^3+E*X^2+F*X-n*e;
        if IsIrreducible(P) then hits+:=1; VerifyPair(a,s,n,e,E,F); else print "REDUCIBLE",[a,s,n,e,ki]; end if;
      end if;
    end for;
  end for;
  assert count eq [1324,12630,67098][a-1];
  assert hits eq [10,8,4][a-1];
  print "SMALL TOTAL",a,count,hits,"ZERO",zero;
end for;

print "CONSECUTIVE UNBOUNDED r VIA SIGNED FACTORS";
count:=0; factorhits:={};
for a in [2..10] do
  p:=a*(a+1); ss:=2*a+1; cc:=2*ss*(p-2); C:=16*(p+1)^3;
  for dd in Divisors(C) do
    if dd^2 gt C then continue; end if;
    for sign in [-1,1] do
      if sign eq 1 then alpha:=dd; beta:=C div dd; else alpha:=-(C div dd); beta:=-dd; end if;
      count+:=1;
      nr:=alpha+beta-2*cc; ny:=beta-alpha;
      if nr mod (4*p^2) eq 0 and ny mod (4*p) eq 0 and ny gt 0 then
        r:=nr div (4*p^2); y:=ny div (4*p);
        assert p^2*r^2+2*ss*(p-2)*r-27 eq y^2;
        Include(~factorhits,<a,r,y>);
        print "FACTOR HIT",a,r,y,alpha,beta;
      end if;
    end for;
  end for;
end for;
assert count eq 420;
assert factorhits eq {<2,9,57>,<2,1,7>,<4,-3,51>,<4,-1,7>};
print "SIGNED FACTOR COUNT",count;
F:=36*k^4+4*k^3+24*k^2+12*k+5;
qp:=6*k^2+k/3+215/108;
assert F-qp^2 eq (1729/162)*k+12095/11664;
assert 6*193^2-1153*193-6155/54 eq 45955/54;
assert 12*193-1153 eq 1163;
hits:=[r:r in [-192..192]|Evaluate(F,r) ge 0 and IsSquare(Z!Evaluate(F,r))];
assert hits eq [-1,1]; print "EXCEPTIONAL CONSECUTIVE",385,hits;

print "CONSECUTIVE EXACT FIELD WITNESSES";
cw:=[<2,-1,-1,7,1,-1,-1>,<2,-1,1,9,9,1,-3>,<2,1,1,7,5,1,-2>,
     <2,1,9,9,58,7,-20>,<4,1,-3,9,10,23,-15>,<4,1,-1,7,3,-4,-5>,
     <13,1,-7,7,171,-247,-308>];
for row in cw do
  a:=row[1]; e:=row[2]; r:=row[3]; f:=row[4];
  g:=f eq 7 select X^3-X^2-2*X+1 else X^3-3*X-1;
  K<t>:=NumberField(g); w:=row[5]+row[6]*t+row[7]*t^2;
  u:=(a+1)*w-1; v:=1-a*w; x:=u/v;
  assert Norm(u) eq -1 and Norm(v) eq e and Norm(w) eq r;
  if e eq 1 then gw:=X^3-a*(a+1)*r*X^2+(2*a+1)*r*X-r;
  else gw:=X^3-(6*r+3)*X^2+(5*r+1)*X-r; end if;
  assert MinimalPolynomial(w) eq gw;
  mat:=Matrix(Q,3,3,&cat[Eltseq(z):z in [K!1,w,w^2]]);
  assert Abs(Determinant(mat))^2*f^2 eq Discriminant(gw);
  fu:=MinimalPolynomial(u); print "CONSEC WITNESS",[a,e,r,-Coefficient(fu,2),Coefficient(fu,1),f,Abs(Determinant(mat))];
  px:=MinimalPolynomial(x);
  if e eq 1 then assert px eq (X+1)^3+r*X*(a*X+a+1); end if;
end for;

gaprows:=[<4,3,7,-1,1,80>,<4,5,9,-1,-1,171>,<4,9,13,1,1,60>,
<5,2,7,1,-1,103>,<5,2,7,1,1,130>,<5,4,9,1,1,50>,<5,9,14,1,-1,220>,
<7,2,9,-1,-1,135>,<7,2,9,-1,1,162>,<8,19,27,1,-1,1063>];
print "GAP INVENTORIES";
for gap in [2..8] do
  tuples:=[];
  for a in [2..gap^3-gap+1] do
    s:=a+gap;
    for n,e in [-1,1] do
      if GCD(a,gap) eq 1 and (gap^3*n+1) mod s eq 0 and (gap^3*e-1) mod a eq 0 then Append(~tuples,<a,s,n,e>); end if;
    end for;
  end for;
  print "GAP INVENTORY",gap,tuples;
  if gap eq 2 then assert tuples eq [<7,9,1,1>];
  elif gap eq 3 then assert tuples eq [<4,7,1,-1>];
  else assert Seqset(tuples) eq {<r[2],r[3],r[4],r[5]>:r in gaprows|r[1] eq gap}; end if;
end for;

print "GAP2 EXACT CUTOFF AND HITS";
D2:=3969*k^4-568*k^3+958*k^2-264*k+17;
print Boundary(D2,613);
hits:=[r:r in [-612..612]|r mod 2 eq 1 and Evaluate(D2,r) gt 0 and IsSquare(Z!Evaluate(D2,r))];
assert hits eq [-1]; print "GAP2",612,hits;

print "GAP3 EXACT CUTOFF AND HITS";
a:=4;s:=7;n:=1;e:=-1; gamma:=(1-a^3*n-s^3*e) div a;
T:=a*k+gamma; Du:=T^2*k^2-4*k^3-4*n*T^3+18*n*T*k-27;
print Boundary(Du,80813);
cnt:=0;hits:=[];
for b in [-80812..80812] do
  if (b-5) mod 49 ne 0 then continue; end if;
  cnt+:=1; d:=Z!Evaluate(Du,b);
  if d gt 0 and IsSquare(d) then Append(~hits,b); end if;
end for;
assert cnt eq 3299 and #hits eq 0; print "GAP3",cnt,hits;

print "GAPS 4,5,7,8 CUTOFFS AND HITS";
gaptests:=612+3299; gaphits:=1;
for row in gaprows do
  gap:=row[1];a:=row[2];s:=row[3];n:=row[4];e:=row[5];N:=row[6];
  gamma:=(1-a^3*n-s^3*e) div a;
  B0:=((3-2*a*gamma)*InverseMod(a^2,s^2)) mod s^2;
  B:=s^2*k+B0; T:=a*B+gamma;
  Du:=T^2*B^2-4*B^3-4*n*T^3+18*n*T*B-27;
  D:=Du/s^6; assert &and[Denominator(z) eq 1:z in Coefficients(D)];
  print "GAP CUTOFF",[gap,a,s,n,e,B0,N],Boundary(D,N);
  if gap eq 8 then assert D eq 263169*k^4+353434*k^3+174607*k^2+37358*k+2889; end if;
  hits:=[]; gaptests+:=2*N-1;
  for ki in [-N+1..N-1] do
    d:=Z!Evaluate(D,ki);
    if d gt 0 and IsSquare(d) then
      b:=s^2*ki+B0; tt:=a*b+gamma; fu:=X^3-tt*X^2+b*X-n;
      if IsIrreducible(fu) then
        Append(~hits,ki); K<u>:=NumberField(fu); v:=(1-a*u)/s; x:=u/v;
        px:=MinimalPolynomial(x); VerifyPair(a,s,n,e,Z!Coefficient(px,2),Z!Coefficient(px,1));
        print "GAP ROW",[gap,a,s,n,e,tt,b];
      else print "GAP REDUCIBLE",[gap,a,s,n,e,ki]; end if;
    end if;
  end for;
  gaphits+:=#hits;
  print "GAP HITS",[gap,a,s,n,e],hits;
end for;
assert gaptests eq 8249 and gaphits eq 12;
print "GAP TOTAL",gaptests,gaphits;
print "FRESH_CLASSIFICATION_ALL_ASSERTIONS_PASS";
quit;
