import { db } from '../config/db.js'

/*
  Санал асуулга = асуултууд (poll_questions) + сонголтууд (poll_options)
  Хариулт = poll_responses (нэг удаагийн илгээлт) + poll_answers (асуулт бүрийн хариу)
*/

// Асуулт, сонголт, сонголт бүрийн тоог FOR JSON-оор нэг query-д авна
const COLUMNS = `
  p.id, p.title, p.description, p.audience, p.status, p.notify,
  p.allow_anonymous AS allowAnonymous, p.one_response AS oneResponse,
  CONVERT(varchar(19), p.starts_at, 126) AS startsAt,
  CONVERT(varchar(19), p.ends_at, 126) AS endsAt,
  CONVERT(varchar(19), p.created_at, 126) AS createdAt,
  (SELECT COUNT(*) FROM poll_responses r WHERE r.poll_id = p.id) AS responseCount,
  (SELECT q.id, q.title, q.type, q.required,
          (SELECT COUNT(DISTINCT a.response_id) FROM poll_answers a WHERE a.question_id = q.id) AS answered,
          (SELECT o.id, o.[text],
                  (SELECT COUNT(*) FROM poll_answers a WHERE a.option_id = o.id) AS votes
           FROM poll_options o WHERE o.question_id = q.id ORDER BY o.position FOR JSON PATH) AS options
   FROM poll_questions q WHERE q.poll_id = p.id ORDER BY q.position FOR JSON PATH) AS questionsJson`

export const list = (sohId, f, conn = db) =>
  conn.query(
    `SELECT COUNT(*) OVER() AS total, ${COLUMNS}
     FROM polls p
     WHERE p.soh_id = @sohId
       AND (@like IS NULL OR p.title LIKE @like OR p.description LIKE @like)
       AND (@status IS NULL OR p.status = @status)
     ORDER BY p.created_at DESC, p.id DESC
     OFFSET @offset ROWS FETCH NEXT @limit ROWS ONLY`,
    {
      sohId,
      like: f.search ? `%${f.search}%` : null,
      status: f.status ?? null,
      offset: f.offset,
      limit: f.limit,
    },
  )

export const findById = (sohId, id, conn = db) =>
  conn.queryOne(`SELECT ${COLUMNS} FROM polls p WHERE p.soh_id = @sohId AND p.id = @id`, {
    sohId,
    id,
  })

/** Текст хариултууд (шинэ нь эхэндээ). Нэргүй санал асуулгад хариулагчийн нэрийг өгөхгүй. */
export const textAnswers = (pollId, limit, conn = db) =>
  conn.query(
    `SELECT TOP (@limit) a.question_id AS questionId, a.text_value AS [text],
            CONVERT(varchar(19), r.created_at, 126) AS createdAt,
            CASE WHEN p.allow_anonymous = 1 THEN NULL
                 ELSE res.last_name + N' ' + res.first_name END AS author
     FROM poll_answers a
     JOIN poll_responses r ON r.id = a.response_id
     JOIN polls p ON p.id = r.poll_id
     JOIN residents res ON res.id = r.resident_id
     WHERE r.poll_id = @pollId AND a.text_value IS NOT NULL
     ORDER BY r.created_at DESC, a.id DESC`,
    { pollId, limit },
  )

/* ---------- Оршин суугчид харагдах ---------- */

const RESIDENT_SCOPE = `
  p.soh_id = @sohId AND p.status IN ('active', 'closed')
  AND (p.audience = 'all' OR p.audience = @audience)`

const MY_RESPONSES = `
  (SELECT COUNT(*) FROM poll_responses r WHERE r.poll_id = p.id AND r.resident_id = @residentId) AS myResponseCount`

export const listForResident = (sohId, residentId, audience, f, conn = db) =>
  conn.query(
    `SELECT COUNT(*) OVER() AS total, ${COLUMNS}, ${MY_RESPONSES}
     FROM polls p
     WHERE ${RESIDENT_SCOPE}
       AND (@status IS NULL OR p.status = @status)
     ORDER BY CASE WHEN p.status = 'active' THEN 0 ELSE 1 END, p.ends_at, p.id DESC
     OFFSET @offset ROWS FETCH NEXT @limit ROWS ONLY`,
    { sohId, residentId, audience, status: f.status ?? null, offset: f.offset, limit: f.limit },
  )

export const findForResident = (sohId, residentId, audience, id, conn = db) =>
  conn.queryOne(
    `SELECT ${COLUMNS}, ${MY_RESPONSES} FROM polls p WHERE ${RESIDENT_SCOPE} AND p.id = @id`,
    { sohId, residentId, audience, id },
  )

/** Эхэлсэн, дуусаагүй, хариулаагүй идэвхтэй санал асуулгын тоо (нүүр хуудсанд) */
export const countPendingForResident = (sohId, residentId, audience, conn = db) =>
  conn.queryOne(
    `SELECT COUNT(*) AS n FROM polls p
     WHERE ${RESIDENT_SCOPE} AND p.status = 'active'
       AND (p.starts_at IS NULL OR p.starts_at <= SYSUTCDATETIME())
       AND (p.ends_at IS NULL OR p.ends_at > SYSUTCDATETIME())
       AND NOT EXISTS (SELECT 1 FROM poll_responses r WHERE r.poll_id = p.id AND r.resident_id = @residentId)`,
    { sohId, residentId, audience },
  )

