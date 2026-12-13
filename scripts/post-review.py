#!/usr/bin/env python3
"""Publish an OpenCode review as a GitHub pull-request review.

Reads review.md (fallback: review-stdout.txt) as the body and the
optional review.json findings array as inline comments. Skips when the
bot already reviewed the same HEAD (dedupe / bot-loop guard). Posts
through `gh api` with GH_TOKEN from the environment (the GitHub App
token when minted by the workflow, so reviews appear as `<app>[bot]`).

Env: GITHUB_REPOSITORY, PR_NUMBER, HEAD_SHA, GH_TOKEN.
Files (cwd): review.md, review-stdout.txt, review.json — all optional.
"""

import json
import os
import subprocess
import sys


def gh(*args, inp=None):
    env = {**os.environ, "GH_TOKEN": os.environ["GH_TOKEN"]}
    return subprocess.run(
        ["gh", "api", *args], input=inp, capture_output=True, text=True, env=env
    )


def already_reviewed(repo, pr, head_sha):
    """True when a [bot] review already covers this exact HEAD."""
    if not head_sha:
        return False
    res = gh(f"repos/{repo}/pulls/{pr}/reviews?per_page=100")
    if res.returncode != 0:
        return False
    for review in json.loads(res.stdout or "[]"):
        login = str(review.get("user", {}).get("login", ""))
        if review.get("commit_id") == head_sha and login.endswith("[bot]"):
            return True
    return False


def load_body():
    for name in ("review.md", "review-stdout.txt"):
        if os.path.exists(name):
            with open(name, encoding="utf-8") as fh:
                return fh.read()
    return "OpenCode review produced no summary."


def load_comments():
    if not os.path.exists("review.json"):
        return []
    try:
        with open("review.json", encoding="utf-8") as fh:
            findings = json.load(fh)
    except Exception as exc:  # noqa: BLE001 - fall back to summary-only post
        print(f"review.json unparsable ({exc}); posting summary only")
        return []
    return [
        {"path": f["path"], "line": int(f["line"]), "body": f["body"]}
        for f in findings
    ]


def main():
    repo = os.environ["GITHUB_REPOSITORY"]
    pr = os.environ["PR_NUMBER"]
    head_sha = os.environ.get("HEAD_SHA", "")

    if already_reviewed(repo, pr, head_sha):
        print("HEAD already reviewed by the bot; skipping.")
        return 0

    payload = {
        "event": "COMMENT",
        "body": load_body(),
        "comments": load_comments(),
    }
    res = gh(
        f"repos/{repo}/pulls/{pr}/reviews", "-X", "POST",
        "--input", "-", inp=json.dumps(payload),
    )
    if res.returncode != 0:
        print(res.stderr)
        res = gh(
            f"repos/{repo}/issues/{pr}/comments", "-X", "POST",
            "-f", f"body={payload['body']}",
        )
    return res.returncode


if __name__ == "__main__":
    sys.exit(main())
