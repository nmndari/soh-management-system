/*
  Push мэдэгдлийн FCM мессеж (өгөгдлийн сангаас хамааралгүй, unit тестлэх боломжтой).
  Дуу: Android болон iOS-ийн системийн default дуу — custom аудио файл ашиглахгүй.
*/

// Апп дээрх Android notification channel. Апптай (notification_service.dart) ижил байх ёстой.
export const ANDROID_CHANNEL_ID = 'soh_default'

/**
 * FCM multicast мессеж.
 * data-д мэдэгдлийн төрөл, холбоос — апп дарахад зөв дэлгэц нээхэд хэрэглэнэ.
 * FCM data-ийн утгууд заавал текст байх ёстой.
 */
export function buildFcmMessage(tokens, { title, message, data = {} }) {
  const stringData = Object.fromEntries(
    Object.entries(data)
      .filter(([, value]) => value !== undefined && value !== null)
      .map(([key, value]) => [key, String(value)]),
  )
  return {
    tokens,
    notification: { title, ...(message && { body: message }) },
    data: stringData,
    android: {
      priority: 'high',
      notification: { channelId: ANDROID_CHANNEL_ID, sound: 'default' },
    },
    apns: {
      payload: { aps: { sound: 'default' } },
    },
  }
}

/** Массивыг тогтмол хэмжээтэй багцуудад хуваана (FCM нэг хүсэлтэд ≤ 500 token) */
export function chunk(items, size) {
  const chunks = []
  for (let i = 0; i < items.length; i += size) chunks.push(items.slice(i, i + size))
  return chunks
}
