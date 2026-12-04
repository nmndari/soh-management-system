import client from 'prom-client'

/**
 * Prometheus metrics (Лаб 13).
 * GET /metrics-ээр Prometheus 5 секунд тутам уншина.
 */
export const registry = new client.Registry()
registry.setDefaultLabels({ app: 'soh-backend' })

// Node.js процессын суурь metrics: CPU, санах ой, event loop, GC
client.collectDefaultMetrics({ register: registry })

/** Нийт HTTP хүсэлтийн тоо (request count) */
export const httpRequestsTotal = new client.Counter({
  name: 'http_requests_total',
  help: 'Нийт HTTP хүсэлтийн тоо',
  labelNames: ['method', 'route', 'status'],
  registers: [registry],
})

/** Хариу өгөх хугацаа (response time), секундээр */
export const httpRequestDuration = new client.Histogram({
  name: 'http_request_duration_seconds',
  help: 'HTTP хүсэлтэд хариу өгсөн хугацаа (секунд)',
  labelNames: ['method', 'route', 'status'],
  buckets: [0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5],
  registers: [registry],
})

/** Яг одоо боловсруулагдаж буй хүсэлтийн тоо */
export const httpRequestsInFlight = new client.Gauge({
  name: 'http_requests_in_flight',
  help: 'Боловсруулагдаж буй HTTP хүсэлтийн тоо',
  registers: [registry],
})

/**
 * Route label: /api/v1/complaints/12 → /api/v1/complaints/:id.
 * ID-г label болговол цуваа тоо хязгааргүй өснө (high cardinality).
 */
export function routeLabel(req) {
  if (req.route?.path) return `${req.baseUrl}${req.route.path}`
  if (req.originalUrl.startsWith('/uploads/')) return '/uploads/*'
  return 'unmatched'
}

export function metricsMiddleware(req, res, next) {
  if (req.path === '/metrics') return next()

  httpRequestsInFlight.inc()
  const stopTimer = httpRequestDuration.startTimer()
  // 'close' нь хариу дууссан болон клиент тасарсан аль алинд нь ирнэ
  res.once('close', () => {
    const labels = { method: req.method, route: routeLabel(req), status: String(res.statusCode) }
    httpRequestsTotal.inc(labels)
    stopTimer(labels)
    httpRequestsInFlight.dec()
  })
  next()
}

export async function metricsHandler(_req, res) {
  res.set('Content-Type', registry.contentType)
  res.end(await registry.metrics())
}
