"""Exact checks for orders stable under conjugation, small weights and both norm-one lists.

Run with Python 3.10 or later. See weighted-verification.md for the theorem
inputs, including the classifications encoded below.
"""

from collections import Counter, defaultdict
from fractions import Fraction
from hashlib import sha256
from itertools import combinations, product
from math import gcd, isqrt, lcm
from pathlib import Path
import re
import sys

if not __debug__:
    raise RuntimeError("Run without -O. The checks use assertions.")

# Komatsu, Theorem 5.1. Columns correspond to positive differences > 1.
DIFFERENCES = (2, 3, 4, 5, 7, 19, 22)
KOMATSU = {7: (6, 4, 2, 2, 0, 2, 2), 9: (2, 2, 0, 0, 0, 0, 0),
           13: (2, 0, 0, 2, 2, 0, 0)}
# Hoshi, Theorem 1.4, with h one greater than his parameter.
PARAMETERS = {7: (0, 6, 13, 1260), 9: (1, 4, 55), 13: (2, 67),
              19: (3, 2390), 37: (5,)}

# Hoshi, Theorem 1.5 and Table 1, value +1, excluding XY(X+Y)=0.
THUE = {-1: [(-1, -1), (-1, 2), (2, -1), (5, 4), (4, -9), (-9, 5)],
        0: [(2, 1), (1, -3), (-3, 2)], 2: [(-7, -2), (-2, 9), (9, -7)]}
# Lee and Louboutin, Theorem 1. The four sporadic trace pairs.
SPORADIC = {(6, 5), (9, 6), (3, -4), (20, -9)}


def table(tex, label):
    """Read the array or tabular inside the uniquely labelled table."""
    marker = r"\label{" + label + "}"
    blocks = [block for block in re.findall(r"\\begin\{table\}(.*?)\\end\{table\}", tex, re.S)
              if marker in block]
    assert len(blocks) == 1 and tex.count(marker) == 1, label
    grids = list(re.finditer(r"\\begin\{(array|tabular)\}(.*?)\\end\{\1\}", blocks[0], re.S))
    assert len(grids) == 1, label
    body = grids[0].group(2)
    lines = re.sub(r"[ \t$]", "", body).splitlines()
    return [line.split(r"\\", 1)[0].split("&") for line in lines if "&" in line]


def numbers(cell):
    return tuple(map(int, cell.split(",")))


def disc(E, F, c):
    """Discriminant of X^3 + E X^2 + F X - c."""
    return E*E*F*F - 4*F**3 + 4*c*E**3 - 18*c*E*F - 27*c*c


def lines(tex):
    # The divisibilities give s <= 3^3+1 in both nonconsecutive ranges.
    pending = {(a, s, n, e) for s in range(4, 29) for a in range(2, s-1)
               for n, e in product((-1, 1), repeat=2)
               if min(a, s-a) <= 3 and gcd(a, s) == 1
               and (n*a**3-1) % s == (e*s**3-1) % a == 0}
    assert len(pending) == 11
    pairs = set()
    tested = 0
    for row in table(tex, "tab:small-weights")[1:]:
        a, s, n, e, E0, F0 = map(int, row[:6])
        pending.remove((a, s, n, e))
        c, A = n*e, a*s
        assert 0 <= E0 < a and s**3-a*s*s*E0+a*a*s*F0+c*a**3 == e

        def D(k):
            return disc(E0+a*k, F0+s*k, c)

        # Interpolate the quartic and match its three leading coefficients.
        d3 = Fraction(D(2)-D(-2)-2*(D(1)-D(-1)), 12)
        d2 = Fraction(D(1)+D(-1)-2*D(0), 2)-A*A
        L = d3/(2*A)
        C = (d2-L*L)/(2*A)
        R0 = D(0)-C*C
        R1 = D(1)-(A+L+C)**2-R0
        assert all(D(i) == (A*i*i+L*i+C)**2+R1*i+R0 for i in range(-2, 3))
        q = lcm(L.denominator, C.denominator)
        g = gcd(q, int(q*L))
        residue = int(q*C) % g
        delta = Fraction(min(residue, g-residue), q)
        assert delta == Fraction(row[6]) > 0
        B = int(row[7])
        assert B > 0
        linear_coefficient = 2*delta*abs(L) + abs(R1)
        constant_term = 2*delta*abs(C) + delta**2 + abs(R0)
        assert 2*delta*A*B**2 > linear_coefficient*B + constant_term

        domain = range(1-B, B)
        tested += len(domain)
        hits = []
        for k in domain:
            E, F, d = E0+a*k, F0+s*k, D(k)
            if d > 0 and isqrt(d)**2 == d and (1+E+F-c)*(-1+E-F-c):
                hits.append(k)
                pairs.add((a, s, n, e, E, F, isqrt(d)))
        assert tuple(hits) == (() if row[8] == r"\varnothing" else numbers(row[8]))
        remaining = list(domain)
        for m in (8, 9, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53):
            squares = {i*i % m for i in range(m)}
            remaining = [k for k in remaining if D(k) % m in squares]
        assert remaining == hits
        print((a, s, n, e), "abs(k) <", B, "gives", hits)
    assert not pending and tested == 13587 and len(pairs) == 11
    print("Both tests agree on all", tested, "inputs. All eleven tail bounds hold.")
    return pairs