/* ---------- Бичих ---------- */

const fields = (p) => ({
  title: p.title,
  description: p.description ?? null,
  audience: p.audience,
  startsAt: p.startsAt ?? null,
  endsAt: p.endsAt ?? null,
  notify: p.notify,
  allowAnonymous: p.allowAnonymous,
  oneResponse: p.oneResponse,
})

export const create = (sohId, p, conn = db) =>
  conn.queryOne(
    `INSERT INTO polls (soh_id, title, description, audience, starts_at, ends_at, status, notify,
                        allow_anonymous, one_response, created_by)
     OUTPUT inserted.id
     VALUES (@sohId, @title, @description, @audience, @startsAt, @endsAt, @status, @notify,
             @allowAnonymous, @oneResponse, @createdBy)`,
    { sohId, ...fields(p), status: p.status, createdBy: p.createdBy ?? null },
  )

export const update = (sohId, id, p, conn = db) =>
  conn.execute(
    `UPDATE polls SET title = @title, description = @description, audience = @audience,
            starts_at = @startsAt, ends_at = @endsAt, notify = @notify,
            allow_anonymous = @allowAnonymous, one_response = @oneResponse,
            updated_at = SYSUTCDATETIME()
     WHERE soh_id = @sohId AND id = @id`,
    { sohId, id, ...fields(p) },
  )

export const setStatus = (sohId, id, status, conn = db) =>
  conn.execute(
    `UPDATE polls SET status = @status, updated_at = SYSUTCDATETIME(),
            starts_at = CASE WHEN @status = 'active' THEN ISNULL(starts_at, SYSUTCDATETIME()) ELSE starts_at END
     WHERE soh_id = @sohId AND id = @id`,
    { sohId, id, status },
  )

export const remove = (sohId, id, conn = db) =>
  conn.execute(`DELETE FROM polls WHERE soh_id = @sohId AND id = @id`, { sohId, id })

/** Асуулт, сонголтыг бүхэлд нь солино (зөвхөн хариултгүй үед, транзакц дотор) */
export async function replaceQuestions(pollId, questions, conn = db) {
  await conn.execute(`DELETE FROM poll_options WHERE poll_id = @pollId`, { pollId })
  await conn.execute(`DELETE FROM poll_questions WHERE poll_id = @pollId`, { pollId })

  for (let i = 0; i < questions.length; i++) {
    const q = questions[i]
    const { id: questionId } = await conn.queryOne(
      `INSERT INTO poll_questions (poll_id, position, title, type, required)
       OUTPUT inserted.id
       VALUES (@pollId, @position, @title, @type, @required)`,
      { pollId, position: i + 1, title: q.title, type: q.type, required: q.required },
    )
    for (let j = 0; j < q.options.length; j++) {
      await conn.execute(
        `INSERT INTO poll_options (poll_id, question_id, position, [text])
         VALUES (@pollId, @questionId, @position, @text)`,
        { pollId, questionId, position: j + 1, text: q.options[j] },
      )
    }
  }
}

/** Нэг удаа хариулах санал асуулгад давхар илгээхээс сэргийлж түгжээтэй шалгана (транзакц дотор) */
export const hasResponseLocked = (pollId, residentId, conn) =>
  conn.queryOne(
    `SELECT TOP 1 id FROM poll_responses WITH (UPDLOCK, HOLDLOCK)
     WHERE poll_id = @pollId AND resident_id = @residentId`,
    { pollId, residentId },
  )

export async function insertResponse(pollId, residentId, answers, conn) {
  const { id: responseId } = await conn.queryOne(
    `INSERT INTO poll_responses (poll_id, resident_id) OUTPUT inserted.id VALUES (@pollId, @residentId)`,
    { pollId, residentId },
  )
  for (const a of answers) {
    await conn.execute(
      `INSERT INTO poll_answers (response_id, question_id, option_id, text_value)
       VALUES (@responseId, @questionId, @optionId, @text)`,
      { responseId, questionId: a.questionId, optionId: a.optionId ?? null, text: a.text ?? null },
    )
  }
  return responseId
}

/** Санал өгөх эрхтэй оршин суугчдын тоо */
export const eligibleCount = (sohId, entrance, conn = db) =>
  conn.queryOne(
    `SELECT COUNT(*) AS n FROM residents
     WHERE soh_id = @sohId AND deleted_at IS NULL AND (@entrance IS NULL OR entrance = @entrance)`,
    { sohId, entrance },
  )

/** Хугацаа нь дууссан идэвхтэй санал асуулгыг хаана */
export const closeExpired = (conn = db) =>
  conn.execute(
    `UPDATE polls SET status = 'closed', updated_at = SYSUTCDATETIME()
     WHERE status = 'active' AND ends_at IS NOT NULL AND ends_at <= SYSUTCDATETIME()`,
  )
