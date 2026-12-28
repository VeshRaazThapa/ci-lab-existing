from trail_api.route_planner import loop_length, shortest_loop


def test_a_square():
    assert shortest_loop([(0, 0), (1, 1), (1, 0), (0, 1)]) == 4.0


def test_too_few_points_for_a_loop():
    assert shortest_loop([]) == shortest_loop([(3, 4)]) == 0.0


def test_there_and_back():
    assert shortest_loop([(0, 0), (3, 4)]) == loop_length([(0, 0), (3, 4)]) == 10.0
