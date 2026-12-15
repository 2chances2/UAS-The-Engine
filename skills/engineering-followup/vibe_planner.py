"""Vibe 1.3.0: pure recommendation planner; never executes or grants authority."""
import json
import sys

CAPS = {"EvoXTV": 3, "Live Document OS": 20}
PROJECTS = {"Universal Engineering", "EvoXTV", "Live Document OS",
            "OSIRIS Windows Recovery", "Message Gateway"}
MODES = {
    "full": {"development", "test", "recovery", "sync", "release"},
    "lightweight": {"development", "test", "recovery", "sync"},
    "development": {"development"},
    "physical": {"test", "recovery"},
    "recovery": {"test", "recovery"},
    "release": {"test", "release", "recovery"},
    "sync": {"sync"},
}
CHECKS = ("checkpoint_verified", "dependencies_verified", "authority_verified",
          "tools_verified", "resources_verified", "lock_clear", "privacy_checked")

def plan(tasks, limits, scope="all", mode="full", selected=None):
    """Inputs are caller-verified facts, not evidence produced by this module."""
    if mode not in MODES or scope not in PROJECTS | {"all"}:
        raise ValueError("invalid mode or scope")
    if not isinstance(tasks, list) or not isinstance(limits, dict):
        raise ValueError("invalid input")
    keys = set()
    rows = []
    for task in tasks:
        project, key = task["project"], task["id"]
        if project not in PROJECTS or not isinstance(key, str) or not key.strip():
            raise ValueError("invalid task identity")
        identity = (project, key)
        if identity in keys:
            raise ValueError("duplicate task")
        keys.add(identity)
        if scope != "all" and project != scope:
            continue
        cap = limits.get(project)
        if type(cap) is not int or cap < 0:
            cap = 0
        cap = min(cap, CAPS.get(project, cap))
        missing = [k for k in CHECKS if task.get(k) is not True]
        if task.get("eligibility") != "READY":
            missing.append("not_ready")
        if task.get("outcome") == "PASS" and task.get("regression_trigger") is not True:
            missing.append("already_verified")
        if task.get("running") is not False:
            missing.append("running_or_unknown")
        if task.get("kind") not in MODES[mode]:
            missing.append("mode_excluded")
        if mode == "lightweight" and task.get("lightweight_verified") is not True:
            missing.append("lightweight_not_verified")
        if task.get("priority") not in {"P0","P1","P2","P3"}:
            missing.append("priority_unknown")
        if cap == 0:
            missing.append("budget_unavailable")
        impact = task.get("verified_downstream_count", 0)
        if type(impact) is not int or impact < 0:
            impact = 0
        rows.append({"project":project, "id":key, "priority":task.get("priority"),
                     "outcome":task.get("outcome"), "eligibility":task.get("eligibility"),
                     "cap":cap, "reasons":missing, "_impact":impact})
    rows.sort(key=lambda r: (r["priority"] if r["priority"] in {"P0","P1","P2","P3"} else "P9",
                              -r["_impact"], r["project"], r["id"]))
    if selected is not None:
        if not isinstance(selected,list):
            raise ValueError("invalid selection")
        selected = {(x["project"],x["id"]) for x in selected}
        if not selected <= keys:
            raise ValueError("unknown selection")
    counts = {}
    recommended = []
    deferred = []
    for row in rows:
        project = row["project"]
        wanted = selected is None or (project,row["id"]) in selected
        row["selected"] = wanted if selected is not None else False
        if wanted and not row["reasons"]:
            if counts.get(project,0) < row["cap"]:
                counts[project] = counts.get(project,0)+1
                row["selected"] = True
                recommended.append({"project":project,"id":row["id"]})
            else:
                row["reasons"].append("cycle_budget")
        if row["selected"] and row["reasons"]:
            deferred.append({"project":project,"id":row["id"],"reasons":row["reasons"]})
        del row["_impact"]
    return {"schema":"vibe.plan.v1","policy_version":"1.3.0",
            "scope":scope,"mode":mode,"recommended":recommended,"deferred":deferred,
            "queue":rows,"counts":counts,"execution_authorized":False,
            "release_authorized":False}

if __name__ == "__main__":
    try:
        data=json.load(sys.stdin)
        print(json.dumps(plan(**data),sort_keys=True))
    except (ValueError,TypeError,KeyError):
        print(json.dumps({"error":"invalid_plan_input","execution_authorized":False}))
        sys.exit(1)
