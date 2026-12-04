import { db } from '../config/db.js'

/*
  Мэдэгдлийн төрөл → оршин суугчийн тохиргооны ангилал.
  s = resident_notification_settings (LEFT JOIN). Мөр байхгүй бол бүгд асаалттай (ISNULL(..., 1)).
  Жагсаалтад үл хамаарах төрөл (жишээ нь админы) үргэлж зөвшөөрөгдөнө.
  typeExpr нь зөвхөн дотоод тогтмол ('n.type' эсвэл '@type') — хэрэглэгчээс ирэхгүй.
*/
export const pushAllowedSql = (typeExpr) => `
  ISNULL(s.push_enabled, 1) = 1
  AND 1 = CASE ${typeExpr}
            WHEN 'announcement_published' THEN ISNULL(s.announcements, 1)
            WHEN 'meeting_scheduled'      THEN ISNULL(s.meetings, 1)
            WHEN 'poll_published'         THEN ISNULL(s.polls, 1)
            WHEN 'complaint_status'       THEN ISNULL(s.complaints, 1)
            WHEN 'complaint_reply'        THEN ISNULL(s.complaints, 1)
            ELSE 1
          END`

/**
 * afterId: зөвхөн энэ id-аас шинэ мэдэгдэл (апп шинэ мэдэгдлийг давхардуулахгүй авна).
 * alertOnly: оршин суугчийн тохиргоогоор утсан дээр гаргахыг зөвшөөрсөн мэдэгдэл л.
 */
export const listFor = (recipientType, recipientId, { unreadOnly, limit, afterId, alertOnly }, conn = db) =>
  conn.query(
    `SELECT TOP (@limit) n.id, n.type, n.title, n.message, n.ref_type AS refType, n.ref_id AS refId,
            CONVERT(varchar(19), n.created_at, 126) + 'Z' AS createdAt,
            CASE WHEN n.read_at IS NULL THEN 0 ELSE 1 END AS [read]
     FROM notifications n
     LEFT JOIN resident_notification_settings s
            ON n.recipient_type = 'resident' AND s.resident_id = n.recipient_id
     WHERE n.recipient_type = @recipientType AND n.recipient_id = @recipientId
       AND (@unreadOnly = 0 OR n.read_at IS NULL)
       AND (@afterId IS NULL OR n.id > @afterId)
       AND (@alertOnly = 0 OR (${pushAllowedSql('n.type')}))
     ORDER BY n.created_at DESC, n.id DESC`,
    {
      recipientType,
      recipientId,
      unreadOnly: unreadOnly ? 1 : 0,
      limit,
      afterId: afterId ?? null,
      alertOnly: alertOnly ? 1 : 0,
    },
  )

/* ---------- Оршин суугчийн мэдэгдлийн тохиргоо ---------- */

const SETTINGS_COLUMNS = `
  push_enabled AS pushEnabled, announcements, meetings, polls, complaints`

/** Мөр байхгүй бол null (дуудагч анхдагч утгыг хэрэглэнэ) */
export const getSettings = (residentId, conn = db) =>
  conn.queryOne(
    `SELECT ${SETTINGS_COLUMNS} FROM resident_notification_settings WHERE resident_id = @residentId`,
    { residentId },
  )

export const saveSettings = (residentId, s, conn = db) =>
  conn.execute(
    `MERGE resident_notification_settings AS t
     USING (SELECT @residentId AS resident_id) AS src ON t.resident_id = src.resident_id
     WHEN MATCHED THEN UPDATE SET
       push_enabled = @pushEnabled, announcements = @announcements, meetings = @meetings,
       polls = @polls, complaints = @complaints, updated_at = SYSUTCDATETIME()
     WHEN NOT MATCHED THEN
       INSERT (resident_id, push_enabled, announcements, meetings, polls, complaints)
       VALUES (@residentId, @pushEnabled, @announcements, @meetings, @polls, @complaints);`,
    {
      residentId,
      pushEnabled: s.pushEnabled,
      announcements: s.announcements,
      meetings: s.meetings,
      polls: s.polls,
      complaints: s.complaints,
    },
  )

export const unreadCount = (recipientType, recipientId, conn = db) =>
  conn.queryOne(
    `SELECT COUNT(*) AS n FROM notifications
     WHERE recipient_type = @recipientType AND recipient_id = @recipientId AND read_at IS NULL`,
    { recipientType, recipientId },
  )

export const markRead = (recipientType, recipientId, id, conn = db) =>
  conn.execute(
    `UPDATE notifications SET read_at = ISNULL(read_at, SYSUTCDATETIME())
     WHERE id = @id AND recipient_type = @recipientType AND recipient_id = @recipientId`,
    { recipientType, recipientId, id },
  )

export const markAllRead = (recipientType, recipientId, conn = db) =>
  conn.execute(
    `UPDATE notifications SET read_at = SYSUTCDATETIME()
     WHERE recipient_type = @recipientType AND recipient_id = @recipientId AND read_at IS NULL`,
    { recipientType, recipientId },
  )

export const insertForAdmins = (sohId, n, conn = db) =>
  conn.execute(
    `INSERT INTO notifications (recipient_type, recipient_id, type, title, message, ref_type, ref_id)
     SELECT 'admin', id, @type, @title, @message, @refType, @refId
     FROM admins WHERE soh_id = @sohId AND is_active = 1`,
    { sohId, type: n.type, title: n.title, message: n.message ?? null, refType: n.refType ?? null, refId: n.refId ?? null },
  )

/** Нэг оршин суугчид мэдэгдэл бичнэ */
export const insertForResident = (residentId, n, conn = db) =>
  conn.execute(
    `INSERT INTO notifications (recipient_type, recipient_id, type, title, message, ref_type, ref_id)
     VALUES ('resident', @residentId, @type, @title, @message, @refType, @refId)`,
    {
      residentId,
      type: n.type,
      title: n.title,
      message: n.message ?? null,
      refType: n.refType ?? null,
      refId: n.refId ?? null,
    },
  )

/** Зорилтот оршин суугчдад (бүгд эсвэл нэг орц) мэдэгдэл бичнэ. Нөлөөлсөн тоог буцаана. */
export const insertForResidents = (sohId, entrance, n, conn = db) =>
  conn.execute(
    `INSERT INTO notifications (recipient_type, recipient_id, type, title, message, ref_type, ref_id)
     SELECT 'resident', r.id, @type, @title, @message, @refType, @refId
     FROM residents r
     WHERE r.soh_id = @sohId AND r.deleted_at IS NULL AND (@entrance IS NULL OR r.entrance = @entrance)`,
    {
      sohId,
      entrance,
      type: n.type,
      title: n.title,
      message: n.message ?? null,
      refType: n.refType ?? null,
      refId: n.refId ?? null,
    },
  )
