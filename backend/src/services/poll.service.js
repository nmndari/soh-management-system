import { withTransaction } from '../config/db.js'
import * as repo from '../repositories/poll.repository.js'
import { audienceEntrance, residentAudience } from '../utils/audience.js'
import { badRequest, conflict, notFound } from '../utils/httpError.js'
import { listResponse } from '../utils/pagination.js'
import * as notificationService from './notification.service.js'

const CHOICE_TYPES = ['single', 'multiple']
const TEXT_LIMIT = { short: 200, long: 2000 }

const utc = (s) => (s ? `${s}Z` : null)
const toUtcString = (iso) => (iso ? new Date(iso).toISOString().slice(0, 19) : null)
const percent = (part, whole) => (whole ? Math.round((part / whole) * 1000) / 10 : 0)

/**
 * DB мөр → DTO. showVotes=false үед тоо, хувийг нууна (оршин суугч хаагдахаас өмнө).
 * Сонголтын хувь = тухайн асуултад хариулсан хүмүүсийн хэд нь сонгосон.
 */
function toDto(row, { showVotes = true } = {}) {
  const { questionsJson, myResponseCount, ...p } = row
  const questions = questionsJson ? JSON.parse(questionsJson) : []

  return {
    ...p,
    notify: Boolean(p.notify),
    allowAnonymous: Boolean(p.allowAnonymous),
    oneResponse: Boolean(p.oneResponse),
    startsAt: utc(p.startsAt),
    endsAt: utc(p.endsAt),
    createdAt: utc(p.createdAt),
    responseCount: showVotes ? p.responseCount : undefined,
    questions: questions.map((q) => ({
      id: q.id,
      title: q.title,
      type: q.type,
      required: Boolean(q.required),
      ...(showVotes && { answered: q.answered }),
      options: (q.options ?? []).map((o) => ({
        id: o.id,
        text: o.text,
        ...(showVotes && { votes: o.votes, percent: percent(o.votes, q.answered) }),
      })),
    })),
    ...(myResponseCount !== undefined && { myResponded: myResponseCount > 0 }),
  }
}

// Хугацаа нь дууссан санал асуулгыг унших бүрт хаана (тусдаа cron шаардлагагүй)
const closeExpired = () => repo.closeExpired()

function assertDates({ startsAt, endsAt }) {
  if (startsAt && endsAt && new Date(endsAt) <= new Date(startsAt)) {
    throw badRequest('Дуусах хугацаа эхлэхээс хойш байна', { endsAt: 'Эхлэх хугацаанаас хойш' })
  }
}

const toRow = (data) => ({
  ...data,
  startsAt: toUtcString(data.startsAt),
  endsAt: toUtcString(data.endsAt),
})

/* ================= Админ ================= */

export async function list(sohId, filters) {
  await closeExpired()
  const rows = await repo.list(sohId, filters)
  return listResponse(rows, filters, (r) => toDto(r))
}

export async function getById(sohId, id) {
  await closeExpired()
  const row = await repo.findById(sohId, id)
  if (!row) throw notFound('Санал асуулга олдсонгүй')
  return toDto(row)
}

async function notifyPublished(sohId, poll, conn) {
  if (!poll.notify) return
  await notificationService.notifyAudience(
    sohId,
    poll.audience,
    {
      type: 'poll_published',
      title: `Санал асуулга: ${poll.title}`,
      message: poll.description?.slice(0, 200) ?? null,
      refType: 'poll',
      refId: poll.id,
    },
    conn,
  )
}

function assertCanPublish(poll) {
  if (!poll.questions.length) throw badRequest('Дор хаяж 1 асуулт байна')
  if (poll.endsAt && new Date(poll.endsAt) <= new Date()) {
    throw badRequest('Дуусах хугацаа өнгөрсөн байна. Хугацааг засна уу.', { endsAt: 'Ирээдүйн огноо' })
  }
}