ONE, X = (1, 0, 0), (0, 1, 0)


def combine(a, u, b, v):
    return tuple(a*i+b*j for i, j in zip(u, v))


def scale(a, u):
    return tuple(a*i for i in u)


def mul(h, u, v):
    """Multiply in Z[X]/(F_{h-1}(X,1)) in the power basis."""
    z = [0]*5
    for i, a in enumerate(u):
        for j, b in enumerate(v):
            z[i+j] += a*b
    for i in (4, 3):
        z[i-1] += (h-1)*z[i]
        z[i-2] += (h+2)*z[i]
        z[i-3] += z[i]
    return tuple(z[:3])


def char(h, u):
    """Trace, second coefficient and norm from the multiplication matrix."""
    v = mul(h, X, u)
    (a, b, c), (d, e, f), (g, i, j) = u, v, mul(h, X, v)
    return (a+e+j, a*e+a*j+e*j-b*d-c*g-f*i,
            a*(e*j-f*i)-b*(d*j-f*g)+c*(d*i-e*g))


def inverse(h, u):
    T, S, n = char(h, u)
    assert abs(n) == 1
    v = combine(n, combine(1, mul(h, u, u), -T, u), n*S, ONE)
    assert mul(h, u, v) == ONE
    return v


def power(h, u, k):
    if k < 0:
        u = inverse(h, u)
    v = ONE
    for _ in range(abs(k)):
        v = mul(h, v, u)
    return v


def coordinates(cell):
    points = [(int(a), int(b)) for a, b in re.findall(r"\((-?\d+),(-?\d+)\)", cell)]
    assert ",".join(f"({a},{b})" for a, b in points) == cell
    return points


