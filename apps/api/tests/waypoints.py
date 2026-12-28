import random

from trail_api.route_planner import MAX_WAYPOINTS, Point


def waypoints(seed: int, count: int = MAX_WAYPOINTS) -> list[Point]:
    source = random.Random(seed)
    return [(source.uniform(0, 10), source.uniform(0, 10)) for _ in range(count)]
