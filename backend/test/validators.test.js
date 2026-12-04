/*
  Validation схемийн unit тест (node:test).
  zod 3 → 4 шинэчлэлийн дараа дүрэм болон монгол мессеж хэвээр ажиллаж байгааг шалгана.
  Ажиллуулах: npm test
*/
import assert from 'node:assert/strict'
import { describe, it } from 'node:test'
import * as s from '../src/validators/schemas.js'

/** Амжилтгүй болсон талбаруудын мессежийг { path: message } болгоно */
const errorsOf = (result) =>
  Object.fromEntries(result.error.issues.map((i) => [i.path.join('.'), i.message]))

describe('Нэвтрэлт', () => {
  it('зөв и-мэйл, нууц үгийг хүлээн авч rememberMe-д анхдагч утга өгнө', () => {
    const r = s.login.safeParse({ email: ' admin@soh.mn ', password: 'Admin123!' })
    assert.equal(r.success, true)
    assert.equal(r.data.email, 'admin@soh.mn')
    assert.equal(r.data.rememberMe, false)
  })

  it('сул нууц үгийг татгалзана', () => {
    const r = s.login.safeParse({ email: 'admin@soh.mn', password: 'weak' })
    assert.equal(r.success, false)
    assert.equal(
      r.error.issues.some(
        (issue) =>
          issue.path.join('.') === 'password' &&
          issue.message === 'Нууц үг 8-аас доошгүй тэмдэгттэй байна',
      ),
      true,
    )
  })

  it('буруу и-мэйлд монгол мессеж өгнө', () => {
    const r = s.login.safeParse({ email: 'admin', password: 'Admin123!' })
    assert.equal(errorsOf(r).email, 'И-мэйл хаяг буруу байна')
  })

  it('OTP код 6 оронтой байна', () => {
    assert.equal(s.otpVerify.safeParse({ phone: '99112233', code: '123456' }).success, true)
    assert.equal(s.otpVerify.safeParse({ phone: '99112233', code: '12345' }).success, false)
  })
})

describe('Оршин суугч', () => {
  const valid = { lastName: 'Бат', firstName: 'Болд', phone: '99112233', entrance: '1', apartment: '12' }

  it('тоог текстээс хөрвүүлж, хоосон и-мэйлийг null болгоно', () => {
    const r = s.resident.safeParse({ ...valid, email: '' })
    assert.equal(r.success, true)
    assert.equal(r.data.entrance, 1)
    assert.equal(r.data.email, null)
  })

  it('заавал талбар дутуу бол "Заавал бөглөнө" (zod 4-ийн error параметр)', () => {
    const r = s.resident.safeParse({ ...valid, lastName: undefined })
    assert.equal(errorsOf(r).lastName, 'Заавал бөглөнө')
  })

  it('утасны дугаар 8 оронтой байна', () => {
    const r = s.resident.safeParse({ ...valid, phone: '123' })
    assert.equal(errorsOf(r).phone, '8 оронтой дугаар оруулна уу')
  })
})

describe('Зардал', () => {
  const valid = { title: 'Лифт', categoryId: 1, amount: '35000', date: '2026-11-17' }

  it('дүнг текстээс тоо болгоно', () => {
    const r = s.transaction.safeParse(valid)
    assert.equal(r.success, true)
    assert.equal(r.data.amount, 35000)
  })

  it('тоо биш дүнд "Тоо оруулна уу" (zod 4-ийн error параметр)', () => {
    const r = s.transaction.safeParse({ ...valid, amount: 'abc' })
    assert.equal(errorsOf(r).amount, 'Тоо оруулна уу')
  })

  it('0 эсвэл сөрөг дүнг татгалзана', () => {
    assert.equal(s.transaction.safeParse({ ...valid, amount: 0 }).success, false)
    assert.equal(s.transaction.safeParse({ ...valid, amount: -5 }).success, false)
  })

  it('огноо YYYY-MM-DD хэлбэртэй байна', () => {
    assert.equal(s.transaction.safeParse({ ...valid, date: '2026/11/17' }).success, false)
  })
})

describe('Хурал', () => {
  const valid = { title: 'Хурал', type: 'regular', date: '2026-12-01', time: '18:00', format: 'onsite' }

  it('хоосон хэлэлцэх асуудлыг хасна', () => {
    const r = s.meeting.safeParse({ ...valid, agenda: ['Нэг', '  ', 'Хоёр'] })
    assert.deepEqual(r.data.agenda, ['Нэг', 'Хоёр'])
  })

  it('онлайн линк http(s)-ээр эхэлнэ', () => {
    const r = s.meeting.safeParse({ ...valid, meetingLink: 'meet.google.com/x' })
    assert.equal(errorsOf(r).meetingLink, 'http(s):// хаяг байна')
  })

  it('audience зөвхөн all эсвэл entrance:N', () => {
    assert.equal(s.meeting.safeParse({ ...valid, audience: 'entrance:2' }).success, true)
    assert.equal(s.meeting.safeParse({ ...valid, audience: 'floor:2' }).success, false)
  })
})

