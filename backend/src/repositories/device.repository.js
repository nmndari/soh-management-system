import { db } from '../config/db.js'
import { pushAllowedSql } from './notification.repository.js'

/** Token өөр оршин суугчид бүртгэлтэй байсан бол шинэ эзэнд шилжүүлнэ */
export const upsert = (residentId, fcmToken, platform, conn = db) =>
  conn.execute(
    `MERGE device_tokens AS t
     USING (SELECT @fcmToken AS fcm_token) AS s ON t.fcm_token = s.fcm_token
     WHEN MATCHED THEN
       UPDATE SET resident_id = @residentId, platform = @platform, updated_at = SYSUTCDATETIME()
     WHEN NOT MATCHED THEN
       INSERT (resident_id, fcm_token, platform) VALUES (@residentId, @fcmToken, @platform);`,
    { residentId, fcmToken, platform },
  )

export const remove = (residentId, fcmToken, conn = db) =>
  conn.execute(
    `DELETE FROM device_tokens WHERE resident_id = @residentId AND fcm_token = @fcmToken`,
    { residentId, fcmToken },
  )

/** Оршин суугчийн бүх төхөөрөмжийн token (бүртгэлээс хасахад) */
export const removeAllForResident = (residentId, conn = db) =>
  conn.execute(`DELETE FROM device_tokens WHERE resident_id = @residentId`, { residentId })

/** Хүчингүй болсон token-уудыг устгана (push үйлчилгээ "бүртгэлгүй" гэж хариулсан үед) */
export const removeTokens = async (tokens, conn = db) => {
  let removed = 0
  for (const token of tokens) {
    removed += await conn.execute(`DELETE FROM device_tokens WHERE fcm_token = @token`, { token })
  }
  return removed
}

/**
 * Зорилтот оршин суугчдын token-ууд (бүгд эсвэл нэг орц, эсвэл нэг хүн).
 * type өгвөл оршин суугчийн мэдэгдлийн тохиргоогоор шүүнэ. DISTINCT: нэг төхөөрөмжид нэг удаа.
 */
export const tokensFor = (sohId, { entrance = null, residentId = null, type = null }, conn = db) =>
  conn.query(
    `SELECT DISTINCT d.fcm_token AS token, d.platform
     FROM device_tokens d
     JOIN residents r ON r.id = d.resident_id
     LEFT JOIN resident_notification_settings s ON s.resident_id = r.id
     WHERE r.soh_id = @sohId AND r.deleted_at IS NULL AND r.is_active = 1
       AND (@entrance IS NULL OR r.entrance = @entrance)
       AND (@residentId IS NULL OR r.id = @residentId)
       AND (@type IS NULL OR (${pushAllowedSql('@type')}))`,
    { sohId, entrance, residentId, type },
  )
