"""The shortest loop that visits every waypoint once (exact, Held-Karp)."""

import math

Point = tuple[float, float]
MAX_WAYPOINTS = 19


def loop_length(points: list[Point]) -> float:
    return sum(math.dist(a, b) for a, b in zip(points, points[1:] + points[:1], strict=True))


def shortest_loop(points: list[Point]) -> float:
    if len(points) > MAX_WAYPOINTS:
        raise ValueError(f"at most {MAX_WAYPOINTS} waypoints")
    if len(points) < 2:
        return 0.0
    distance = [[math.dist(a, b) for b in points] for a in points]
    others = len(points) - 1
    best = [[math.inf] * others for _ in range(1 << others)]
    for first in range(others):
        best[1 << first][first] = distance[0][first + 1]
    for visited in range(1 << others):
        row = best[visited]
        for last in range(others):
            if row[last] == math.inf:
                continue
            for following in range(others):
                bit = 1 << following
                if visited & bit:
                    continue
                cost = row[last] + distance[last + 1][following + 1]
                best[visited | bit][following] = min(best[visited | bit][following], cost)
    return min(best[-1][last] + distance[last + 1][0] for last in range(others))


def greedy_loop(points: list[Point]) -> list[Point]:
    """Nearest neighbour first: quick, and never shorter than the exact answer."""
    left = list(points[1:])
    route = [points[0]]
    while left:
        nearest = min(left, key=lambda point: math.dist(route[-1], point))
        left.remove(nearest)
        route.append(nearest)
    return route