describe('Санал асуулга (олон асуулттай)', () => {
  const single = { title: 'Дэмжиж байна уу?', type: 'single', options: ['Тийм', 'Үгүй'] }
  const valid = { title: 'Тоглоомын талбай', questions: [single] }

  it('цагийн бүстэй ISO огноог хүлээн авна (z.iso.datetime)', () => {
    const r = s.poll.safeParse({ ...valid, endsAt: '2026-12-31T18:00:00+08:00' })
    assert.equal(r.success, true)
    assert.equal(s.poll.safeParse({ ...valid, endsAt: '2026-12-31' }).success, false)
  })

  it('анхдагчаар нэг удаа хариулах, нэртэй, асуулт заавал', () => {
    const r = s.poll.safeParse(valid)
    assert.equal(r.data.oneResponse, true)
    assert.equal(r.data.allowAnonymous, false)
    assert.equal(r.data.questions[0].required, true)
  })

  it('асуултгүй бол татгалзана', () => {
    const r = s.poll.safeParse({ ...valid, questions: [] })
    assert.equal(errorsOf(r).questions, 'Дор хаяж 1 асуулт оруулна уу')
  })

  it('сонголттой асуултад хоосон сонголтыг хасаад 2-оос цөөн бол татгалзана', () => {
    const r = s.poll.safeParse({ ...valid, questions: [{ ...single, options: ['Тийм', ''] }] })
    assert.equal(errorsOf(r)['questions.0.options'], 'Дор хаяж 2 сонголт оруулна уу')
  })

  it('давхардсан сонголтыг татгалзана', () => {
    const r = s.poll.safeParse({ ...valid, questions: [{ ...single, options: ['Тийм', 'Тийм'] }] })
    assert.equal(errorsOf(r)['questions.0.options'], 'Сонголт давхардсан байна')
  })

  it('текст асуултад сонголт шаардахгүй, ирсэн ч хадгалахгүй', () => {
    const r = s.poll.safeParse({
      ...valid,
      questions: [{ title: 'Санал', type: 'long', required: false, options: ['илүүдэл'] }],
    })
    assert.equal(r.success, true)
    assert.deepEqual(r.data.questions[0].options, [])
  })

  it('хариулт: асуулт бүрт optionIds эсвэл text', () => {
    const r = s.vote.safeParse({ answers: [{ questionId: '1', optionIds: ['2', '3'] }, { questionId: 4, text: 'сайн' }] })
    assert.equal(r.success, true)
    assert.deepEqual(r.data.answers[0].optionIds, [2, 3])
    assert.equal(s.vote.safeParse({ answers: [] }).success, false)
  })
})

describe('Нууц үгийн бодлого', () => {
  it('нэвтрэх үед шаардлага хангаагүй нууц үгийг татгалзана', () => {
    const r = s.login.safeParse({ email: 'admin@soh.mn', password: 'admin123' })
    const messages = r.error.issues.map((issue) => issue.message)
    assert.deepEqual(messages, [
      'Нууц үг том латин үсэг агуулсан байна',
      'Нууц үг тусгай тэмдэгт агуулсан байна',
    ])
  })

  it('нууц үг солиход нэвтрэх үеийн дүрмийг мөрдөнө', () => {
    const change = (newPassword) => s.changePassword.safeParse({ currentPassword: 'x', newPassword }).success
    assert.equal(change('Abc1!'), false) // богино
    assert.equal(change('Abcdefg1'), false) // тусгай тэмдэгтгүй
    assert.equal(change('Шинэнууц2026!'), false) // латин үсэггүй
    assert.equal(change('Shine2026!'), true)
  })

  it('нууц үг солиход зөвшөөрсөн нууц үг нэвтрэхэд мөн зөвшөөрөгдөнө (түгжигдэхгүй)', () => {
    for (const password of ['Shine2026!', 'Admin123!', 'Soh#Manager9']) {
      assert.equal(s.changePassword.safeParse({ currentPassword: 'x', newPassword: password }).success, true)
      assert.equal(s.login.safeParse({ email: 'admin@soh.mn', password }).success, true)
    }
  })
})

describe('Санал гомдол (multipart)', () => {
  it('хоосон categoryId-г undefined болгож, type-д анхдагч утга өгнө', () => {
    const r = s.complaintCreate.safeParse({ title: 'Гэрэл', content: 'Асахгүй', categoryId: '' })
    assert.equal(r.success, true)
    assert.equal(r.data.categoryId, undefined)
    assert.equal(r.data.type, 'complaint')
  })
})

describe('Жагсаалтын query', () => {
  it('limit 100-аас их бол татгалзана', () => {
    assert.equal(s.residentQuery.safeParse({ limit: '500' }).success, false)
  })

  it('хоосон хайлтыг undefined болгоно', () => {
    assert.equal(s.residentQuery.safeParse({ search: '  ' }).data.search, undefined)
  })
})
