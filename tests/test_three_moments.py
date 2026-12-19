"""Reproduces the two stable self-consistent policies of the three-moment example."""
import os
import sys
import unittest
from fractions import Fraction as F

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "python"))
from three_moments import expected_value, gain, interior_roots  # noqa: E402

EXAMPLE = (F(38, 125), F(4, 25), F(1), F(1, 5))


def self_consistent(a):
    """All self-consistent stateless policies: interior zeros of gain plus admissible endpoints."""
    points = [r for r in interior_roots(a) if not isinstance(r, str)]
    if gain(a, F(0)) <= 0:
        points.append(F(0))
    if gain(a, F(1)) >= 0:
        points.append(F(1))
    return sorted(points)


def stable(a, p, eps=F(1, 1000)):
    """Stable under the dynamics dp/dt = gain(p): gain pushes nearby policies back to p."""
    if p == 1:
        return gain(a, 1 - eps) > 0
    if p == 0:
        return gain(a, eps) < 0
    return gain(a, p - eps) > 0 > gain(a, p + eps)


class ThreeMoments(unittest.TestCase):
    def test_self_consistent_policies(self):
        self.assertEqual(self_consistent(EXAMPLE), [F(2, 5), F(9, 10), F(1)])

    def test_two_stable_policies(self):
        stable_points = [p for p in self_consistent(EXAMPLE) if stable(EXAMPLE, p)]
        self.assertEqual(stable_points, [F(2, 5), F(1)])

    def test_values(self):
        self.assertEqual(expected_value(EXAMPLE, F(2, 5)), F(217, 625))
        self.assertEqual(expected_value(EXAMPLE, F(1)), F(38, 125))
        self.assertGreater(expected_value(EXAMPLE, F(2, 5)), expected_value(EXAMPLE, F(1)))

    def test_gain_at_one_is_a1_minus_a2(self):
        for a3 in (F(0), F(1), F(7, 3), F(100)):
            for a4 in (F(0), F(1, 5), F(1, 2)):
                a = (EXAMPLE[0], EXAMPLE[1], a3, a4)
                self.assertEqual(gain(a, F(1)), a[0] - a[1])


if __name__ == "__main__":
    unittest.main()
