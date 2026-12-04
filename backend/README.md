# СӨХ сервер (backend)

Node.js + Express + MS SQL Server. Админ вебийн API (`/api/v1/*`). API-ийн бүрэн жагсаалт: [docs/server-api.html](../docs/server-api.html).

## Ажиллуулах

1. Өгөгдлийн сан үүсгэнэ (нэг удаа):

   ```bash
   sqlcmd -S .\SQLEXPRESS -E -f 65001 -i database\mssql\01_create_database.sql
   sqlcmd -S .\SQLEXPRESS -E -f 65001 -b -i database\mssql\02_schema.sql
   sqlcmd -S .\SQLEXPRESS -E -f 65001 -b -i database\mssql\03_seed.sql
   sqlcmd -S .\SQLEXPRESS -E -I -f 65001 -b -i database\mssql\04_seed_app.sql
   ```

   **Өмнө нь суулгасан өгөгдлийн санг шинэчлэх бол** дараах migration-уудыг дарааллаар нь нэг удаа ажиллуулна (өгөгдөл алдагдахгүй, дахин ажиллуулахад аюулгүй). `02_schema.sql` хүснэгтүүдийг шинээр үүсгэдэг тул одоо байгаа өгөгдлийн санд дахин ажиллуулж болохгүй.

   ```bash
   sqlcmd -S .\SQLEXPRESS -E -I -f 65001 -b -i database\mssql\05_resident_password_login.sql   # оршин суугчийн нууц үгээр нэвтрэлт
   sqlcmd -S .\SQLEXPRESS -E -I -f 65001 -b -i database\mssql\06_polls_multi_question.sql      # санал асуулга олон асуулттай
   ```

2. Тохиргоо хийнэ. Windows дээр:

   ```bash
   cd backend
   copy .env.example .env      # JWT_ACCESS_SECRET-д урт санамсаргүй утга тавина
   npm install
   ```

   macOS дээр `msnodesqlv8` native ODBC driver шаардлагагүй тул optional хамаарлыг алгасаж суулгана:

   ```bash
   cd backend
   cp .env.example .env
   npm install --omit=optional
   ```

   `.env` дотор `DB_DRIVER=tedious` (эсвэл хоосон), SQL Server-ийн hostname, `DB_USER`, `DB_PASSWORD`, `DB_PORT`-ыг тохируулна. SQL Server энэ Mac эсвэл өөр төхөөрөмжөөс холбогдох боломжтой байх шаардлагатай.

3. Серверийг асаана:

   ```bash
   npm run dev                 # http://localhost:4000, файл өөрчлөгдөхөд дахин асна
   ```

   Шалгах: http://localhost:4000/health → `{"status":"ok","db":"ok"}`

4. Вебийг асаана (`web/` хавтаст `npm run dev`). Vite `/api/*` хүсэлтийг 4000 порт руу дамжуулна.

Туршилтын админ: `admin@soh.mn` / `Admin123!`

Туршилтын оршин суугчийн и-мэйл эсвэл утас + нууц үгийн нэвтрэлт: `bold@gmail.com` эсвэл `99112233` / `Resident123!` (хөгжүүлэлтийн өгөгдөлд).

Админ нууц үгээ мартсан бол системийн админ серверийн хавтаст ажиллуулна (бүх төхөөрөмжөөс гаргана):

```bash
npm run reset-password -- admin@soh.mn NewPass2026!
```

Туршилтын оршин суугч (апп): `99112233` утсаар `POST /api/v1/auth/resident/request-otp`. `OTP_DEV_MODE=true` үед SMS явахгүй, код серверийн консолд болон хариуны `devCode` талбарт ирнэ. **Бодит орчинд `OTP_DEV_MODE=false` болгоно.**

## Өгөгдлийн сантай холбогдох

| `DB_DRIVER` | Нэвтрэлт | Хэзээ |
|---|---|---|
| `msnodesqlv8` (Windows дээрх анхдагч) | Windows нэвтрэлт, ODBC Driver 17 | Локал SQL Server Express |
| `tedious` | SQL нэвтрэлт (`DB_USER`, `DB_PASSWORD`, `DB_PORT`) | Docker, өөр компьютер. SQL Server дээр TCP болон SQL нэвтрэлтийг асаасан байх ёстой |

## Бүтэц (3 давхарга)

```
src/
├─ routes/index.js     Presentation: зам, эрх, validation
├─ controllers/        Presentation: req → service → res
├─ middlewares/        authenticate, requireRole, validate, errorHandler
├─ validators/         zod схемүүд
├─ services/           Business Logic
├─ repositories/       Data Access: parameterized SQL
├─ config/             env, MSSQL pool, транзакц
└─ utils/              token, огноо, хуудаслалт, алдаа
```

## Хэрэгжсэн хэсэг

**Админ веб (`/api/v1/*`):** нэвтрэлт, тохиргоо ба ангилал, хянах самбар, оршин суугчид, сарын төлбөр ба төлөлт, зардал, орлого, санхүүгийн тайлан, зарлал, хурал, санал асуулга, санал гомдол, мэдэгдэл.

**Оршин суугчийн апп (`/api/v1/app/*`):** OTP нэвтрэлт, апп тохиргоо, профайл, нүүр хуудас, зарлал, хурал (өөрийн орцынх), санал өгөх ба үр дүн, гомдол ба засварын хүсэлт (зурагтай), төлбөрийн түүх, зардал ба санхүүгийн тайлан, мэдэгдэл, төхөөрөмж (FCM token) бүртгэх.

Гомдлын зураг `uploads/complaints/` хавтаст хадгалагдаж `/uploads/...` замаар уншигдана.

Хараахан хийгээгүй:
- **SMS:** OTP-г бодитоор илгээх ([src/services/sms.service.js](src/services/sms.service.js)). Үйлчилгээ үзүүлэгч сонгосны дараа хэрэгжүүлнэ.
- **Push (FCM):** мэдэгдэл DB-д бичигдэж байгаа ч утсанд түлхэгдэхгүй ([src/services/push.service.js](src/services/push.service.js)). Firebase төсөл үүсгэсний дараа хэрэгжүүлнэ.
- Сарын төлбөр үүсгэх, сануулга илгээх цагийн ажил (cron), нууц үг сэргээх.
