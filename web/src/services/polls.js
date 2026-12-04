import { api } from './api'
import { audience } from './labels'
import { todayString } from '../utils/date'

// Асуултын төрөл: сервер ↔ вебийн нэр
export const QUESTION_TYPES = {
  single: 'Нэг сонголт',
  multiple: 'Олон сонголт',
  short: 'Богино хариулт',
  long: 'Урт хариулт',
}
const typeCode = (label) =>
  Object.keys(QUESTION_TYPES).find((key) => QUESTION_TYPES[key] === label) ?? 'single'

export const isTextType = (label) => label === QUESTION_TYPES.short || label === QUESTION_TYPES.long

const pad = (n) => String(n).padStart(2, '0')
const localTime = (date) => `${pad(date.getHours())}:${pad(date.getMinutes())}`

// '2026-12-01' + '18:00' (локал цаг) → ISO (UTC)
const toIso = (date, time) => (date ? new Date(`${date}T${time || '00:00'}:00`).toISOString() : null)

/** Серверийн санал асуулга → хуудасны хэлбэр (огноо, цагийг локал болгоно) */
function toView(p) {
  const start = p.startsAt ? new Date(p.startsAt) : null
  const end = p.endsAt ? new Date(p.endsAt) : null
  return {
    id: p.id,
    title: p.title,
    description: p.description ?? '',
    audience: audience.toLabel(p.audience),
    startDate: start ? todayString(start) : '',
    startTime: start ? localTime(start) : '',
    endDate: end ? todayString(end) : '',
    endTime: end ? localTime(end) : '',
    startsAt: p.startsAt,
    endsAt: p.endsAt,
    allowAnonymous: p.allowAnonymous,
    oneResponse: p.oneResponse,
    notify: p.notify,
    status: p.status, // draft | active | closed
    responses: p.responseCount ?? 0,
    questions: p.questions.map((q) => ({
      id: q.id,
      title: q.title,
      type: QUESTION_TYPES[q.type],
      required: q.required,
      options: q.options.map((o) => o.text),
    })),
  }
}

function toBody(form, action) {
  return {
    title: form.title.trim(),
    description: form.description?.trim() || null,
    audience: audience.toCode(form.audience),
    startsAt: toIso(form.startDate, form.startTime),
    endsAt: toIso(form.endDate, form.endTime),
    allowAnonymous: Boolean(form.allowAnonymous),
    oneResponse: Boolean(form.oneResponse),
    notify: Boolean(form.notify),
    questions: form.questions.map((q) => ({
      title: q.title.trim(),
      type: typeCode(q.type),
      required: Boolean(q.required),
      options: isTextType(q.type) ? [] : q.options.map((o) => o.trim()).filter(Boolean),
    })),
    ...(action && { action }),
  }
}

export async function listPolls() {
  const res = await api.get('/polls', { limit: 100 })
  return res.data.map(toView)
}

export const createPoll = async (form, action) => toView((await api.post('/polls', toBody(form, action))).data)
export const updatePoll = async (id, form, action) =>
  toView((await api.put(`/polls/${id}`, toBody(form, action))).data)
export const publishPoll = (id) => api.patch(`/polls/${id}/publish`)
export const unpublishPoll = (id) => api.patch(`/polls/${id}/unpublish`)
export const closePoll = (id) => api.patch(`/polls/${id}/close`)
export const deletePoll = (id) => api.del(`/polls/${id}`)

/** Үр дүн: асуулт бүрийн сонголтын тоо, хувь, текст хариултууд */
export async function getPollResults(id) {
  const { data } = await api.get(`/polls/${id}/results`)
  return {
    ...data,
    questions: data.questions.map((q) => ({ ...q, typeLabel: QUESTION_TYPES[q.type] })),
  }
}
