# Small nonunit norms in doubly twisted Thue equations

This table supplements the [weighted-unit manuscript](../Draft/weighted-unit-equations-and-doubly-twisted-thue-equations.tex). Use the same conventions for $h,\lambda,\mu,\alpha=\lambda^p\mu^q$ and $r$. Take $h\ge0$, $0<x<|y|$ and identify conjugate twists at a fixed parameter. Here $n=\mathrm N(x-y\alpha)$ is signed. The table covers $1\le r\le3$ and $2\le |n|\le6$.

There are seven classes at absolute norm three and twelve at absolute norm five. Three classes require two exponents, meaning $pq(p-q)\ne0$. The row marked “excluded” is the only additional irreducible cubic left by the square test. Its order cannot embed in any $A_h$. Including the manuscript's 47 classes gives 66 for $1\le |n|\le6$ in this coordinate range.

| $x$ | $y$ | $n$ | $T$ | $S$ | $\sqrt{\Delta}$ | $h$ | Representative $(p,q)$ |
|---:|---:|---:|---:|---:|---:|---:|:---|
| 1 | -2 | -3 | 36 | -21 | 639 | 1 | (-4, -1) |
| 1 | -2 | -3 | 0 | -3 | 9 | 1 | (1, 0) |
| 1 | -2 | 3 | 15 | -9 | 72 | 1 | (-2, 1) |
| 1 | -2 | 3 | -3 | 0 | 9 | 1 | (-1, 0) |
| 1 | 4 | -3 | 9 | 6 | 9 | 1 | (-2, 0) |
| 2 | 5 | 3 | 9 | 6 | 9 | 1 | (-2, 0) |
| 2 | 11 | -3 | 69 | 18 | 477 | 1 | (-4, 0) |
| 1 | -2 | -5 | 1 | -4 | 13 | 2 | (1, 0) |
| 3 | -4 | -5 | -4 | 1 | 13 | 2 | (-1, 0) |
| 1 | -2 | 5 | -4 | 1 | 13 | 2 | (-1, 0) |
| 2 | -3 | 5 | -4 | 1 | 13 | 2 | (-1, 0) |
| 1 | 2 | 5 | -4 | 1 | 13 | 2 | (-1, 0) |
| 1 | -3 | -5 | 1 | -4 | 13 | 2 | (1, 0) |
| 1 | 3 | -5 | -4 | 1 | 13 | 2 | (-1, 0) |
| 8 | -11 | -5 | -4 | 1 | 13 | 2 | (-1, 0) |
| 1 | -4 | 5 | 1 | -4 | 13 | 2 | (1, 0) |
| 1 | -6 | -5 | 35 | -12 | 65 | 2 | (-2, 1) |
| 1 | -6 | -5 | -157 | 20 | 5025 | none | excluded |
| 3 | 8 | -5 | -4 | 1 | 13 | 2 | (-1, 0) |
| 3 | -11 | 5 | 1 | -4 | 13 | 2 | (1, 0) |

## Completeness

The defining cubic is irreducible modulo two for both parities of $h$ and has odd discriminant. Thus two is inert, so the valuation at two of a nonzero integral norm is a multiple of three. This excludes absolute norms two, four and six.

For $|n|=3,5$, a common divisor of the coordinates would have cube dividing $n$, so the coordinates are relatively prime. Neither $x^3-n$ nor $n+(|y|-x)^3$ vanishes. Both are divisible by $|y|$, whence $|y|\le27+|n|$. The norm expansion gives the additional condition $xy\mid x^3-y^3-n$. This leaves eleven signed coordinate lines for three and twenty-one for five.

On each line the two traces are $T=T_0+yk$, $S=S_0+xk$ for $k\in\mathbb Z$. Substitute these into the square comparison in Lemma 2.1 of the manuscript. After cancelling a common factor from the two squares, write

$$
w^2\Delta(k)=(Ak^2+Bk+C)^2+Lk+J,\qquad A>0.
$$

Here $L,J$ do not both vanish. Let $R$ be the largest real root of $Az^2-(|B|+|L|)z-|C|-|J|=0$. If $|k|>R$, then the positive integer $Ak^2+Bk+C$ exceeds $|Lk+J|$. The distance to either neighboring square is at least $Ak^2+Bk+C$, so the displayed identity can give a square only if $Lk+J=0$. Test all integers with $|k|\le R$ and any isolated integral zero of $Lk+J$ outside this interval. Modular square tests discard only impossible residues. For each positive square discriminant, test irreducibility by excluding roots $\pm1$.

Finally, $\mathbb Z[\alpha]\subseteq A_h$ implies $h^2+h+7\mid\sqrt{\Delta}$. Testing all $h\ge0$ with $h^2+h+7\le\sqrt{\Delta}$ gives exactly the possibilities in the table. Direct multiplication in the equation order verifies each displayed monomial. Its conjugates exhaust the roots and multiplicative independence gives uniqueness for each root. See the [verification instructions](weighted-verification.md#small-weights-and-twists) for the exact replay.
