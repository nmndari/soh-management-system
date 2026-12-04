/*
  Push мэдэгдлийн мессеж болон мэдэгдлийн API-ийн validation (node:test).
  Ажиллуулах: npm test
*/
import assert from 'node:assert/strict'
import { describe, it } from 'node:test'
import { ANDROID_CHANNEL_ID, buildFcmMessage, chunk } from '../src/utils/pushMessage.js'
import * as s from '../src/validators/schemas.js'

describe('FCM мессеж', () => {
  const message = buildFcmMessage(['t1', 't2'], {
    title: 'Лифтний засвар',
    message: 'Маргааш 10:00-16:00',
    data: { type: 'announcement_published', refType: 'announcement', refId: 5, empty: null },
  })

  it('Android, iOS хоёуланд системийн default дуу (custom файлгүй)', () => {
    assert.equal(message.android.notification.sound, 'default')
    assert.equal(message.apns.payload.aps.sound, 'default')
  })

  it('Android мэдэгдэл апптай ижил channel-оор очно', () => {
    assert.equal(message.android.notification.channelId, ANDROID_CHANNEL_ID)
    assert.equal(ANDROID_CHANNEL_ID, 'soh_default')
  })

  it('data-ийн утгууд текст болж, хоосон утга хасагдана (FCM шаардлага)', () => {
    assert.deepEqual(message.data, {
      type: 'announcement_published',
      refType: 'announcement',
      refId: '5',
    })
  })

  it('мессежгүй мэдэгдэлд body талбар үүсгэхгүй', () => {
    const noBody = buildFcmMessage(['t'], { title: 'Гарчиг' })
    assert.deepEqual(noBody.notification, { title: 'Гарчиг' })
  })

  it('token-ыг 500-аар хуваана', () => {
    const tokens = Array.from({ length: 1201 }, (_, i) => `t${i}`)
    assert.deepEqual(chunk(tokens, 500).map((batch) => batch.length), [500, 500, 201])
  })
})

describe('Мэдэгдлийн API validation', () => {
  it('afterId, alertOnly-г хөрвүүлнэ', () => {
    const r = s.notificationQuery.safeParse({ afterId: '42', alertOnly: 'true' })
    assert.equal(r.success, true)
    assert.equal(r.data.afterId, 42)
    assert.equal(r.data.alertOnly, true)
    assert.equal(r.data.limit, 20)
  })

  it('alertOnly өгөөгүй бол false (хуучин дуудлагад нөлөөгүй)', () => {
    const r = s.notificationQuery.safeParse({})
    assert.equal(r.data.alertOnly, false)
    assert.equal(r.data.afterId, undefined)
  })

  it('тохиргоо: 5 талбар бүгд boolean, дутуу бол татгалзана', () => {
    const valid = { pushEnabled: true, announcements: false, meetings: true, polls: true, complaints: false }
    assert.equal(s.notificationSettings.safeParse(valid).success, true)
    assert.equal(s.notificationSettings.safeParse({ ...valid, polls: 'yes' }).success, false)
    assert.equal(s.notificationSettings.safeParse({ pushEnabled: true }).success, false)
  })
})