export async function create(sohId, adminId, { questions, action, ...data }) {
  assertDates(data)
  if (action === 'publish') assertCanPublish({ ...data, questions })
  const status = action === 'publish' ? 'active' : 'draft'

  const newId = await withTransaction(async (conn) => {
    const { id } = await repo.create(sohId, { ...toRow(data), status, createdBy: adminId }, conn)
    await repo.replaceQuestions(id, questions, conn)
    if (status === 'active') await notifyPublished(sohId, { ...data, id }, conn)
    return id
  })
  return getById(sohId, newId)
}

/** Хариулт ирж эхэлсэн асуулгыг өөрчилбөл үр дүн гажна — зөвхөн ноорог засна */
export async function update(sohId, id, { questions, action, ...data }) {
  const before = await getById(sohId, id)
  if (before.status !== 'draft') {
    throw badRequest('Зөвхөн ноорог санал асуулгыг засах боломжтой. Эхлээд ноорог болгоно уу.')
  }
  assertDates(data)
  if (action === 'publish') assertCanPublish({ ...data, questions })

  await withTransaction(async (conn) => {
    await repo.update(sohId, id, toRow(data), conn)
    await repo.replaceQuestions(id, questions, conn)
    if (action === 'publish') {
      await repo.setStatus(sohId, id, 'active', conn)
      await notifyPublished(sohId, { ...data, id }, conn)
    }
  })
  return getById(sohId, id)
}

export async function publish(sohId, id) {
  const poll = await getById(sohId, id)
  if (poll.status !== 'draft') throw badRequest('Зөвхөн ноорог санал асуулгыг нийтлэнэ')
  assertCanPublish(poll)

  await withTransaction(async (conn) => {
    await repo.setStatus(sohId, id, 'active', conn)
    await notifyPublished(sohId, poll, conn)
  })
  return getById(sohId, id)
}

/** Хариулт аваагүй идэвхтэй санал асуулгыг ноорог болгож засах боломжтой болгоно */
export async function unpublish(sohId, id) {
  const poll = await getById(sohId, id)
  if (poll.status !== 'active') throw badRequest('Зөвхөн идэвхтэй санал асуулгыг ноорог болгоно')
  if (poll.responseCount > 0) {
    throw conflict('Хариулт авсан санал асуулгыг ноорог болгох боломжгүй. Хаах боломжтой.')
  }
  await repo.setStatus(sohId, id, 'draft')
  return getById(sohId, id)
}

export async function close(sohId, id) {
  const poll = await getById(sohId, id)
  if (poll.status !== 'active') throw badRequest('Зөвхөн идэвхтэй санал асуулгыг хаана')
  await repo.setStatus(sohId, id, 'closed')
  return getById(sohId, id)
}

export async function remove(sohId, id) {
  const poll = await getById(sohId, id)
  if (poll.responseCount > 0) {
    throw conflict('Хариулт авсан санал асуулгыг устгах боломжгүй. Хаах боломжтой.')
  }
  await repo.remove(sohId, id)
}

/** Үр дүн. includeText=false үед текст хариултыг өгөхгүй (оршин суугчид) */
export async function getResults(sohId, id, { includeText = true } = {}) {
  const poll = await getById(sohId, id)
  const [eligible, texts] = await Promise.all([
    repo.eligibleCount(sohId, audienceEntrance(poll.audience)),
    includeText ? repo.textAnswers(id, 500) : [],
  ])

  return {
    id: poll.id,
    title: poll.title,
    status: poll.status,
    allowAnonymous: poll.allowAnonymous,
    responseCount: poll.responseCount,
    eligible: eligible.n,
    turnout: percent(poll.responseCount, eligible.n),
    questions: poll.questions.map((q) => ({
      ...q,
      ...(includeText &&
        !CHOICE_TYPES.includes(q.type) && {
          textAnswers: texts
            .filter((t) => t.questionId === q.id)
            .map((t) => ({ text: t.text, author: t.author, createdAt: utc(t.createdAt) })),
        }),
    })),
  }
}

/* ================= Оршин суугч ================= */

