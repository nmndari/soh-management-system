#!/usr/bin/env node
/**
 * Лаб 13: хиймэл ачаалал үүсгэгч (нэмэлт сан шаардахгүй, Node 18+).
 *
 *   node monitoring/load-test.mjs                      # 60 секунд, 8 зэрэгцээ
 *   node monitoring/load-test.mjs --duration 120 --concurrency 20
 *   node monitoring/load-test.mjs --url http://localhost:4000
 *
 * Нэвтрэлт шаардахгүй endpoint-ууд болон 401 буцаах хамгаалагдсан endpoint-ийг
 * холино. Нэвтрэх (login) endpoint-ийг дуудахгүй: олон буруу оролдлого хэрэглэгчийг түгжиж болзошгүй.
 */

const args = Object.fromEntries(
  process.argv
    .slice(2)
    .reduce((pairs, arg, i, all) => (arg.startsWith('--') ? [...pairs, [arg.slice(2), all[i + 1]]] : pairs), []),
)

const baseUrl = (args.url ?? 'http://localhost:4000').replace(/\/$/, '')
const durationSec = Number(args.duration ?? 60)
const concurrency = Number(args.concurrency ?? 8)

// [жин, зам]: жин их байх тусам олон дуудагдана
const targets = [
  [5, '/api/v1/app/config'], // 200
  [3, '/health'], // 200 (DB шалгана → илүү удаан)
  [2, '/api/v1/complaints'], // 401 токенгүй
  [1, '/api/v1/announcements'], // 401 токенгүй
]
const pool = targets.flatMap(([weight, path]) => Array(weight).fill(path))

const stats = { total: 0, failed: 0, byStatus: {}, latencies: [] }
const deadline = Date.now() + durationSec * 1000

async function worker() {
  while (Date.now() < deadline) {
    const path = pool[Math.floor(Math.random() * pool.length)]
    const started = performance.now()
    try {
      const res = await fetch(baseUrl + path)
      await res.arrayBuffer()
      stats.byStatus[res.status] = (stats.byStatus[res.status] ?? 0) + 1
    } catch {
      stats.failed++
    }
    stats.latencies.push(performance.now() - started)
    stats.total++
    // Жигд бус ачаалал: 0–40 ms завсарлага
    await new Promise((r) => setTimeout(r, Math.random() * 40))
  }
}

console.log(`Ачаалал: ${baseUrl}, ${durationSec}s, ${concurrency} зэрэгцээ`)
const progress = setInterval(() => {
  const left = Math.max(0, Math.round((deadline - Date.now()) / 1000))
  process.stdout.write(`\r  илгээсэн: ${stats.total}, үлдсэн: ${left}s   `)
}, 1000)

await Promise.all(Array.from({ length: concurrency }, worker))
clearInterval(progress)

const sorted = stats.latencies.sort((a, b) => a - b)
const pct = (p) => (sorted.length ? sorted[Math.min(sorted.length - 1, Math.floor(sorted.length * p))] : 0)
console.log('\n\nҮр дүн')
console.log(`  Нийт хүсэлт:  ${stats.total} (${(stats.total / durationSec).toFixed(1)} req/s)`)
console.log(`  Статусаар:    ${JSON.stringify(stats.byStatus)}`)
console.log(`  Холболт тасарсан: ${stats.failed}`)
console.log(`  Хугацаа:      p50 ${pct(0.5).toFixed(1)}ms, p95 ${pct(0.95).toFixed(1)}ms, p99 ${pct(0.99).toFixed(1)}ms`)
