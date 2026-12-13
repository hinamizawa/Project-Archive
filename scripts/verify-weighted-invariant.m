// Reconstruct the twenty rows of Appendix A, Table 4, including unit indices.
// Completeness inputs: Lee--Louboutin, Theorem 1, pp. 34--35, and the complete
// Thomas--Mignotte unit Thue lists recorded in Hoshi arXiv:0810.3374v4, pp. 1--3.
// This program checks their translation and applications, not the source proofs.
// Exact algebraic arithmetic; class groups requested with Proof := "Full".
// Reconstructed on 18 October 2026; see weighted-verification.md.
SetSeed(1); SetQuitOnError(true); print "Magma", GetVersion();
Q:=Rationals(); Z:=Integers(); PX<X>:=PolynomialRing(Q);
function SF(m)
 return X^3-m*X^2-(m+3)*X-1;
end function;
function Sols(m)
 S:=[[1,0],[0,-1],[-1,1]];
 if m eq -1 then S cat:=[[-1,-1],[-1,2],[2,-1],[5,4],[4,-9],[-9,5]]; end if;
 if m eq 0 then S cat:=[[2,1],[1,-3],[-3,2]]; end if;
 if m eq 2 then S cat:=[[-7,-2],[-2,9],[9,-7]]; end if;
 return S cat [[-v[1],-v[2]]:v in S];
end function;
// Parametric family at every parameter where a nontrivial unit representation exists,
// followed by all four exceptional normalized Lee-Louboutin forms.
models:=[[-1,1,1,0,1], [0,1,1,0,1], [2,1,1,0,1],[-1,1,1,2,1],[0,1,0,3,1],[-1,0,1,1,-1],[-1,-1,-2,5,9]];
keys:={}; results:=[];
for model in models do
 m,p,q,h,j:=Explode(model); K<r>:=NumberField(SF(m));
 theta:=(p*r+q)/(h*r+j);
 C:=Matrix(Q,2,2,[j,q,-h,-p]); assert Abs(Determinant(C)) eq 1;
 assert Abs(Norm(h*r+j)) eq 1;
 print "NORMALIZED_MODEL",model,MinimalPolynomial(theta),"DENOM_NORM",Norm(h*r+j);
 for sol in Sols(m) do
  xx,yy:=Explode(sol);
  assert Abs(xx^3-m*xx^2*yy-(m+3)*xx*yy^2-yy^3) eq 1;
  coords:=C^-1*Matrix(Q,2,1,[xx,yy]);
  t:=coords[1,1];b:=coords[2,1];assert Denominator(t) eq 1 and Denominator(b) eq 1;
  t:=Z!t;b:=Z!b;
  assert Abs(Norm(t+b*theta)) eq 1;
  candidates:=[];
  if t gt Abs(b) and Abs(b) gt 1 then
   Append(~candidates,<Abs(b),t,Sign(b)*theta>);
  end if;
  if b gt Abs(t) and Abs(t) gt 1 then
   Append(~candidates,<Abs(t),b,Sign(t)/theta>);
  end if;
  for candidate in candidates do
   a,s,x:=Explode(candidate);fx:=MinimalPolynomial(x);
   E:=Z!Coefficient(fx,2);F:=Z!Coefficient(fx,1);c:=-Z!Coefficient(fx,0);
   v:=1/(a*x+s);u:=x*v;
   n:=Z!Norm(u);e:=Z!Norm(v);
   assert IsIntegral(u) and IsIntegral(v) and Abs(n) eq 1 and Abs(e) eq 1;
   assert a*u+s*v eq 1 and IsIrreducible(fx);
   key:=<a,s,n,e,E,F,c>;
   if key notin keys then
    Include(~keys,key);
    O:=MaximalOrder(K);D:=Discriminant(O);cond:=Z!Sqrt(D);
    assert Discriminant(fx) eq D;
    CG,cm:=ClassGroup(O:Proof:="Full");U,um:=UnitGroup(O);
    assert Invariants(U) eq [2,0,0];
    cc:=[Eltseq((O!z)@@um):z in [u,v]];
    M:=Abs(Determinant(Matrix(Z,2,2,[cc[1][2],cc[2][2],cc[1][3],cc[2][3]])));
    row:=[a,s,n,e,E,F,c,cond,Z!Norm(u+v),M];Append(~results,row);
   end if;
  end for;
 end for;
end for;
Sort(~results);assert #keys eq 20;
assert #[v:v in results|Abs(v[9]) eq 1] eq 12;
for row in results do print "INDEPENDENT_INVARIANT_ROW",row; end for;
print "INVARIANT_CLASSIFICATION_RECONSTRUCTED",#results;
quit;
