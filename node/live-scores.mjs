// Live cricket scores in your terminal, from the free Fancy Odds cricket API.
// Node.js 18+, no packages. Get a free key: https://fancyodds.live/free-cricket-api
//
//   FANCYODDS_FREE_KEY=fo_free_... node live-scores.mjs
//
// Data by Fancy Odds (https://fancyodds.live/free-cricket-api)
const KEY = process.env.FANCYODDS_FREE_KEY
const BASE = (process.env.FANCYODDS_BASE || 'https://fancyodds.live') + '/api/free/v1'
const EVERY_MS = 15_000 // scores refresh every 10 s; the free key allows 10 requests a minute

if (!KEY) {
  console.error('Set FANCYODDS_FREE_KEY. Get a free key at https://fancyodds.live/free-cricket-api')
  process.exit(1)
}

async function api(path) {
  const res = await fetch(BASE + path, { headers: { 'X-API-Key': KEY } })
  const body = await res.json()
  if (res.status === 429) throw new Error('rate limited: ' + body.message)
  if (!res.ok) return null // 404 no_score / not_found: no live score for this match
  return body
}

const line = (t) => `${t.short || t.name} ${t.score ? `${t.score} (${t.overs})` : 'yet to bat'}`

async function show() {
  const { matches } = await api('/matches')
  const live = matches.filter((m) => m.hasScore).slice(0, 4) // stay inside 10 requests a minute
  console.clear()
  console.log(`Live cricket scores · ${new Date().toLocaleTimeString()}\n`)
  if (!live.length) {
    console.log('No cricket is live right now. Coming up:')
    for (const m of matches.slice(0, 5)) console.log(`  ${m.name} · ${new Date(m.start).toLocaleString()}`)
  }
  for (const m of live) {
    const r = await api(`/matches/${m.id}/score`)
    if (!r) continue
    const s = r.score
    console.log(`${m.competition}\n  ${s.teams.map(line).join('  v  ')}`)
    if (s.status) console.log(`  ${s.status}`)
    for (const b of s.batters || []) console.log(`  ${b.onStrike ? '*' : ' '} ${b.name} ${b.runs} (${b.balls})`)
    if (s.bowler) console.log(`    ${s.bowler.name} ${s.bowler.wickets}-${s.bowler.runs} (${s.bowler.overs})`)
    if (s.lastBalls?.length) console.log(`  last balls: ${s.lastBalls.join(' ')}`)
    console.log()
  }
  console.log('Data by Fancy Odds · https://fancyodds.live/free-cricket-api')
}

for (;;) {
  try { await show() } catch (e) { console.error(e.message) }
  await new Promise((r) => setTimeout(r, EVERY_MS))
  if (process.env.ONCE) break
}
