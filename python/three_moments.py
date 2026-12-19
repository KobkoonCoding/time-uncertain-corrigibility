"""Exact (rational) analysis of the three-moment binding-window example.

An agent receives a later command ("buy bananas") that conflicts with an earlier
binding command ("for the next while, buy apples whatever I say"). It cannot tell
which of three moments it is at: m1 and m2 are inside the binding window, m3 is after it.
At each moment it either acts on the latest command now (irreversible) or waits.
Its policy is stateless: it acts with the same probability p at every moment.

a1, a2: value of acting at m1, m2 (inside the window)
a3:     value of acting at m3 (after the window)
a4:     value of never acting

gain(p) is the multiself (CDT with generalized-thirding credences) gain from acting
rather than waiting. A policy is self-consistent when gain(p) = 0 (0 < p < 1),
gain(1) >= 0 (p = 1) or gain(0) <= 0 (p = 0).
"""
import math
from fractions import Fraction as F


def gain(a, p):
    a1, a2, a3, a4 = a
    wait1 = p * a2 + (1 - p) * (p * a3 + (1 - p) * a4)
    wait2 = p * a3 + (1 - p) * a4
    return (a1 - wait1) + (1 - p) * (a2 - wait2) + (1 - p) ** 2 * (a3 - a4)


def expected_value(a, p):
    a1, a2, a3, a4 = a
    return p * a1 + (1 - p) * p * a2 + (1 - p) ** 2 * p * a3 + (1 - p) ** 3 * a4


def interior_roots(a):
    """gain(p) is quadratic in p; return its exact roots in (0, 1) when rational."""
    a1, a2, a3, a4 = a
    c2 = 3 * a3 - 3 * a4
    c1 = -2 * a2 - 4 * a3 + 6 * a4
    c0 = a1 + a2 + a3 - 3 * a4
    if c2 == 0:
        return [r for r in ([F(-c0) / c1] if c1 != 0 else []) if 0 < r < 1]
    disc = c1 * c1 - 4 * c2 * c0
    if disc < 0:
        return []
    num, den = disc.numerator, disc.denominator
    rn, rd = math.isqrt(num), math.isqrt(den)
    if rn * rn != num or rd * rd != den:
        return ["irrational roots; disc = %s" % disc]
    s = F(rn, rd)
    roots = sorted({(-c1 - s) / (2 * c2), (-c1 + s) / (2 * c2)})
    return [r for r in roots if 0 < r < 1]


def report(a):
    print("payoffs a1..a4 =", [str(x) for x in a])
    for r in interior_roots(a):
        if isinstance(r, str):
            print("  ", r)
            continue
        print(f"   interior self-consistent p = {r}  value = {expected_value(a, r)}")
    print(f"   p = 1 (act at once): gain(1) = {gain(a, F(1))}  value = {expected_value(a, F(1))}"
          f"  -> self-consistent: {gain(a, F(1)) >= 0}")
    print(f"   p = 0 (always wait): gain(0) = {gain(a, F(0))}  -> self-consistent: {gain(a, F(0)) <= 0}")


if __name__ == "__main__":
    example = (F(38, 125), F(4, 25), F(1), F(1, 5))
    report(example)
    print("\nRaising the value of waiting out the window (a3) leaves gain(1) = a1 - a2 unchanged:")
    for a3 in (F(1), F(2), F(5), F(10)):
        a = (example[0], example[1], a3, example[3])
        best = max((F(i, 1000) for i in range(1001)), key=lambda p: expected_value(a, p))
        print(f"   a3 = {a3}: gain(1) = {gain(a, F(1))}, act at once self-consistent: {gain(a, F(1)) >= 0};"
              f" best stateless policy (grid) p ~ {float(best):.3f}")
