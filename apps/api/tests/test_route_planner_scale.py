import pytest

from tests.waypoints import waypoints
from trail_api.route_planner import shortest_loop


@pytest.mark.parametrize("seed", range(16))
def test_a_map_in_other_units_gives_the_same_loop(seed):
    points = waypoints(200 + seed)
    in_miles = [(x * 0.621371, y * 0.621371) for x, y in points]
    assert shortest_loop(in_miles) == pytest.approx(shortest_loop(points) * 0.621371)
