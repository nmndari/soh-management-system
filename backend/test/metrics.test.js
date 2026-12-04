import assert from 'node:assert/strict'
import { after, before, test } from 'node:test'
import express from 'express'
import { metricsHandler, metricsMiddleware } from '../src/middlewares/metrics.js'

let server
let base

before(async () => {
  const app = express()
  app.use(metricsMiddleware)
  app.get('/metrics', metricsHandler)
  const router = express.Router()
  router.get('/items/:id', (req, res) => res.json({ id: req.params.id }))
  app.use('/api/v1', router)
  app.use((_req, res) => res.status(404).json({}))

  await new Promise((resolve) => {
    server = app.listen(0, resolve)
  })
  base = `http://127.0.0.1:${server.address().port}`
})

after(() => server.close())

test('хүсэлтийн тоо, хугацааг route загвараар (ID-гүй) тоолно', async () => {
  await fetch(`${base}/api/v1/items/1`)
  await fetch(`${base}/api/v1/items/2`)
  await fetch(`${base}/nope`)
  // 'close' event-ийг хүлээнэ
  await new Promise((r) => setTimeout(r, 20))

  const text = await (await fetch(`${base}/metrics`)).text()

  assert.match(
    text,
    /http_requests_total\{method="GET",route="\/api\/v1\/items\/:id",status="200",app="soh-backend"\} 2/,
  )
  assert.match(text, /http_requests_total\{method="GET",route="unmatched",status="404"/)
  assert.match(text, /http_request_duration_seconds_bucket\{.*route="\/api\/v1\/items\/:id"/)
  assert.doesNotMatch(text, /items\/1"/)
  // /metrics өөрийгөө тоолохгүй
  assert.doesNotMatch(text, /route="\/metrics"/)
  // Node.js суурь metrics
  assert.match(text, /process_cpu_user_seconds_total/)
})
