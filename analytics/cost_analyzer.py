"""
cost_analyzer.py

Small analytics layer sitting on top of OpenCost's raw API output.
Fetches namespace-level cost data and provides basic analysis functions:
total cost, highest-cost namespace, and a simple over-budget check
(an early building block toward next semester's anomaly detection).
"""

import requests


def fetch_namespace_costs(base_url="http://localhost:9003", window="1d"):
    """
    Fetch cost allocation data from OpenCost's API, aggregated by namespace.
    This is the only function that talks to the network — kept separate
    so the rest of the logic can be tested without a live OpenCost server.
    """
    response = requests.get(
        f"{base_url}/allocation/compute",
        params={"window": window, "aggregate": "namespace"},
        timeout=5,
    )
    response.raise_for_status()
    return response.json()


def calculate_total_cost(cost_data):
    """Sum totalCost across every namespace in the response."""
    namespaces = cost_data.get("data", [{}])[0]
    total = sum(ns.get("totalCost", 0) for ns in namespaces.values())
    return round(total, 4)


def find_highest_cost_namespace(cost_data):
    """Return the name of the namespace with the highest totalCost, or None."""
    namespaces = cost_data.get("data", [{}])[0]
    if not namespaces:
        return None
    return max(namespaces.items(), key=lambda item: item[1].get("totalCost", 0))[0]


def get_cost_breakdown(cost_data):
    """Return a clean {namespace: cost} dict, sorted highest cost first."""
    namespaces = cost_data.get("data", [{}])[0]
    breakdown = {name: round(ns.get("totalCost", 0), 4) for name, ns in namespaces.items()}
    return dict(sorted(breakdown.items(), key=lambda item: item[1], reverse=True))


def flag_namespaces_over_budget(cost_data, budget_per_namespace):
    """
    Return a list of namespace names whose cost exceeds the given budget.
    A simple, deterministic precursor to next semester's anomaly detection.
    """
    namespaces = cost_data.get("data", [{}])[0]
    return [
        name for name, ns in namespaces.items()
        if ns.get("totalCost", 0) > budget_per_namespace
    ]


if __name__ == "__main__":
    # Live demo path: run this against a real OpenCost instance
    # (e.g. via `kubectl port-forward svc/opencost 9003:9003 -n opencost`)
    data = fetch_namespace_costs()
    print("Cost breakdown:", get_cost_breakdown(data))
    print("Total cluster cost ($):", calculate_total_cost(data))
    print("Highest-cost namespace:", find_highest_cost_namespace(data))
    print("Over budget ($0.01):", flag_namespaces_over_budget(data, 0.01))
