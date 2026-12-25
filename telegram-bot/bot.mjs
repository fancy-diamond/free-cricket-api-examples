// A Telegram bot that answers with live cricket scores, from the free Fancy Odds cricket API.
// Node.js 18+, no packages.
//
//   1. Make a bot with @BotFather and copy its token.
//   2. Get a free key: https://fancyodds.live/free-cricket-api
//   3. TELEGRAM_TOKEN=123:abc FANCYODDS_FREE_KEY=fo_free_... node bot.mjs
//
// Commands: /live (every live match), /score <number> (one match in full), /help
// Data by Fancy Odds (https://fancyodds.live/free-cricket-api)
const TOKEN = process.env.TELEGRAM_TOKEN
const KEY = process.env.FANCYODDS_FREE_KEY
const TG = (process.env.TELEGRAM_API || 'https://api.telegram.org') + '/bot' + TOKEN
const BASE = (process.env.FANCYODDS_BASE || 'https://fancyodds.live') + '/api/free/v1'
const CREDIT = '\nData by Fancy Odds: https://fancyodds.live/free-cricket-api'

if (!TOKEN || !KEY) {
  console.error('Set TELEGRAM_TOKEN and FANCYODDS_FREE_KEY (free key: https://fancyodds.live/free-cricket-api)')
  process.exit(1)
}

// one copy of the scores for every chat, at most every 15 s: the free key allows 10 requests a minute
let cache = { at: 0, live: [] }
async function api(path) {
  const r = await fetch(BASE + path, { headers: { 'X-API-Key': KEY } })
  return r.ok ? r.json() : null
}
async function liveScores() {
  if (Date.now() - cache.at < 15_000) return cache.live
  const data = await api('/matches')
  const live = []
  for (const m of (data?.matches || []).filter((x) => x.hasScore).slice(0, 5)) {
    const r = await api(`/matches/${m.id}/score`)
    if (r) live.push({ ...m, score: r.score })
  }
  cache = { at: Date.now(), live }
  return live
}

const team = (t) => `${t.short || t.name} ${t.score ? `${t.score} (${t.overs})` : 'yet to bat'}`
const short = (m, i) => `${i + 1}. ${m.competition}\n   ${m.score.teams.map(team).join(' v ')}${m.score.status ? `\n   ${m.score.status}` : ''}`
function full(m) {
  const s = m.score
  const lines = [m.name, m.competition, ...s.teams.map(team)]
  if (s.status) lines.push(s.status)
  for (const b of s.batters || []) lines.push(`${b.onStrike ? '🏏 ' : '   '}${b.name} ${b.runs} (${b.balls}) 4s:${b.fours} 6s:${b.sixes}`)
  if (s.bowler) lines.push(`🎯 ${s.bowler.name} ${s.bowler.wickets}-${s.bowler.runs} (${s.bowler.overs})`)
  if (s.lastBalls?.length) lines.push(`Last balls: ${s.lastBalls.join(' ')}`)
  return lines.join('\n')
}

async function answer(text) {
  const [cmd, arg] = text.trim().split(/\s+/)
  if (cmd.startsWith('/live')) {
    const live = await liveScores()
    return (live.length ? live.map(short).join('\n\n') + '\n\nSend /score 1 for the full card.' : 'No cricket is live right now.') + CREDIT
  }
  if (cmd.startsWith('/score')) {
    const live = await liveScores()
    const m = live[Number(arg) - 1]
    return (m ? full(m) : 'Send /live first, then /score 1, /score 2, …') + CREDIT
  }
  return 'Live cricket scores.\n/live: every live match\n/score 1: one match in full' + CREDIT
}

let offset = 0
for (;;) {
  try {
    const r = await (await fetch(`${TG}/getUpdates?timeout=30&offset=${offset}`)).json()
    for (const u of r.result || []) {
      offset = u.update_id + 1
      const msg = u.message
      if (!msg?.text) continue
      const text = await answer(msg.text)
      await fetch(`${TG}/sendMessage`, { method: 'POST', headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ chat_id: msg.chat.id, text, disable_web_page_preview: true }) })
    }
  } catch (e) {
    console.error(e.message)
    await new Promise((r) => setTimeout(r, 5000))
  }
  if (process.env.ONCE) break
}
