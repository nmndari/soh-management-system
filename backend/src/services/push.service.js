/*
  Утас руу push мэдэгдэл.

  Одоогийн байдал: Firebase төсөл үүсээгүй тул sendPush нь илгээхгүй, зөвхөн бүртгэл (log) хийнэ.
  Апп нь шинэ мэдэгдлийг GET /app/notifications?afterId&alertOnly-оор шалгаж, системийн
  мэдэгдэл (default дуутай) гаргадаг тул эмулятор/симулятор дээр бүрэн ажиллана.

  Firebase залгах үед (кодын бусад хэсэг өөрчлөгдөхгүй):
    1. npm install firebase-admin
    2. .env: FIREBASE_SERVICE_ACCOUNT=<service account JSON файлын зам> (git-д оруулахгүй)
    3. sendPush дотор: admin.messaging().sendEachForMulticast(buildFcmMessage(...))
       (buildFcmMessage — utils/pushMessage.js, Android/iOS-ийн default дуутай)
       хариунаас "registration-token-not-registered" токенуудыг invalidTokens-д буцаана.
*/
import * as deviceRepo from '../repositories/device.repository.js'
import { chunk } from '../utils/pushMessage.js'

// FCM нэг хүсэлтэд дээд тал нь 500 token
const FCM_BATCH_SIZE = 500

/**
 * Token-ууд руу илгээнэ. { sent, invalidTokens } буцаана.
 * Firebase тохируулаагүй үед илгээхгүй.
 */
export async function sendPush(tokens, notification) {
  if (!tokens.length) return { sent: 0, invalidTokens: [] }
  console.log(
    `[push] Firebase тохируулаагүй — ${tokens.length} төхөөрөмж руу илгээгээгүй: ${notification.title}`,
  )
  return { sent: 0, invalidTokens: [] }
}

/**
 * Зорилтот оршин суугчдын (тохиргоогоор зөвшөөрсөн) төхөөрөмж рүү илгээнэ.
 * Нэг багцын алдаа бусад багц болон үндсэн үйлдлийг зогсоохгүй. Хүчингүй token-ийг устгана.
 */
export async function pushToResidents(sohId, target, notification) {
  const rows = await deviceRepo.tokensFor(sohId, { ...target, type: notification.type })
  const tokens = rows.map((row) => row.token)
  const payload = {
    title: notification.title,
    message: notification.message,
    data: { type: notification.type, refType: notification.refType, refId: notification.refId },
  }

  for (const batch of chunk(tokens, FCM_BATCH_SIZE)) {
    try {
      const { invalidTokens } = await sendPush(batch, payload)
      if (invalidTokens.length) await deviceRepo.removeTokens(invalidTokens)
    } catch (err) {
      console.error('[push] багц илгээхэд алдаа:', err.message)
    }
  }
}
