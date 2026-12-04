/*
  Админы нууц үгийг шинэчлэх (нууц үгээ мартсан үед системийн админ ажиллуулна).
  Бүх төхөөрөмжийн нэвтрэлтийг хүчингүй болгоно.

  Ажиллуулах (backend/ хавтаст):
    npm run reset-password -- admin@soh.mn ШинэНууцҮг123
*/
import bcrypt from 'bcryptjs'
import { closePool, execute, queryOne } from '../src/config/db.js'
import { strongPassword } from '../src/validators/schemas.js'

const [email, password] = process.argv.slice(2)

if (!email || !password) {
  console.error('Хэрэглээ: npm run reset-password -- <и-мэйл> <шинэ нууц үг>')
  process.exit(1)
}

// Нэвтрэх үеийн дүрэмтэй ижил — эс бөгөөс шинэ нууц үгээр нэвтэрч чадахгүй
const check = strongPassword.safeParse(password)
if (!check.success) {
  console.error(check.error.issues.map((issue) => issue.message).join('\n'))
  process.exit(1)
}

try {
  const admin = await queryOne(`SELECT id, full_name AS fullName FROM admins WHERE email = @email`, {
    email: email.trim().toLowerCase(),
  })
  if (!admin) {
    console.error(`"${email}" и-мэйлтэй админ олдсонгүй.`)
    process.exitCode = 1
  } else {
    await execute(
      `UPDATE admins SET password_hash = @hash, updated_at = SYSUTCDATETIME() WHERE id = @id`,
      { id: admin.id, hash: await bcrypt.hash(password, 10) },
    )
    await execute(
      `UPDATE refresh_tokens SET revoked_at = SYSUTCDATETIME()
       WHERE user_type = 'admin' AND user_id = @id AND revoked_at IS NULL`,
      { id: admin.id },
    )
    console.log(`${admin.fullName} (${email})-ийн нууц үг шинэчлэгдлээ. Бүх төхөөрөмжөөс гарсан.`)
  }
} catch (err) {
  console.error('Алдаа:', err.message)
  process.exitCode = 1
} finally {
  await closePool()
}