def twists(tex):
    nonconsecutive = lines(tex)
    rows = table(tex, "tab:consecutive")[1:]
    assert len(rows) == 7 and all(len(row) == 8 for row in rows)
    consecutive = {tuple(map(int, row[:7])) for row in rows}
    assert len(consecutive) == len(rows)
    assert Counter(row[0] for row in consecutive) == {2: 4, 4: 2, 13: 1}
    seen_consecutive, seen_other = set(), set()
    boundary = Counter()
    presentations, discriminants = defaultdict(set), defaultdict(set)
    counts, gaps, maxima = Counter(), Counter(), [0, 0, 0]
    rows = table(tex, "tab:twists")[1:]
    assert len(rows) == 27
    for row in rows:
        h, p, q, T, S, j = map(int, row[:6])
        f, = (f for f, hs in PARAMETERS.items() if h in hs)
        assert h >= 0 and (p, q) != (0, 0)
        mu = combine(-1, ONE, -1, inverse(h, X))
        alpha = mul(h, power(h, X, p), power(h, mu, q))
        assert char(h, alpha) == (T, S, 1)
        assert disc(-T, S, 1) == j*j and j > 0
        assert (S-T)*(T+S+2) != 0  # No root at 1 or -1.
        if (h, p, q) == (1, -3, 1):
            assert alpha == (-49, -6, 17)
        discriminants[f].add(j)
        assert len(row) == 8 and any(row[6:])
        for n, cell in zip((1, -1), row[6:]):
            for x, y in coordinates(cell):
                s, c = abs(y), (-1 if y > 0 else 1)
                r, mixed = min(x, s-x), bool(p*q*(p-q))
                assert 1 <= r <= 3 and x < s
                beta = combine(x, ONE, -y, alpha)
                assert char(h, beta)[2] == n == x**3-T*x*x*y+S*x*y*y-y**3
                key = (x, y, T, S, j, f)
                assert h not in presentations[key]
                presentations[key].add(h)
                counts[r, mixed] += 1
                gaps[s-x, mixed] += 1
                maxima = list(map(max, maxima, (h, max(abs(p), abs(q), abs(p-q)), s)))
                assert s <= max(22, 1+r**3)
                # Round the square root up to check the logarithmic estimate on this list.
                assert max(2, h+1)**(1+isqrt(p*p-p*q+q*q-1)) <= (2*s)**14
                u = inverse(h, beta)
                v = scale(c, mul(h, alpha, u))
                assert combine(x, u, s, v) == ONE and char(h, v)[2] == c*n
                t = mul(h, u, inverse(h, v))
                assert char(h, t) == (c*S, T, c)
                if x == 1:
                    w = scale(-c, inverse(h, alpha))
                    assert w == scale(-1, t) and combine(1, w, -s, ONE) == scale(-1, inverse(h, v))
                    assert char(h, w)[2] == -c and char(h, combine(1, w, -s, ONE))[2] == -c*n
                    boundary[f, s] += 1
                elif s == x+1:
                    trace, b, norm = char(h, u)
                    assert norm == n == -1 and j % f == 0
                    rz = char(h, combine(1, u, 1, v))[2]
                    seen_consecutive.add((x, c*n, rz, trace, b, f, j//f))
                else:
                    seen_other.add((x, s, n, c*n, -c*S, T, j))
    assert seen_consecutive == consecutive and seen_other == nonconsecutive
    assert boundary == Counter({(f, s): n for f, ns in KOMATSU.items()
                                for s, n in zip(DIFFERENCES, ns) if n})
    assert len({(x, y, T, S) for x, y, T, S, j, f in presentations}) == len(presentations) == 46
    for (*_, j, f), hs in presentations.items():
        assert min(hs)**2+min(hs)+7 == f
        assert hs == {h for h in PARAMETERS[f] if j % (h*h+h+7) == 0}
    assert [(k, hs) for k, hs in presentations.items() if len(hs) > 1] == [
        ((2, 3, 30, 21, 513, 9), {1, 4})]

    # Komatsu supplies the upper bounds. Hoshi's field list bounds the parameter test.
    kom = table(tex, "tab:difference-bounds")
    assert tuple(map(int, kom[0][1:])) == DIFFERENCES
    assert [tuple(map(int, row)) for row in kom[1:]] == [(f, *ns) for f, ns in KOMATSU.items()]
    candidates = [(f, h, j) for f, hs in PARAMETERS.items() for h in hs[1:]
                  for j in sorted(discriminants[f]) if j % (h*h+h+7) == 0]
    assert candidates == [(9, 4, 513)]
    for f in PARAMETERS:
        print(f"Conductor {f}: j = {sorted(discriminants[f])}")
    print("Additional (conductor, h, j) allowed by divisibility:", candidates)

    def split(counter):
        return [(counter[i, False], counter[i, True]) for i in (1, 2, 3)]

    assert split(counts) == [(18, 18), (4, 3), (1, 3)]
    assert split(gaps) == [(11, 7), (5, 2), (0, 2)]
    assert maxima == [5, 8, 22]
    print("46 weighted classes, including 28 with x = 1. Only (2,3) gains a parameter.")
    print("Single powers and other twists by r:", split(counts), "and by gap:", split(gaps))
    print("Sharp bounds for h, the exponents and s:", maxima)
    print("All 47 entries and the unit-difference bounds agree.")


def norm(t, u, x, y):
    return x**3-t*x*x*y+u*x*y*y-y**3


def monomial(h, p, q):
    mu = combine(-1, ONE, -1, inverse(h, X))
    return mul(h, power(h, X, p), power(h, mu, q))


def invariant_twists(tex):
    """Proposition 3.3. Classifications give candidates, the rows give witnesses."""
    def d(h):
        return h*h+h+7

    # Distinct parameters in a single repeated field, in the order forced
    # by Z[alpha] contained in A_h. The singleton contributes nothing.
    expected = {(h, b-1, -b-2) for block in PARAMETERS.values()
                for h, b in product(block, repeat=2) if h != b and d(b) % d(h) == 0}
    assert len(expected) == 7
    for T, S in SPORADIC:
        j = isqrt(disc(-T, S, 1))
        assert j*j == disc(-T, S, 1)
        expected.update((h, T, S) for h in range(isqrt(j)+1) if j % d(h) == 0)
    assert len(expected) == 11
    assert len({(h, min(T, S), max(T, S)) for h, T, S in expected}) == 11

    rows = [tuple(map(int, row)) for row in table(tex, "tab:invariant-twists")[1:]]
    for i, (h, T, S, p, q, length) in enumerate(rows):
        expected.remove((h, T, S))
        assert length == p*p-p*q+q*q > 1
        u = monomial(h, p, q)
        assert char(h, u) == (T, S, 1)
        assert char(h, inverse(h, u)) == (S, T, 1)
        # Index from the last two coordinates of u and u^2 in the power basis.
        v = mul(h, u, u)
        index = abs(u[1]*v[2]-u[2]*v[1])
        assert index > 0 and (index*d(h))**2 == disc(-T, S, 1)
        assert ((T, S) in SPORADIC) == (i >= 7) == (index == 1)
        for a, b in [(-q, p-q), (q-p, -p)]:
            w = monomial(h, a, b)
            assert w != u and char(h, w) == (T, S, 1)
            assert a*a-a*b+b*b == length
            # Cramer's rule tests membership of each conjugate in Z[u].
            assert (w[1]*v[2]-w[2]*v[1]) % index == 0
            assert (u[1]*w[2]-u[2]*w[1]) % index == 0
        n = char(h, combine(1, ONE, -2, u))[2]
        assert n == norm(T, S, 1, 2)
        if h == 3:
            assert (p, q, n) == (1, -5, -14353)
        if length == 97:
            assert (h, p, q, n, u) == (0, -8, 3, -7573, (1233, -305, -549))
        print((h, T, S, p, q, length), "index", index, "N(1-2 alpha)", n)
    assert not expected
    assert max(row[0] for row in rows) == 3 and max(row[-1] for row in rows) == 97
    print("Checked all eleven twists whose orders are stable under conjugation. Sharp maxima: h = 3 and nu^2 = 97.")


def linear(cell, variables):
    """Read a homogeneous linear form in the specified pair of variables."""
    x, y = variables
    terms = re.fullmatch(rf"([+-]?\d*{x})?([+-]?\d*{y})?", cell)
    assert terms and cell

    def coefficient(term):
        if term is None:
            return 0
        return int(term[:-1]) if term[:-1].lstrip("+-") else (-1 if term[0] == "-" else 1)

    return tuple(map(coefficient, terms.groups()))


def substitutions(tex):
    """Return maps from solutions of F_m to coordinates for N(x-y*alpha)."""
    listed = table(tex, "tab:thue-list")[1:]
    assert len(listed) == 3
    assert {int(m): coordinates(pts.replace(",\\(", ",(")) for m, pts in listed} == THUE
    forms = {(m, -m-3): (m, 1, 0, 0, 1) for m in THUE}
    rows = table(tex, "tab:sporadic-forms")
    # Earlier drafts label the trace and inverse trace A and B.
    assert rows[0] in (["T", "S", "m", "U", "V"], ["A", "B", "m", "U", "V"])
    for t, u, m, Uf, Vf in rows[1:]:
        t, u, m = map(int, (t, u, m))
        assert (t, u) in SPORADIC and (t, u) not in forms
        (e, f), (g, j) = linear(Uf, "XY"), linear(Vf, "XY")
        det = e*j-f*g
        assert abs(det) == 1
        a, b, c, d = j//det, -f//det, -g//det, e//det
        assert (a*e+b*g, a*f+b*j, c*e+d*g, c*f+d*j) == (1, 0, 0, 1)
        # Four slopes determine a homogeneous binary cubic. Check both directions.
        for w in range(4):
            assert norm(t, u, e*w+f, -(g*w+j)) == norm(m, -m-3, w, 1)
            assert norm(t, u, w, -1) == norm(m, -m-3, a*w+b, c*w+d)
        forms[t, u] = m, e, f, -g, -j
    assert len(forms) == 7
    return forms


def invariant(tex):
    forms = substitutions(tex)
    actual, small, extra = set(), set(), set()
    mixed = mixed_extra = 0
    # Count both orientations for each of the three defining roots and four sporadic units.
    witnesses = [(m, -m-3, m+1, 1, 0) for m in THUE]
    for row in table(tex, "tab:invariant-twists")[-4:]:
        h, t, u, p, q, _ = map(int, row)
        assert (t, u) in SPORADIC
        witnesses.append((t, u, h, p, q))
    count_by_trace = {}
    for t, u, h, p, q in witnesses:
        m, a, b, c, d = forms.pop((t, u))
        assert h >= 0 and disc(-t, u, 1) == (h*h+h+7)**2
        large = 0
        orientation_counts = []
        for reciprocal in (False, True):
            T, S, P, Q = (u, t, -p, -q) if reciprocal else (t, u, p, q)
            alpha = monomial(h, P, Q)
            assert char(h, alpha) == (T, S, 1)
            points = set()
            for i, j in THUE[m]+[(1, 0), (0, -1), (-1, 1)]:
                assert norm(m, -m-3, i, j) == 1
                for sign in (1, -1):
                    x, y = sign*(a*i+b*j), sign*(c*i+d*j)
                    if reciprocal:
                        x, y = y, x
                    if not 0 < x < abs(y):
                        continue
                    points.add((x, y))
                    n = norm(T, S, x, y)
                    assert n == (-sign if reciprocal else sign)
                    assert char(h, combine(x, ONE, -y, alpha))[2] == n
                    key = h, T, S, x, y, n
                    assert key not in actual
                    actual.add(key)
                    mixed += bool(P*Q*(P-Q))
                    if min(x, abs(y)-x) > 3:
                        extra.add(key)
                        large += 1
                        mixed_extra += bool(P*Q*(P-Q))
            orientation_counts.append(len(points))
            # Independent enumeration on the now bounded coordinate range.
            assert points == {(x, y) for y in range(-61, 62) for x in range(1, abs(y))
                              if abs(norm(T, S, x, y)) == 1}
        count_by_trace[t] = (*orientation_counts, large)
    assert not forms
    printed = re.search(r"\$([\d,]+)\$ normalized classes for representative traces "
                        r"\$([-\d,]+)\$", tex)
    assert printed, "Missing per-trace class counts"
    assert tuple(count_by_trace) == numbers(printed[2])
    assert tuple(k+l for k, l, _ in count_by_trace.values()) == numbers(printed[1])
    assert tuple(large for _, _, large in count_by_trace.values()) == (2, 0, 0, 2, 0, 2, 2)
    print("Counts by trace (twist, inverse, r > 3):", count_by_trace)
    for row in table(tex, "tab:twists")[1:]:
        h, p, q, t, u, j = map(int, row[:6])
        if j == h*h+h+7:
            for n, cell in zip((1, -1), row[6:]):
                small.update((h, t, u, x, y, n) for x, y in coordinates(cell))
    assert actual-extra == small and len(small) == 26
    remaining = extra.copy()
    for row in table(tex, "tab:invariant")[1:]:
        p, q, t, u = map(int, row[:4])
        assert char(0, monomial(0, p, q)) == (t, u, 1)
        for n, cell in zip((1, -1), row[4:]):
            for x, y in coordinates(cell):
                remaining.remove((0, t, u, x, y, n))
    assert not remaining and (len(extra), mixed, mixed_extra) == (8, 13, 4)
    assert Counter(key[0] for key in actual) == {0: 24, 1: 7, 3: 3}
    assert max(abs(key[4]) for key in actual) == 61
    assert monomial(0, 1, -3) == (-3, -4, 5)
    z = monomial(2, -2, 1)
    assert char(2, z) == (35, -12, 1) and char(2, combine(1, ONE, 6, z))[2] == -5
    print("All 34 classes with orders stable under conjugation agree, including 26 shared and 8 additional classes.")
    print("Union: 55 classes, 28 requiring two exponents. Both examples at 61 verified.")


def power_coordinates(h, a, z):
    """Write z in the basis 1, a, a^2, allowing rational coefficients."""
    b = mul(h, a, a)
    det = a[1]*b[2]-a[2]*b[1]
    B = Fraction(z[1]*b[2]-z[2]*b[1], det)
    C = Fraction(a[1]*z[2]-a[2]*z[1], det)
    return z[0]-B*a[0]-C*b[0], B, C


def order_indices(t, s, n):
    """Square root of the power-order discriminant and index after adjoining conjugates."""
    D = disc(-t, s, n)
    j = isqrt(D)
    assert j > 0 and j*j == D
    # The three terms of Lee and Louboutin, Theorem 2, in our signs.
    delta = gcd(j, t*t-3*s, s*s-3*t*n)
    assert delta == gcd(j, t*t-3*s)
    return j, j//delta


def lattice_index(h, z, sz):
    """Compute [Z[z, sigma z]:Z[z]] from integral spanning sets in A_h."""
    z2 = mul(h, z, z)
    # sz satisfies X^2-(T-z)X+S-z*(T-z) over Z[z]. Thus the five elements
    # below, together with 1, span the ring. Project away the constant term.
    cols = (z, z2, sz, mul(h, z, sz), mul(h, z2, sz))

    def det(u, v):
        return u[1]*v[2]-u[2]*v[1]

    k = gcd(*(det(u, v) for u, v in combinations(cols, 2)))
    j = abs(det(z, z2))
    assert k > 0 and j > 0 and j % k == 0
    return j//k


def weighted_indices(h, a, sa, x, y, joint, affine):
    """Check the weighted identity using the actual units in the field."""
    def pair(z):
        u = inverse(h, combine(x, ONE, -y, z))
        v = scale(-1 if y > 0 else 1, mul(h, z, u))
        assert combine(x, u, abs(y), v) == ONE
        return u, v, mul(h, u, inverse(h, v))

    u, v, t = pair(a)
    su, sv, st = pair(sa)
    du, dv = lattice_index(h, u, su), lattice_index(h, v, sv)
    assert du == affine and lattice_index(h, t, st) == joint
    assert gcd(du, dv) == joint and abs(y) % (du//joint) == x % (dv//joint) == 0


def affine_entry(h, p, q, x, y):
    a, sa = monomial(h, p, q), monomial(h, -q, p-q)
    T, S, N = char(h, a)
    assert N == 1 and y != 0
    j, index = order_indices(T, S, N)
    a2 = mul(h, a, a)
    assert j == abs(a[1]*a2[2]-a[2]*a2[1])*(h*h+h+7)
    coeff = power_coordinates(h, a, sa)
    C = coeff[2]
    assert abs(C)*j == T*T-3*S and C.denominator == index == lattice_index(h, a, sa)
    stable = all(z.denominator == 1 for z in coeff)
    assert stable == (index == 1)

    b, sb = combine(x, ONE, -y, a), combine(x, ONE, -y, sa)
    t, s, n = char(h, b)
    assert (t, s, n) == (3*x-y*T, 3*x*x-2*x*y*T+y*y*S, norm(T, S, x, y))
    root, affine_index = order_indices(t, s, n)
    assert root == abs(y)**3*j
    den = lcm(*(z.denominator for z in power_coordinates(h, b, sb)))
    assert den == affine_index == lattice_index(h, b, sb)
    assert affine_index == index*abs(y)//gcd(abs(y), abs(C.numerator))
    if x > 0 and abs(n) == 1:
        weighted_indices(h, a, sa, x, y, index, affine_index)
    if stable:
        assert affine_index == den == abs(y)//gcd(abs(y), int(C))
    else:
        assert affine_index != 1
    return (T, S, j), stable, affine_index, (t, s, n)


def affine_stability(tex):
    """Check the normalized list by power bases and separately by the scaling bound."""
    rows = table(tex, "tab:twists")[1:]
    rows += [["0", *r[:4], "7", *r[4:]] for r in table(tex, "tab:invariant")[1:]]
    seen, hits = set(), set()
    stable_count = 0
    for row in rows:
        h, p, q, T, S, j = map(int, row[:6])
        for sign, cell in zip((1, -1), row[6:]):
            for x, y in coordinates(cell):
                key = h, T, S, x, y
                assert 0 < x < abs(y) and key not in seen
                seen.add(key)
                data, stable, index, (t, s, n) = affine_entry(h, p, q, x, y)
                assert data == (T, S, j) and n == sign
                assert stable == (j == h*h+h+7)
                stable_count += stable
                if index == 1:
                    assert stable and (n != 1 or s == -t-3)
                    hits.add((*key, n, t))
    assert (len(seen), stable_count, len(hits)) == (55, 34, 8)
    listed = [tuple(map(int, row)) for row in table(tex, "tab:affine-stability")[1:]]
    assert len(listed) == 4
    assert hits == {(h, T, S, x+i, y, 1-2*i, m+3*i)
                    for h, T, S, x, y, m in listed for i in (0, 1)}

    # The Shanks family and its inverses give |C| = 1, impossible for 0 < x < |y|.
    # For each sporadic type and its inverse test both signs of every divisor of C.
    independent = set()
    scales = []
    cases = 0
    for row in table(tex, "tab:invariant-twists")[-4:]:
        h, t, s = map(int, row[:3])
        for T, S in ((t, s), (s, t)):
            j, index = order_indices(T, S, 1)
            c, remainder = divmod(T*T-3*S, j)
            assert index == 1 and remainder == 0
            scales.append(c)
            for d in range(1, c+1):
                if c % d:
                    continue
                for y in (d, -d):
                    for x in range(1, d):
                        cases += 1
                        n = norm(T, S, x, y)
                        if abs(n) == 1:
                            independent.add((h, T, S, x, y, n, 3*x-y*T))
    assert scales[::2] == [3, 7, 3, 61] and scales[1::2] == [1, 1, 1, 3]
    assert cases == 144 and independent == hits

    # Swapping coordinates and inverting the twist can change stability.
    first, swapped = affine_entry(0, -2, 0, 2, 3), affine_entry(0, 2, 0, 3, 2)
    assert (first[2], swapped[2]) == (1, 2) and first[3][2] == -swapped[3][2]
    assert combine(13, ONE, 61, monomial(0, 1, -3)) == monomial(0, -3, -11) == (-170, -244, 305)
    assert (-8)**2-(-8)*3+3**2 == 97 and 1260**2+1260+7 == 7*61**3
    print("Checked the affine indices and the weighted gcd in all 55 classes. The 144 normalized sporadic inputs "
          "give the same eight classes with stable affine order.")


def general_affine_samples():
    """Finite test of Corollary 3.4 on cyclic cubic integers of arbitrary norm."""
    cases = 0
    coverage = set()
    for h in (0, 1, 2):
        mu = monomial(h, 0, 1)
        mu2 = mul(h, mu, mu)
        for p, q in product(range(-2, 3), repeat=2):
            if p == q == 0:
                continue
            a = (1, p, q)
            sa = combine(1, ONE, 1, combine(p, mu, q, mu2))
            T, S, N = char(h, a)
            j, index = order_indices(T, S, N)
            c = (T*T-3*S)//gcd(j, T*T-3*S)
            assert index == lattice_index(h, a, sa)
            for x, y in product((-2, 0, 3), (-9, -4, -1, 1, 3, 6)):
                b, sb = combine(x, ONE, -y, a), combine(x, ONE, -y, sa)
                jb, db = order_indices(*char(h, b))
                assert jb == abs(y)**3*j and db == lattice_index(h, b, sb)
                assert db == index*abs(y)//gcd(abs(y), c)
                if index > 1 and abs(y) > 1 and abs(N) > 1:
                    coverage.add((db == index, y % 3 == 0))
                cases += 1
    assert cases == 1296 and (False, True) in coverage and (True, True) in coverage
    print(f"General affine formula: {cases} signed scalings and translations checked by integral lattices.")


def trace_line(x, y, n):
    """All irreducible positive square rows on a primitive nonzero norm line."""
    u, v = x**3, y**3
    assert 0 < x < abs(y) and gcd(x, y) == 1 and (u-v-n) % (x*y) == 0
    rhs = (u-v-n)//(x*y)
    t = (rhs*pow(x, -1, abs(y))) % abs(y)
    s = (x*t-rhs)//y
    assert norm(t, s, x, y) == n

    def delta(k):
        return disc(-t-y*k, s+x*k, 1)

    # Substitute T=t+yk in the integral quadratic of the trace lemma.
    w = (x*y)**3
    a, b, c = x**4*y*y, x*x*y*(n-3*u-v), (u-2*n)*(2*u-v)
    A, B, C = a*y*y, y*(2*a*t+b), a*t*t+b*t+c
    g = gcd(w, A, B, C)
    w, A, B, C = (z//g for z in (w, A, B, C))
    J = w*w*delta(0)-C*C
    L = w*w*delta(1)-(A+B+C)**2-J
    assert A > 0 and (L or J)
    assert all(w*w*delta(k) == (A*k*k+B*k+C)**2+L*k+J for k in range(5))

    b = abs(B)+abs(L)
    cutoff = (b+isqrt(b*b+4*A*(abs(C)+abs(J))))//(2*A)
    z = cutoff+1
    assert A*z*z > b*z+abs(C)+abs(J) and 2*A*z > b
    candidates = {-J//L} if L and J % L == 0 else set()
    # Extend residues to a full period at each step. Enumerate the surviving
    # progressions on the whole interval, even if the final period is short.
    period, residues = 1, [0]
    for m in (16, 9, 5, 7, 11, 13, 17, 19, 23, 29, 31):
        squares = {i*i % m for i in range(m)}
        ok = {i for i in range(m) if delta(i) % m in squares}
        residues = [k for i in residues for k in range(i, i+m*period, period) if k % m in ok]
        period *= m
        if period > 2*cutoff:
            break
    for i in residues:
        candidates.update(range(-cutoff+(i+cutoff) % period, cutoff+1, period))
    for k in candidates:
        T, S, d = t+y*k, s+x*k, delta(k)
        if d > 0 and isqrt(d)**2 == d and (T-S)*(T+S+2) != 0:
            assert norm(T, S, x, y) == n
            yield x, y, n, T, S, isqrt(d)


def small_norms(markdown):
    expected = {}
    for line in markdown.splitlines():
        if re.match(r"^\| \d", line):
            row = tuple(map(int, re.findall(r"-?\d+", line)))
            assert len(row) == (6 if "excluded" in line else 9)
            assert row[:6] not in expected
            expected[row[:6]] = row[6:]
    for h in (0, 1):
        assert (h*h+h+7) % 2
        assert all(norm(h-1, -h-2, z, 1) % 2 for z in (0, 1))
    for m, totals in [(3, (11, 7, 7, 2)), (5, (21, 13, 12, 1))]:
        lines = {(x, y, n) for s in range(2, 28+m) for x in range(1, s)
                 if min(x, s-x) <= 3 for y in (-s, s) for n in (-m, m)
                 if (x**3-y**3-n) % (x*y) == 0}
        rows = {row for line in lines for row in trace_line(*line)}
        classes = mixed = 0
        for row in rows:
            x, y, n, T, S, j = row
            witness = expected.pop(row)
            assert tuple(h for h in range(isqrt(j)+1) if j % (h*h+h+7) == 0) == witness[:1]
            if not witness:
                assert j == 5025
                continue
            h, p, q = witness
            alpha = monomial(h, p, q)
            assert char(h, alpha) == (T, S, 1)
            assert char(h, combine(x, ONE, -y, alpha))[2] == n
            classes += 1
            mixed += bool(p*q*(p-q))
        assert (len(lines), len(rows), classes, mixed) == totals
        print(f"Absolute norm {m}: {len(lines)} lines, {len(rows)} cubics, "
              f"{classes} classes, {mixed} requiring two exponents.")
    assert not expected


if __name__ == "__main__":
    script = Path(__file__).resolve()
    source = script.parents[1] / "Draft" / "weighted-unit-equations-and-doubly-twisted-thue-equations.tex"
    print(sys.executable, sys.version)
    supplement = script.with_name("weighted-small-norms.md")
    for path in (source, script, supplement):
        print(path.name, sha256(path.read_bytes()).hexdigest())
    tex = source.read_text(encoding="utf-8-sig")
    invariant_twists(tex)
    twists(tex)
    invariant(tex)
    affine_stability(tex)
    general_affine_samples()
    small_norms(supplement.read_text(encoding="utf-8"))
