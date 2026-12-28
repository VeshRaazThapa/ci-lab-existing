import pytest

from tests.waypoints import waypoints
from trail_api.route_planner import greedy_loop, loop_length, shortest_loop


@pytest.mark.parametrize("seed", range(32))
def test_never_longer_than_the_greedy_loop(seed):
    points = waypoints(seed)
    assert shortest_loop(points) <= loop_length(greedy_loop(points)) + 1e-9
