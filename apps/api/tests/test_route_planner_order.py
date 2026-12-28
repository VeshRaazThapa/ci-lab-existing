import random

import pytest

from tests.waypoints import waypoints
from trail_api.route_planner import shortest_loop


@pytest.mark.parametrize("seed", range(16))
def test_the_order_of_the_waypoints_does_not_matter(seed):
    points = waypoints(100 + seed)
    shuffled = random.Random(seed).sample(points, len(points))
    assert shortest_loop(shuffled) == pytest.approx(shortest_loop(points))
