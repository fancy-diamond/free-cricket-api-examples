# Free cricket API examples

Live cricket scores from the **free Fancy Odds cricket API**, in Node.js, Python, a web page, a Telegram bot and a Flutter app. Each example is small, uses no paid service and runs in a minute.

**1. Get a free API key** (name, project, email, phone; the key appears straight away):
👉 **https://fancyodds.live/free-cricket-api**

**2. Pick an example:**

| Folder | What it is | Run it |
|---|---|---|
| [`node/`](node) | Live scores in the terminal, Node.js 18+, no packages | `FANCYODDS_FREE_KEY=… node node/live-scores.mjs` |
| [`python/`](python) | The same in Python 3, standard library only | `FANCYODDS_FREE_KEY=… python3 python/live_scores.py` |
| [`web/`](web) | A plain web page, no build step | open `web/index.html?key=…` |
| [`telegram-bot/`](telegram-bot) | A Telegram bot with `/live` and `/score 1` | `TELEGRAM_TOKEN=… FANCYODDS_FREE_KEY=… node telegram-bot/bot.mjs` |
| [`flutter/`](flutter) | An Android / iOS / web app | `cd flutter && flutter run --dart-define=FANCYODDS_FREE_KEY=…` |

## The API in 30 seconds

Send your key in the `X-API-Key` header (or as `?key=`). Works from servers, browsers and apps.

```bash
# every live and upcoming cricket match
curl -H "X-API-Key: $FANCYODDS_FREE_KEY" https://fancyodds.live/api/free/v1/matches

# one match's live score: teams, overs, run rate, batters, bowler, last balls
curl -H "X-API-Key: $FANCYODDS_FREE_KEY" https://fancyodds.live/api/free/v1/matches/ev_29g2uwwzd6syhhwu/score
```

| | Free key |
|---|---|
| Live cricket matches and scores | ✅ |
| Ball by ball (last six balls, batters, bowler) | ✅ |
| Limits | 10 requests a minute, 5,000 a day |
| Odds, fancy, Bookmaker, results, other sports | ❌ (paid [Fancy Odds API](https://fancyodds.live/cricket-odds-api), same match ids) |

Scores refresh every 10 seconds, so the examples ask every 15 seconds and follow at most four matches. Full docs and errors: **https://fancyodds.live/free-cricket-api**

## One condition

Show **“Data by Fancy Odds”** with a link to https://fancyodds.live wherever the data appears. Every example already does.

## Only need scores on a website?

The [free cricket score widget](https://fancyodds.live/tools/cricket-score-widget) needs no key and no code: paste two lines. There is also a [WordPress plugin](https://github.com/fancy-diamond/fancyodds-wordpress-cricket).

## License

MIT. Data by [Fancy Odds](https://fancyodds.live).
