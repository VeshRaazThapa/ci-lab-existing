"""CI runs each group of API tests in two halves (tests/conftest.py)."""

from tests.conftest import half_of


def test_seeds_alternate_between_the_halves():
    halves = [half_of(f"tests/test_slow.py::test_a[{seed}]", seed) for seed in range(4)]
    assert halves == [1, 2, 1, 2]


def test_tests_without_seeds_fall_in_both_halves():
    halves = {half_of(f"tests/test_quick.py::test_{name}", None) for name in "abcdefgh"}
    assert halves == {1, 2}
