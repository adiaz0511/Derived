"""Exercise both command transports with one disposable Derived Data item per run."""
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


def exercise(bin_dir, transport, home):
    env = dict(os.environ, CFFIXED_USER_HOME=str(home), HOME=str(home))
    target = home / "Library/Developer/Xcode/DerivedData/Example Project"
    target.mkdir(parents=True)
    (target / "fixture").write_text("test only")
    stamp = 1_760_000_000_123_456_789
    os.utime(target, ns=(stamp, stamp))

    def call(method, arguments, *cli):
        if transport == "cli":
            response = subprocess.run(
                [bin_dir / "derived", *cli, "--json"], env=env, text=True,
                capture_output=True, timeout=60
            )
            assert response.returncode == 0, response.stderr
            return json.loads(response.stdout)
        request = {"jsonrpc": "2.0", "id": 1, "method": "tools/call",
                   "params": {"name": method, "arguments": arguments}}
        response = subprocess.run(
            [bin_dir / "derived-mcp"], input=json.dumps(request) + "\n",
            env=env, text=True, capture_output=True, check=True, timeout=60
        )
        result = json.loads(response.stdout)["result"]
        assert not result["isError"], result["content"]
        return result["structuredContent"]

    scan_id = call("scan", {}, "scan")["scanID"]
    page = call("list_candidates", {"scan_id": scan_id, "category": "derivedData"},
                "list", "--scan", scan_id, "--category", "derivedData")
    assert page["totalCount"] == 1
    item, = page["candidates"]
    assert Path(item["path"]).resolve() == target.resolve()
    assert item["id"] == "file:" + str(target)
    plan = call("prepare_cleanup", {"scan_id": scan_id, "item_ids": [item["id"]]},
                "prepare", "--scan", scan_id, "--item", item["id"])
    assert plan["itemCount"] == 1 and plan["confirmationPhrase"] == "DELETE 1 ITEMS"
    result = call("execute_cleanup", {"plan_id": plan["planID"], "confirmation_phrase": plan["confirmationPhrase"]},
                  "delete", "--plan", plan["planID"], "--confirm", plan["confirmationPhrase"])
    assert not target.exists() and result["items"][0]["outcome"] == "removed", result
    print(transport, "removed only the disposable fixture")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("The test requires Python assertions")
    for mode in sys.argv[2:] or ["cli", "mcp"]:
        with TemporaryDirectory() as directory:
            exercise(Path(sys.argv[1]).resolve(), mode, Path(directory).resolve())
