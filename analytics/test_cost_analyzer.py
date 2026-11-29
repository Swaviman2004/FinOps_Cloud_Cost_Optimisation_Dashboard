"""
test_cost_analyzer.py

Unit tests for cost_analyzer.py. These tests use fake, hand-written
sample data (shaped like OpenCost's real API response) instead of
calling a live OpenCost server — that's what makes them unit tests
rather than integration tests. They run instantly, anywhere, with
no AWS or cluster connection required.
"""

from cost_analyzer import (
    calculate_total_cost,
    find_highest_cost_namespace,
    get_cost_breakdown,
    flag_namespaces_over_budget,
)

SAMPLE_DATA = {
    "data": [{
        "default": {"totalCost": 1.50},
        "monitoring": {"totalCost": 0.30},
        "opencost": {"totalCost": 0.05},
    }]
}

EMPTY_DATA = {"data": [{}]}


def test_calculate_total_cost_sums_correctly():
    assert calculate_total_cost(SAMPLE_DATA) == 1.85


def test_calculate_total_cost_handles_empty():
    assert calculate_total_cost(EMPTY_DATA) == 0


def test_find_highest_cost_namespace():
    assert find_highest_cost_namespace(SAMPLE_DATA) == "default"


def test_find_highest_cost_namespace_empty():
    assert find_highest_cost_namespace(EMPTY_DATA) is None


def test_get_cost_breakdown_sorted_highest_first():
    breakdown = get_cost_breakdown(SAMPLE_DATA)
    assert list(breakdown.keys()) == ["default", "monitoring", "opencost"]
    assert breakdown["default"] == 1.50


def test_get_cost_breakdown_empty():
    assert get_cost_breakdown(EMPTY_DATA) == {}


def test_flag_namespaces_over_budget_detects_high_spenders():
    over_budget = flag_namespaces_over_budget(SAMPLE_DATA, budget_per_namespace=0.10)
    assert set(over_budget) == {"default", "monitoring"}


def test_flag_namespaces_over_budget_none_when_budget_generous():
    over_budget = flag_namespaces_over_budget(SAMPLE_DATA, budget_per_namespace=10.0)
    assert over_budget == []
