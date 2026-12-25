"""Live cricket scores from the free Fancy Odds cricket API.

Python 3.8+, standard library only. Get a free key: https://fancyodds.live/free-cricket-api

    FANCYODDS_FREE_KEY=fo_free_... python3 live_scores.py

Data by Fancy Odds (https://fancyodds.live/free-cricket-api)
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

KEY = os.environ.get("FANCYODDS_FREE_KEY")
BASE = os.environ.get("FANCYODDS_BASE", "https://fancyodds.live") + "/api/free/v1"
EVERY = 15  # seconds; the free key allows 10 requests a minute


def api(path):
    req = urllib.request.Request(BASE + path, headers={"X-API-Key": KEY, "User-Agent": "free-cricket-api-example"})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        if e.code == 404:  # no_score / not_found: no live score for this match
            return None
        raise SystemExit(f"{e.code}: {json.load(e).get('message')}")


def team(t):
    return f"{t.get('short') or t['name']} {t['score'] + ' (' + t.get('overs', '') + ')' if t.get('score') else 'yet to bat'}"


def show():
    matches = api("/matches")["matches"]
    live = [m for m in matches if m["hasScore"]][:4]  # stay inside 10 requests a minute
    print(f"\nLive cricket scores · {time.strftime('%H:%M:%S')}")
    if not live:
        print("No cricket is live right now. Coming up:")
        for m in matches[:5]:
            print(f"  {m['name']} · {m['start']}")
    for m in live:
        r = api(f"/matches/{m['id']}/score")
        if not r:
            continue
        s = r["score"]
        print(f"{m['competition']}\n  {'  v  '.join(team(t) for t in s['teams'])}")
        if s.get("status"):
            print(f"  {s['status']}")
        for b in s.get("batters", []):
            print(f"  {'*' if b['onStrike'] else ' '} {b['name']} {b['runs']} ({b['balls']})")
        if s.get("lastBalls"):
            print(f"  last balls: {' '.join(s['lastBalls'])}")
    print("Data by Fancy Odds · https://fancyodds.live/free-cricket-api")


if __name__ == "__main__":
    if not KEY:
        sys.exit("Set FANCYODDS_FREE_KEY. Get a free key at https://fancyodds.live/free-cricket-api")
    while True:
        show()
        if os.environ.get("ONCE"):
            break
        time.sleep(EVERY)
