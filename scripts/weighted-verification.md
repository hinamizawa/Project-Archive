# Exact checks for the weighted-unit manuscript

The [weighted manuscript](../Draft/weighted-unit-equations-and-doubly-twisted-thue-equations.tex) gives estimates for doubly twisted Thue inequalities and two classifications at absolute norm one. The Magma runner checks identities and consecutive classes. A separate [Python check](#small-weights-and-twists) reads the tables of twists and the [supplement on small nonunit norms](weighted-small-norms.md). See the [mathematical record](../PROJECT_KNOWLEDGE.md#reorganized-weighted-manuscript) for theorem dependencies and source editions.

## Invocation and records

Run the native Magma installation from the repository root with the execution settings in the [environment guide](../Environment.md#codex-execution-on-this-pc).

```powershell
./scripts/verify-weighted.ps1
```

Use `-Magma 'C:/path/to/magma.exe'` to override executable discovery, or `-OutputDirectory 'build/example'` to select another output root. The execution requirements and tool configuration are in [Environment.md](../Environment.md#rendering-and-mathematical-checks).

The runner uses `-n -S 1 -b`. Each program sets seed 1 and stops on errors. Each run retains hash-verified source and program snapshots, exact arguments, the Magma version, executable and log hashes, exit codes, timings and a `verification-record.json`. Both completion markers and absence of error messages are required. The runner compares all seven consecutive-classification rows and all seven explicit field witnesses with the current manuscript, then checks that every input is unchanged.

## Current checks

| Program | Scope | Completion marker |
| --- | --- | --- |
| [verify-weighted-identities.m](verify-weighted-identities.m) | Elimination of the inverse trace, the three specializations of the residual, the square on the exceptional line, the cube identities and rational estimates in Lemma 2.2, the cubic substitution and a rational check on the exponent in Corollary 3.2. Also checks the weighted transformations, discriminants, square comparisons, consecutive identities and historical gap-two identities. | `BOUNDED_NORM_IDENTITIES_PASS`, `WEIGHTED_TRACE_AND_CUBE_SPECIALIZATIONS_PASS` and `FRESH_IDENTITIES_ALL_ASSERTIONS_PASS` |
| [verify-weighted-structural.m](verify-weighted-structural.m) | Earlier enumeration of 420 signed factor pairs and 385 exceptional parameters, all seven witnesses and additive indices, the signed unit exponents and residue maps for all three proper orders, and the historical conductor-19 and extreme-family checks. Also verifies the earlier trace-index identities for individual orders. | `WEIGHTED_STRUCTURAL_ALL_ASSERTIONS_PASS` |

For each choice of $n,e$, the identities program specializes the §2 trace identity at $(x,y,T,S)=(a,-cs,F,-cE)$ on the full coefficient line of Proposition 5.2. It checks the signed norm $n$, the discriminant $D(k)$, the linear remainder, the residue $-2es^3$ modulo $a^2$ and equality with the quadratic matched independently to $D(k)$ in §7. The program also checks the earlier specialization at $(x,y)=(na,1)$ with norm value $-es^3$. In §6 it verifies the cubic discriminant by expansion and by specializing the cube calculation at $(X,Y)=(a,a+1)$. Its local trace residual coefficients L and J are $H_1,H_0$ in the draft, and in the consecutive calculation r is $\kappa=\mathrm N(z)$ and S is $\Sigma=2a+1$. See the [notation guide](../Draft/weighted-notation.md).

The structural program works over the integers, rational function fields, cubic fields and finite fields. In the three proper orders it checks the exponents of the two units in the ambient fundamental basis from Thomas's Theorem (3.10). It evaluates the joint-order generator at the specified roots modulo 19, 17, 29 and 43, and compares the least common multiple of the residue orders with the exponent determinant. These computations use exact arithmetic and require no unit-group search or GRH assumption.

For $e=1$, the identities program verifies the factorization of $\mathrm N(1-Xz)-1$ and the differences from the odd squares used for $\kappa\le-2$, $\kappa\ge2$ and $\kappa=\pm1$. For $e=-1$, a square comparison and two congruences leave the norm values $-1,1$. The runner's earlier finite enumerations give independent checks on the overlapping ranges. The extreme-family check verifies symbolic formulas only.

## Small weights and twists

Run [verify-weighted-twists.py](verify-weighted-twists.py) from the repository root with Python 3.10 or later and assertions enabled. The script uses only the standard library. Use `python.exe -X utf8 -B ./scripts/verify-weighted-twists.py` if the interpreter is on PATH. To select the configured interpreter, use the commands below.

```powershell
$tools = Get-Content tools.local.json -Raw | ConvertFrom-Json
& $tools.python -X utf8 -B ./scripts/verify-weighted-twists.py
```

The program prints the interpreter version and SHA-256 hashes of its inputs and itself. Both verification programs find the data by the label of the enclosing table. For Proposition 3.3, it takes the repeated fields from Hoshi's Theorem 1.4 and the four sporadic polynomials from Lee and Louboutin's Theorem 1. It imposes the index divisibility in (2.1) in the direction forced by inclusion, then compares the surviving parameters and traces with the eleven rows in the proof. In the integral power basis, it checks the characteristic polynomial, the inverse, the additive index, membership of both other conjugates in the generated order, and the squared exponent length. The maxima are $h=3$ and $\nu^2=97$. At $(x,y)=(1,2)$ the corresponding norms are $-14353$ and $-7573$. Completeness uses the cited classifications and conjugacy, so no search over exponents is needed.

For Theorem 1.2, the Python program compares the seven consecutive classes with the pairs it reconstructs in the twist orders. The Magma runner reads each manuscript row once and separately compares $(a,e,\kappa,T_u,b_u,\mathfrak f_K,J)$ and $(a,e,\kappa,\mathfrak f_K,z_0,z_1,z_2)$ with the structural program's output. Both comparisons retain the norm sign $e$.

For Proposition 7.3, the norm divisibilities give $s\le28$ and eleven possible coefficient lines. The program checks the rational square approximation, the distance bound $\delta$ and the single inequality at the printed cutoff $B$ in each row. After division by $B^2$, the inequality holds throughout $|k|\ge B$, where Lemma 7.2 excludes squares. The program tests all 13,587 remaining integers by integer square root and irreducibility, and compares the square residue tests with the list in the proof.

For Theorem 7.4 the program reduces powers in $\mathbb Z[X]/(F_{h-1}(X,1))$ and computes the characteristic coefficients and signed norms by multiplication matrices. It checks the recovered units, seven consecutive classes, eleven further classes with $x>1$, counts and sharp bounds. The 28 entries with $x=1$ exhaust Komatsu's upper bounds in the table of unit differences. For each of the 46 underlying classes it tests every parameter in Hoshi's field list for divisibility by $h^2+h+7$ of the square root of the order discriminant. The single additional candidate, $(h,j)=(4,513)$, agrees with the two explicit presentations at $(x,y)=(2,3)$. This gives 47 classes counted at specified parameters.

For Theorem 7.6, the program reads the four maps from $(X,Y)$ to $(U,V)$, recovers their inverses from the determinants, and checks the homogeneous cubic identities in both directions at four distinct slopes. It includes the seeds with $XY(X+Y)=0$ and both signs for every seed. From the three defining roots and the four sporadic witnesses it computes the counts for each root, its inverse and the range $r>3$, and compares the combined counts with the sentence in the proof. It compares the small and remaining classes with the solution tables and enumerates the bounded coordinates independently. The 34 classes include 26 in the first list and eight further classes. The checks also cover both examples at $s=61$ and the union of 55 classes, including 28 requiring two exponents.

For Corollary 3.4, the program compares the three-term gcd of Lee and Louboutin's Theorem 2 with $\gcd(j,H)$. Independently, it computes $\iota(\mathbb Z[z])$ from the integral lattices generated by $1,z,z^2$ and by $1,z,z^2,\sigma z,z\sigma z,z^2\sigma z$. The latter span is the conjugate-generated ring because $\sigma^2 z=T-z-\sigma z$ and $\sigma z$ satisfies a monic quadratic over $\mathbb Z[z]$. The program checks the affine index on the 55 normalized classes and the gcd in §5 on their weighted pairs. It also tests 1,296 signed scalings and translations of cubic integers without restricting the norm. These finite tests supplement the general proof, which applies at every prime.

In the table of affine orders, 34 of the 55 classes have stable twist order and eight have stable affine order. The Shanks family and its inverses have $c_\alpha=1$, which excludes $0<x<|y|$. For the four sporadic types and their inverses, testing both signs of every divisor of $c_\alpha$ and all $0<x<|y|$ gives 144 inputs and the same eight classes. The program also checks the change of index on interchanging the coordinates and the generator at $|y|=61$.

The last checks concern the separate table for $1\le r\le3$ and $2\le |n|\le6$. Inertness of two excludes the even norms in this range. For absolute norms three and five the program enumerates every admissible line in the two traces, proves a cutoff by comparison of squares, tests any isolated zero of the linear residual, and checks discriminant divisibility and all surviving twists. The final two lines report seven and twelve classes, respectively.

Completeness of the first two lists uses the consecutive theorem, Thomas's basis in the equation order, Komatsu's Theorem 5.1, Hoshi's Theorems 1.4 and 1.5, and Lee and Louboutin's Theorem 1. The data from the published classifications are inputs to the calculation. The proofs of the uniform estimates, including the use of Lettl, Pethő and Voutier and of Bugeaud and Győry in Corollary 3.2, are in the manuscript. Checking the logarithmic estimate on the entries in the small-coordinate and small-gap list only tests those witnesses. The programs require no search bound on the exponents, class group computation or GRH assumption.

## Historical programs

The following unchanged programs remain available for reproducing the longer version. They are not run by the current default runner and do not describe the active manuscript's scope:

| Program | Historical scope |
| --- | --- |
| [verify-weighted-classifications.m](verify-weighted-classifications.m) | Complete first-weight 2, 3 and 4 catalogues, consecutive cases, and gaps 2 through 8. |
| [verify-weighted-invariant.m](verify-weighted-invariant.m) | Twenty rows for orders stable under conjugation, reconstructed from published classifications, including ambient unit indices. |
| [verify-weighted-gras.m](verify-weighted-gras.m) | Twelve unit-sum selections, eight trace selections, and exceptional Shanks unit indices. |
| [verify-weighted-saturation.m](verify-weighted-saturation.m) | Residual enumeration through first weight 100, seven proper rows, exponent lattices, conductor-37 and conductor-117 certificates, and the fourteen extreme-family tail checks. |

The local `build/weighted-revision-2026-11-14/original/scripts/` record holds the earlier runner and its coverage documentation. These programs may be invoked individually with the native Magma options above. Attribute their outputs to the historical claims they check.