export async function listForResident(resident, filters) {
  await closeExpired()
  const rows = await repo.listForResident(
    resident.sohId,
    resident.id,
    residentAudience(resident.entrance),
    filters,
  )
  return listResponse(rows, filters, (r) => toDto(r, { showVotes: r.status === 'closed' }))
}

async function findForResident(resident, id) {
  await closeExpired()
  const row = await repo.findForResident(
    resident.sohId,
    resident.id,
    residentAudience(resident.entrance),
    id,
  )
  if (!row) throw notFound('Санал асуулга олдсонгүй')
  return row
}

export async function getForResident(resident, id) {
  const row = await findForResident(resident, id)
  return toDto(row, { showVotes: row.status === 'closed' })
}

/**
 * Ирсэн хариултыг асуулт бүрээр шалгаж DB-д бичих мөр болгоно.
 * answers: [{ questionId, optionIds?: number[], text?: string }]
 */
function buildAnswerRows(questions, answers) {
  const byQuestion = new Map()
  const errors = {}

  for (const a of answers) {
    if (byQuestion.has(a.questionId)) errors[`answers.${a.questionId}`] = 'Асуултад нэг удаа хариулна'
    byQuestion.set(a.questionId, a)
  }
  for (const questionId of byQuestion.keys()) {
    if (!questions.some((q) => q.id === questionId)) {
      errors[`answers.${questionId}`] = 'Энэ санал асуулгын асуулт биш'
    }
  }

  const rows = []
  for (const q of questions) {
    const a = byQuestion.get(q.id)
    const key = `answers.${q.id}`

    if (CHOICE_TYPES.includes(q.type)) {
      const optionIds = [...new Set(a?.optionIds ?? [])]
      if (!optionIds.length) {
        if (q.required) errors[key] = 'Заавал хариулна'
        continue
      }
      if (q.type === 'single' && optionIds.length > 1) {
        errors[key] = 'Нэг л сонголт хийнэ'
        continue
      }
      if (optionIds.some((optionId) => !q.options.some((o) => o.id === optionId))) {
        errors[key] = 'Сонголт буруу байна'
        continue
      }
      for (const optionId of optionIds) rows.push({ questionId: q.id, optionId })
    } else {
      const text = (a?.text ?? '').trim()
      if (!text) {
        if (q.required) errors[key] = 'Заавал хариулна'
        continue
      }
      if (text.length > TEXT_LIMIT[q.type]) {
        errors[key] = `${TEXT_LIMIT[q.type]} тэмдэгтээс ихгүй`
        continue
      }
      rows.push({ questionId: q.id, text })
    }
  }

  if (Object.keys(errors).length) throw badRequest('Хариултаа шалгана уу', errors)
  if (!rows.length) throw badRequest('Дор хаяж нэг асуултад хариулна уу')
  return rows
}

export async function respond(resident, pollId, answers) {
  const poll = toDto(await findForResident(resident, pollId))

  if (poll.status !== 'active') throw badRequest('Санал асуулга хаагдсан байна')
  if (poll.startsAt && new Date(poll.startsAt) > new Date()) {
    throw badRequest('Санал асуулга хараахан эхлээгүй байна')
  }
  const rows = buildAnswerRows(poll.questions, answers)

  await withTransaction(async (conn) => {
    // Зэрэг ирсэн хоёр хүсэлтийг түгжээгээр хамгаална
    if (poll.oneResponse && (await repo.hasResponseLocked(pollId, resident.id, conn))) {
      throw conflict('Та энэ санал асуулгад аль хэдийн хариулсан байна')
    }
    await repo.insertResponse(pollId, resident.id, rows, conn)
  })
  return getForResident(resident, pollId)
}

export async function getResultsForResident(resident, id) {
  const row = await findForResident(resident, id)
  if (row.status !== 'closed') {
    throw badRequest('Үр дүн санал асуулга хаагдсаны дараа харагдана')
  }
  return getResults(resident.sohId, id, { includeText: false })
}

export const countPendingForResident = (resident) =>
  repo.countPendingForResident(resident.sohId, resident.id, residentAudience(resident.entrance))
