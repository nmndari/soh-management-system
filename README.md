 # СӨХ УДИРДЛАГЫН СИСТЕМ

СӨХ-ийн өдөр тутмын үйл ажиллагааг цахимжуулах, оршин суугчид болон СӨХ-ийн удирдлагын хоорондын харилцаа холбоог сайжруулах, санхүүгийн мэдээллийн ил тод байдлыг хангах зориулалттай систем.

## 1. Төслийн танилцуулга

Тус систем нь дараах үндсэн гурван хэсгээс бүрдэнэ.

- **Веб аппликейшн (React.js):** СӨХ-ийн администратор оршин суугчдын мэдээлэл, зардал, зарлал, хурал, санал асуулга болон санал гомдлыг удирдана.
- **Гар утасны аппликейшн (Flutter):** Оршин суугчид мэдээлэл авах, мэдэгдэл хүлээн авах, санал асуулгад оролцох, санал гомдол илгээх боломжтой.
- **Сервер тал (Node.js + Express.js):** Веб болон гар утасны аппликейшний хүсэлтийг боловсруулж, бизнес логикийг хэрэгжүүлэн өгөгдлийн сантай холбож ажиллана.

## 2. Ашиглах технологиуд

| Хэсэг | Технологи |
|---|---|
| Веб интерфейс | React.js |
| Хөгжүүлэлтийн орчин | Vite |
| Програмчлалын хэл | JavaScript |
| Хуудас хоорондын шилжилт | React Router |
| Дүрс тэмдэг | Lucide React |
| Гар утасны аппликейшн | Flutter |
| Сервер тал | Node.js + Express.js |
| Өгөгдлийн сан | PostgreSQL |
| Автомат UI тест | Playwright |
| Ачааллын тест | k6 |
| Хувилбарын удирдлага | Git + GitHub |
| Тасралтгүй интеграц ба хүргэлт | GitHub Actions |

## 3. Төслийг локал орчинд ажиллуулах

### 3.1. Шаардлагатай програм хангамж

Төслийг ажиллуулахын өмнө дараах програмуудыг суулгасан байна:

- [Node.js](https://nodejs.org/)
- [Git](https://git-scm.com/)
- [Visual Studio Code](https://code.visualstudio.com/)

Суулгасан хувилбарыг шалгах:

```bash
node -v
npm -v
git --version
```

### 3.2. Төслийг татаж авах

GitHub дээр байршуулсан төслийг локал компьютерт татаж авна.

```bash
git clone <GITHUB_REPOSITORY_URL>
```

Төслийн үндсэн хавтас руу шилжих:

```bash
cd soh-management-system
```

### 3.3. Веб аппликейшнийг ажиллуулах

Веб аппликейшний хавтас руу шилжинэ.
```bash
cd web
```
Шаардлагатай сангуудыг суулгана.

```bash
npm install
```

Хөгжүүлэлтийн серверийг ажиллуулна.
```bash
npm run dev
```

Амжилттай ажилласан тохиолдолд терминал дээр дараах хаяг харагдана.

```text
http://localhost:5173/
```

Уг хаягийг веб хөтөч дээр нээж аппликейшнийг ашиглана.

**Анхаарах зүйл:** Веб аппликейшнийг анх удаа ажиллуулахдаа `npm install` командыг заавал ажиллуулна. Харин дараагийн удаа зөвхөн `npm run dev` командыг ажиллуулахад хангалттай.

## 4. Ашиглах командууд

Дараах командуудыг `web/` хавтас дотор ажиллуулна.

| Команд | Тайлбар |
|---|---|
| `npm install` | Шаардлагатай сангуудыг суулгах |
| `npm run dev` | Хөгжүүлэлтийн сервер ажиллуулах |
| `npm run build` | Веб аппликейшнийг production хувилбар болгон бүтээх |
| `npm run preview` | Бүтээсэн хувилбарыг локал орчинд шалгах |
| `npm run lint` | Кодын чанар, алдааг шалгах |
| `npm test` | Jest unit тестүүдийг ажиллуулах |

**Тайлбар:** Одоогийн веб хувилбарын зарим мэдээлэл нь туршилтын жишээ өгөгдөл бөгөөд түр хугацаанд React-ийн state ашиглан хадгалагдаж байна. Сервер талын нэвтрэлт баталгаажуулалт, API холболт болон өгөгдлийн санд хадгалах боломжуудыг дараагийн хөгжүүлэлтийн үе шатанд хэрэгжүүлнэ.

## 5. Лекц 11: Unit тест ба CI pipeline

### Тестлэсэн функц

`web/src/utils/voting.js` файл дахь `countVotes(votes)` функц нь саналын тоонуудын массивыг авч, нийт дүнг буцаадаг pure function юм.

### AAA зарчим

Бүх unit тест нь дараах AAA бүтэцтэй.

- **Arrange:** Тестийн жишиг өгөгдлийг бэлдэх.
- **Act:** `countVotes` функцийг дуудах.
- **Assert:** Буцсан үр дүн хүлээгдэж буй утгатай тэнцэж байгаа эсэхийг шалгах.

Тестүүд `web/src/utils/voting.test.js` файлд байрлана.

| Ангилал | Тестийн тохиолдол | Хүлээгдсэн үр дүн |
|---|---|---|
| Хэвийн | `[4, 7, 9]` | `20` |
| Хэвийн | `[8]` | `8` |
| Edge case | `[]` | `0` |
| Edge case | `[10, -3, 5]` | `12` |
| Edge case | `[1_000_000_000, 2_000_000_000, 500_000_000]` | `3_500_000_000` |

`countVotes` нь API, өгөгдлийн сан, эсвэл өөр гаднын сервис дуудахгүй. Иймээс энэ сонгосон функцийн тестүүдэд mock шаардлагагүй; тест нь зөвхөн тооцооллын логикийг тусгаарлан шалгана.

### Локал тест ажиллуулах

```bash
cd web
npm ci
npm test
```

### CI pipeline

GitHub Actions-ийн тохиргоо `.github/workflows/test.yml` файлд бий. `main` branch руу push хийх болон `main` руу нээсэн pull request бүр дээр дараах алхмууд автоматаар ажиллана:

1. Source code авах
2. Node.js 20 тохируулах
3. `npm ci` ашиглан dependency суулгах
4. `npm test` ажиллуулах

### CI амжилттай ажилласан нотолгоо

GitHub Actions ашиглан CI pipeline-ийн ажиллагааг туршсан. Эхний туршилтаар кодонд санаатай алдаа оруулж, Pull Request үүсгэхэд автомат тест амжилтгүй болсон. Үүний дараа алдааг засаж, шинэ commit push хийхэд GitHub Actions дахин ажиллан бүх unit тест амжилттай болсон. Ингэснээр CI pipeline нь кодын өөрчлөлтийг автоматаар шалгаж, алдааг илрүүлэх боломжтойг баталгаажуулсан.

#### Локал тест унасан үе

Локал Jest тестийн failure screenshot нь `lab11_screenshots/fail_test.png` файлд байрлана.

#### Pull Request дээр CI унасан үе

![Pull Request дээрх failed CI](lab11_screenshots/fail_pull_request.png)

#### Засварын дараах амжилттай CI

![GitHub Actions-ийн амжилттай run](lab11_screenshots/fix_fail_test_pr.png)

# Лаборатори 12: Статик шинжилгээ, эмзэг байдал илрүүлэх

Энэхүү лабораторийн ажлаар төслийн `backend` болон `web` хэсгүүдэд статик шинжилгээ (linting) хийж кодын алдаа, хэв маягийн зөрчлийг цэгцэлсэн ба `npm audit` ашиглан гуравдагч талын сангийн эмзэг байдлыг илрүүлж, эрсдэлээр ангилан засаж, CI pipeline-д нэгтгэлээ.

## Зорилго

1. **Linter ашиглах:** Код бичих явцад гардаг энгийн алдаа болон дүрмийн зөрчлийг автоматаар илрүүлж засах.
2. **Dependency scan хийх:** Төслийн ашиглаж буй сангуудад мэдэгдэж буй аюулгүй байдлын эмзэг байдал байгаа эсэхийг шалгах.
3. **Эрсдэлээр ангилах:** Илэрсэн асуудлуудыг хэр аюултайгаар нь эрэмбэлж, алийг нь яаралтай засах, алийг нь яагаад хойшлуулах төлөвлөгөө гаргах.

## Ашигласан хэрэгсэл

| Хэрэгсэл | Хувилбар | Хаана | Зориулалт |
|---|---|---|---|
| ESLint (`@eslint/js` recommended) | 9.39.1 | `web/`, `backend/` | JavaScript / React кодын алдаа ба дүрмийн шалгалт |
| `eslint-plugin-react`, `react-hooks`, `react-refresh` | 7.37.5, 5.2.0, 0.4.24 | `web/` | React hook болон компонент зөв хэрэглэгдэж буйг шалгах |
| `oxlint` (төсөлд өмнө нь байсан) | 1.94.0 | `web/` | Хурдан ажилладаг нэмэлт linter |
| `npm audit` | npm 11.19.0 | `web/`, `backend/` | Суулгасан сангуудын аюулгүй байдлын эмзэг байдлын шалгалт |

Шалгалтын түүхий гаралтууд [`lab12_static_analysis/`](lab12_static_analysis/) хавтсанд хадгалагдсан.

## Суулгалт ба тохиргоо

```bash
cd backend
npm install --save-dev eslint @eslint/js globals

cd ../web
npm install --save-dev eslint @eslint/js globals eslint-plugin-react eslint-plugin-react-hooks eslint-plugin-react-refresh
```

ESLint 9-өөс эхлэн **flat config** (`eslint.config.js`) хэлбэрийг ашигласан:
- [`backend/eslint.config.js`](backend/eslint.config.js): Node.js-ийн глобал хувьсагчид болон `eqeqeq`, `no-var`, `prefer-const`, `no-shadow`, `no-duplicate-imports`, `no-throw-literal` зэрэг дүрмүүд.
- [`web/eslint.config.js`](web/eslint.config.js): React hook-ийн дүрэм, JSX доторх хувьсагчийн хэрэглээг таних `react/jsx-uses-vars`, Jest тестийн глобал хувьсагчид.

## Статик шинжилгээ ба засвар

### Засварын өмнө

```bash
cd backend && npx eslint .
cd web && npx eslint . && npx oxlint src
```

| Шалгалт | Алдаа (error) | Анхааруулга (warning) | Гаралт |
|---|---|---|---|
| ESLint — backend | 1 | 6 | [eslint-backend-before.txt](lab12_static_analysis/eslint-backend-before.txt) |
| ESLint — web | 1 | 0 | [eslint-web-before.txt](lab12_static_analysis/eslint-web-before.txt) |
| oxlint — web | 0 | 6 | [oxlint-web-before.txt](lab12_static_analysis/oxlint-web-before.txt) |

ESLint болон oxlint хоёулаа `Expenses.jsx` дээрх `ArrowDownRight` импортыг илрүүлсэн. Давхардлыг нэг гэж тооцвол **нийт 12 асуудал** (**2 error, 10 warning**) илэрсэн.

### Илэрсэн асуудлууд ба шийдэл

| № | Файл | Ямар асуудал байсан бэ? | Хэрхэн зассан бэ? |
|---|---|---|---|
| 1 | `backend/src/repositories/transaction.repository.js` | `columns(t)` функц `t` параметр авдаг ч ашиглаагүй (`no-unused-vars`, error) | Шууд `COLUMNS` тогтмол болгосон |
| 2 | `backend/src/middlewares/errorHandler.js` | Хэрэггүй болсон `eslint-disable` тайлбар үлдсэн (warning) | Илүү тайлбарыг хасаж, Express error middleware яагаад 4 параметртэйг тайлбарласан |
| 3–7 | `backend/src/services/{announcement,complaint,meeting,poll,resident}.service.js` | Дотоод блок дахь `id` гадна талын `id`-г халхалсан (`no-shadow`, warning) | Гадна талын хувьсагчийг `newId` болгосон |
| 8 | `web/src/pages/Expenses.jsx` | `ArrowDownRight` импорт ашиглагдаагүй (`no-unused-vars`, error) | Ашиглагдаагүй импортыг устгасан |
| 9 | `web/src/pages/Dashboard.jsx` | Render бүрд `new Date()` дуудагдаж байсан (`react(purity)`, warning) | `useState(() => new Date())` болгож нэг удаа үүсгэдэг болгосон |
| 10–12 | `web/src/pages/{Residents,Expenses,Announcements,Meetings}.jsx` | `useEffect` дотор `setLoading(true)` дуудаж нэмэлт render үүсгэсэн (`react(set-state-in-effect)`, warning) | Одоогийн хүсэлтийн хариу ирсэн эсэхээр ачааллыг тооцдог болгож, шүүлтүүр солигдоход хуучин хариу шинэ хариуг дардаг (`race condition`) алдааг зассан |

### Засварын дараах үр дүн

| Шалгалт | Өмнө | Дараа | Гаралт |
|---|---|---|---|
| ESLint — backend | 1 error, 6 warning | **0** | [eslint-backend-after.txt](lab12_static_analysis/eslint-backend-after.txt) |
| ESLint — web | 1 error | **0** | [eslint-web-after.txt](lab12_static_analysis/eslint-web-after.txt) |
| oxlint — web | 6 warning | **0** | [oxlint-web-after.txt](lab12_static_analysis/oxlint-web-after.txt) |

Үүний дараа вебийн 4 unit тест болон `vite build` амжилттай ажилласан.

## Dependency scan (`npm audit`)

```bash
cd backend && npm audit
cd web && npm audit
```

### Шалгалтын өмнө

| Хэсэг | Critical | High | Moderate | Low | Гаралт |
|---|---|---|---|---|---|
| backend | 0 | 5 | 1 | 0 | [npm-audit-backend-before.txt](lab12_static_analysis/npm-audit-backend-before.txt) |
| web | 0 | 0 | 18 | 0 | [npm-audit-web-before.txt](lab12_static_analysis/npm-audit-web-before.txt) |

### Backend эмзэг байдал ба засвар

*(Тайлбар: "Тойрч гарах" гэдэг нь тавьсан хязгаарлалт эсвэл шалгалтыг давж өгөгдөл илгээхийг хэлнэ. DoS гэдэг нь тусгай хүсэлтээр сервер эсвэл санах ойг ачаалуулж удаашруулах/гацаах эрсдэл юм.)*

| Сан | Түвшин | Ямар эмзэг байдал бэ? | Шийдвэр ба үр дүн |
|---|---|---|---|
| `multer` ≤2.4.0 | **High** | Файл upload хийх үед хэмжээний хязгаар тойрох эсвэл DoS үүсгэх ([GHSA-xf7r-hgr6-v32p](https://github.com/advisories/GHSA-xf7r-hgr6-v32p)). Гомдлын зураг хүлээн авдаг тул хамгийн өндөр эрсдэлтэй | Шууд шинэчилсэн: `2.0.2 → 2.5.0` |
| `body-parser` ≤1.20.8 | **High** | Буруу хэмжээ эсвэл шахсан хүсэлтийн body-оор DoS үүсгэх ([GHSA-v422-hmwv-36x6](https://github.com/advisories/GHSA-v422-hmwv-36x6)) | `express` шинэчлэхэд хамт шинэчлэгдсэн: `1.20.3 → 1.20.9` |
| `path-to-regexp` <0.1.13 | **High** | Замын параметр боловсруулалтаар ReDoS (урт/тусгай замаар тааруулах загвар удааширч гацах) үүсгэх ([GHSA-37ch-88jc-xwx2](https://github.com/advisories/GHSA-37ch-88jc-xwx2)) | `express` шинэчлэхэд хамт шинэчлэгдсэн: `0.1.12 → 0.1.13` |
| `express` ≤4.22.2 | **High** | Дотоод сангуудын (`body-parser`, `path-to-regexp`, `qs`) эмзэг байдлыг өвлөсөн | `npm audit fix` ашиглан `4.21.2 → 4.22.3` болгосон |
| `zod` <4.6.6 | **High** | Том хэмжээтэй массивыг шалгахад санах ой дүүргэх ([GHSA-mrhx-c7xc-m3w5](https://github.com/advisories/GHSA-mrhx-c7xc-m3w5)) | Засвар нь зөвхөн 4-р хувилбарт байгаа тул `3.25 → 4.6.7` болгосон |
| `qs` ≤6.16.0 | Moderate | Query string (`?a[0]=...` зэрэг)-ийн массивын хязгаарыг тойрч DoS үүсгэх ([GHSA-w7fw-mjwx-w883](https://github.com/advisories/GHSA-w7fw-mjwx-w883)) | `express` шинэчлэхэд хамт шинэчлэгдсэн: `6.13.0 → 6.16.2` |

**`zod` 3 → 4 шилжилтийн өөрчлөлт:**
- `required_error`, `invalid_type_error` → `error` (монгол алдааны мессеж алга болохоос сэргийлсэн).
- `z.string().datetime()` → `z.iso.datetime()`.
- [`backend/test/validators.test.js`](backend/test/validators.test.js) дээр 19 unit тест нэмж, бодит HTTP хүсэлтээр validation алдааны мессеж буцаж байгааг баталгаажуулсан.

### Web эмзэг байдал ба шийдвэр

| Сан | Түвшин | Ямар эмзэг байдал бэ? | Шийдвэр |
|---|---|---|---|
| `glob` 9.0.0–14.0.1 | Moderate | Файл хайх үйлдлийг зогсоох `AbortSignal`-ийг тойрч ажиллах ([GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4)) | **Түр хүлээн зөвшөөрсөн** |
| `minimatch` 7.0.0–11.0.0 | Moderate | Тусгай glob загвараар DoS үүсгэх ([GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249)) | **Түр хүлээн зөвшөөрсөн** |
| `jest` 30 ба бусад 15 дотоод сан | Moderate | Тестийн хэрэгслийн дотор дээрх `glob`, `minimatch` сангуудыг ашигладаг | **Түр хүлээн зөвшөөрсөн** |

- Зөвхөн тестийн (`devDependency`) сангууд бөгөөд production build-д ордоггүй (`npm audit --omit=dev` → **0 эмзэг байдал**).
- `jest` 30.5.2 дээр ч засвар гараагүй, харин `npm audit fix --force` нь `jest`-ийг 29 рүү буцааж тестийн тохиргоог эвдэх эрсдэлтэй.
- Засвартай хувилбар гаргахад шинэчилнэ; түвшин нь **High** болж өсвөл CI pipeline автоматаар унагана.

### Засварын дараах audit үр дүн

| Хэсэг | Өмнө | Дараа | Гаралт |
|---|---|---|---|
| backend | 5 High, 1 Moderate | **0** | [npm-audit-backend-after.txt](lab12_static_analysis/npm-audit-backend-after.txt) |
| web (production) | 0 | **0** | [npm-audit-web-prod-after.txt](lab12_static_analysis/npm-audit-web-prod-after.txt) |
| web (dev орсон) | 18 Moderate | 18 Moderate (түр хүлээн зөвшөөрсөн) | [npm-audit-web-after.txt](lab12_static_analysis/npm-audit-web-after.txt) |

## CI-д нэгтгэх (`.github/workflows/test.yml`)

`main` руу push хийх болон pull request нээх бүрд дараах хоёр job зэрэг ажиллана:

| Job | Алхмууд |
|---|---|
| `test` (web) | `npm ci` → `npx eslint .` → `npx oxlint src` → `npm test` → `npm audit --audit-level=high` |
| `backend` | `npm ci --ignore-scripts` → `npx eslint .` → `npm test` → `npm audit --audit-level=high` |

- Node.js хувилбарыг **22** болгосон.
- `msnodesqlv8`-ийг `optionalDependencies` руу шилжүүлж, CI дээр `--ignore-scripts`-ээр суулгадаг болгосон.

## Локал дээр ажиллуулах командууд

| Хавтас | Команд | Тайлбар |
|---|---|---|
| `web/` | `npm run lint` | ESLint болон oxlint ажиллуулах |
| `backend/` | `npm run lint` | ESLint ажиллуулах |
| `backend/` | `npm test` | Validation-ийн unit тест ажиллуулах |
| `web/`, `backend/` | `npm audit` | Сангийн эмзэг байдал шалгах |
## Суулгах
npm install recharts

# Лаборатори 13: AI хэрэгсэл ашиглан код бичих, Review хийх

## 1. AI хэрэгсэл ашиглах
Энэхүү лабораторийн ажлын хүрээнд СӨХ Management System төслийн Flutter мобайл аппликейшний хөгжүүлэлтэд AI туслах хэрэгсэл болох **GitHub Copilot / Codex** ашиглав.

## 2. Даалгавар сонгох
**Сонгосон даалгавар:** Мобайл аппликейшнд и-мэйл болон нууц үгээр нэвтрэх боломж нэмэх.

Одоогийн системд хэрэглэгч утасны дугаар болон OTP код ашиглан нэвтэрдэг. Харин и-мэйл болон нууц үгээр нэвтрэх боломжийг нэмэх шаардлага тавьсан.

## 3. Ерөнхий prompt ашигласан туршилт (Муу prompt)

Эхний туршилтаар шаардлага, техникийн нөхцөл болон системийн бүтцийг нарийвчлан тодорхойлолгүйгээр дараах prompt-ийг AI-д өгсөн.

**Ашигласан prompt:**

```text
In app make login screen possible to login with mail
and password? (do not code yet)
```

**AI-ийн хариу:**
AI эхлээд төслийн одоогийн нэвтрэлтийн ажиллагаа болон холбогдох кодыг шинжилсэн. Үүний үр дүнд:

- Flutter аппликейшн одоогоор оршин суугчдыг утасны дугаар болон OTP кодоор нэвтрүүлж байгааг тодорхойлсон.
- Backend системд администратор хэрэглэгчдэд зориулсан и-мэйл болон нууц үгээр нэвтрэх боломж аль хэдийн байгааг илрүүлсэн.
- Харин оршин суугч хэрэглэгчдэд зориулсан и-мэйл болон нууц үгийн нэвтрэлт Backend талд одоогоор дэмжигдээгүй байгааг тайлбарласан.
- Иймээс ямар төрлийн хэрэглэгчид (администратор эсвэл оршин суугч) зориулж шинэ нэвтрэлтийн боломж нэмэхээс хамаарч хэрэгжүүлэлтийн шийдэл өөр байхыг анхааруулсан.

AI нь код өөрчлөхгүйгээр одоогийн системийн боломж, хязгаарлалтыг тайлбарласан.

**Эхний туршилтын дүгнэлт:**

Ерөнхий prompt нь шаардлагыг бүрэн тодорхойлоогүй тул AI-аас шууд хэрэгжүүлэлтийн шийдэл авах боломжгүй байв. Гэсэн хэдий ч AI төслийн одоогийн кодыг шинжилж, Backend болон Frontend талын боломжийн ялгааг тодорхойлсон. Энэ нь prompt-д системийн бүтэц, хэрэглэгчийн төрөл, функционалын шаардлагыг тодорхой тусгах шаардлагатайг харуулж байна.

## 4. Сайжруулсан prompt ашигласан туршилт (Сайн prompt)

Эхний туршилтын үр дүнд prompt-д төслийн бүтэц, функционалын шаардлага болон техникийн нөхцөлийг тодорхой зааж өгөх шаардлагатай гэж үзсэн. Иймээс хоёр дахь туршилтаар илүү нарийвчилсан prompt ашиглав.

**Ашигласан prompt:**

```text
I am developing a СӨХ Management System using Flutter
for the mobile application and a backend API for authentication.

I want to introduce email and password login functionality.

Before making any code changes, perform a detailed
analysis of the existing authentication implementation.

Requirements:
1. Inspect the current phone number and OTP login flow.
2. Identify the authentication services, API endpoints,
   session management, and related UI files.
3. Determine whether email/password authentication
   is already supported by the backend.
4. Distinguish between administrator and resident authentication.
5. Identify which parts can be implemented using the
   existing backend and which require backend modifications.
6. Explain potential security concerns, including password
   handling, token storage, and input validation.

Do not modify any files or generate implementation code yet.

Return:
- Existing authentication architecture.
- Relevant files and API endpoints.
- Missing functionality.
- Potential risks and recommended implementation approach.
```

### 4.1. AI-ийн өгсөн хариу, шинжилгээ

AI нь төслийн одоогийн кодын бүтэц болон нэвтрэлтийн ажиллагааг дэлгэрэнгүй шинжилж дараах үр дүнг гаргасан.

**1. Одоогийн authentication архитектур**

Систем нь администратор болон оршин суугч хэрэглэгчдэд зориулсан хоёр өөр нэвтрэлтийн механизмтай болохыг тодорхойлсон.

- **Administrator:** И-мэйл болон нууц үгээр нэвтэрдэг.
- **Resident:** Утасны дугаар болон OTP кодоор нэвтэрдэг.

Flutter мобайл аппликейшн нь одоогоор зөвхөн оршин суугчийн нэвтрэлтийн урсгалыг ашиглаж байна. Харин Web аппликейшнд администраторын и-мэйл, нууц үгийн нэвтрэлт хэрэгжсэн байна.

**2. Холбогдох файлуудыг тодорхойлсон**

AI нь нэвтрэлтийн ажиллагаанд оролцож буй Frontend болон Backend файлуудыг үүргээр нь ангилсан.

| Хэсэг | Холбогдох файлууд |
|---|---|
| Flutter эхлүүлэх болон дэлгэц хооронд шилжих | `main.dart`, `app.dart` |
| Нэвтрэлтийн UI болон хүсэлт | `login_screen.dart`, `auth_service.dart` |
| API болон session удирдлага | `api_client.dart`, `session_store.dart`, `resident_profile.dart` |
| Backend API болон authentication | `index.js`, `schemas.js`, `auth.controller.js`, `auth.service.js` |
| Хэрэглэгч болон token удирдлага | `admin.repository.js`, `resident.repository.js`, `refreshToken.repository.js`, `tokens.js`, `auth.js` |
| Database болон Web нэвтрэлт | `02_schema.sql`, `login.jsx`, `auth.js`, `api.js` |

**3. API endpoint-уудыг шинжилсэн**

AI нь Backend-д ашиглагдаж буй API endpoint-уудыг тодорхойлж, зориулалтыг нь тайлбарласан.

| API endpoint | Зориулалт |
|---|---|
| `POST /api/v1/auth/admin/login` | Администраторын и-мэйл, нууц үгийн нэвтрэлт |
| `POST /api/v1/auth/resident/request-otp` | Оршин суугчид OTP код илгээх |
| `POST /api/v1/auth/resident/verify-otp` | OTP код баталгаажуулах |
| `POST /api/v1/auth/refresh` | Refresh token шинэчлэх |
| `POST /api/v1/auth/logout` | Системээс гарах |
| `GET /api/v1/auth/me` | Нэвтэрсэн администраторын мэдээлэл авах |

Мөн `/app/*` API-ууд оршин суугчийн эрхтэй token шаарддаг болохыг тодорхойлсон.

**4. Дутуу байгаа функционалыг илрүүлсэн**

AI-ийн шинжилгээгээр оршин суугчдад зориулсан и-мэйл болон нууц үгийн нэвтрэлт Backend талд бүрэн хэрэгжээгүй байна.

Илэрсэн дутагдлууд:

- Resident хүснэгтэд нууц үгийн hash хадгалах талбар байхгүй.
- Оршин суугчийн и-мэйл заавал байх шаардлагагүй бөгөөд давхардсан байж болохоор байна.
- Resident email/password login API endpoint байхгүй.
- Нууц үг үүсгэх, солих болон сэргээх үйлдэл байхгүй.
- Flutter-ийн `ResidentProfile` загварт и-мэйл хадгалах талбар байхгүй.

Иймээс зөвхөн Flutter талын нэвтрэлтийн UI-г өөрчлөхөд хангалтгүй бөгөөд Backend талд нэмэлт хөгжүүлэлт шаардлагатай гэж дүгнэсэн.

**5. Аюулгүй байдлын асуудлуудыг тодорхойлсон**

AI нь дараах аюулгүй байдлын эрсдэлүүдийг илрүүлж, анхаарах шаардлагатайг зөвлөсөн.

- **Transport security:** Нууц үгийг зөвхөн HTTPS холболтоор дамжуулах.
- **Password handling:** Нууц үгийг энгийн текстээр хадгалахгүй, логт бичихгүй байх.
- **Email uniqueness:** И-мэйл хаягийг баталгаажуулж, давхардалгүй байлгах.
- **Validation:** Frontend болон Backend талд өгөгдлийн шалгалт хийх.
- **Brute-force protection:** Нэвтрэх оролдлогын тоог хязгаарлах.
- **Role boundaries:** Администратор болон оршин суугчийн эрхийг тусгаарлах.
- **Development shortcuts:** Туршилтын OTP болон demo нэвтрэлтийн боломжийг production орчинд идэвхгүй байлгах.

**6. AI-ийн санал болгосон шийдэл**

AI нь одоо байгаа оршин суугчийн нэвтрэлтийн урсгалыг хэвээр хадгалж, и-мэйл болон нууц үгийн нэвтрэлтийг тусдаа функционал болгон нэмэхийг зөвлөсөн.

Үүний тулд:

1. Backend талд оршин суугчийн нууц үгийн hash хадгалах боломж нэмэх.
2. Баталгаажсан, давхардалгүй и-мэйл хаяг ашиглах.
3. Resident email/password login API endpoint шинээр нэмэх.
4. Нууц үг үүсгэх болон сэргээх механизмыг хэрэгжүүлэх.
5. Flutter талд и-мэйл, нууц үгийн талбар болон нэвтрэлтийн UI нэмэх.
6. Одоо байгаа `AuthService`, `SessionStore` болон Resident dashboard урсгалыг дахин ашиглах.

### 4.2. Сайжруулсан prompt-ийн үр дүнгийн дүгнэлт

Сайжруулсан prompt ашигласнаар AI нь зөвхөн ерөнхий зөвлөгөө өгөхөөс гадна төслийн бодит кодын бүтэц, холбогдох файлууд, API endpoint, өгөгдлийн сангийн бүтэц болон authentication урсгалыг нарийвчлан шинжилсэн.

Мөн администратор болон оршин суугчийн нэвтрэлтийн ялгааг тодорхойлж, зөвхөн Frontend талд өөрчлөлт хийхэд хангалтгүй болохыг илрүүлсэн. Үүнээс гадна нууц үгийн хадгалалт, и-мэйл баталгаажуулалт, token болон хэрэглэгчийн эрхийн аюулгүй байдлын асуудлуудыг тодорхойлсон.

Энэ туршилтаар AI-д тодорхой контекст, шаардлага, хязгаарлалт болон хүлээгдэж буй үр дүнг зааж өгөх нь илүү нарийвчлалтай, хэрэгжүүлэх боломжтой хариулт авахад чухал нөлөөтэй болохыг харуулсан.

**Тэмдэглэл:** Энэ туршилтаар AI-д зөвхөн шинжилгээ хийх даалгавар өгсөн бөгөөд кодын файлд өөрчлөлт оруулаагүй.

### 4.3. Ерөнхий болон дэлгэрэнгүй prompt-ийн харьцуулалт

| Харьцуулах зүйл | Ерөнхий prompt | Дэлгэрэнгүй prompt |
|---|---|---|
| Өгсөн мэдээлэл | Нэвтрэх аргыг и-мэйл, нууц үг болгох хүсэлт ба код бичихгүй гэсэн хязгаарлалт өгсөн. Хэрэглэгчийн төрөл, шалгах файлууд, хариуны бүтэц тодорхойгүй байв. | Систем Flutter болон backend API ашигладаг контекст өгч, одоогийн OTP урсгал, endpoint, session, хэрэглэгчийн role, backend-ийн боломж, аюулгүй байдлыг шалгахыг заасан. Хариуны хэсгүүдийг мөн нэрлэсэн. |
| AI-ийн хариу | Одоогийн урсгалыг шалгаж, resident OTP ба admin email/password ялгаатайг хэлсэн. Хэрэглэгч аль role-д зориулж байгааг тодруулах шаардлагатайг онцолсон. | Файлууд, endpoint-ууд, token/session хадгалалт, resident болон admin эрхийн ялгаа, resident password login-д дутуу байгаа backend ба database дэмжлэг, эрсдэл болон хэрэгжүүлэх дарааллыг бүтэцтэй тайлбарласан. |
| Үр дүнгийн ялгаа | Боломжтой эсэх болон гол эргэлзээг ерөнхий түвшинд тогтоосон. | Дараагийн хөгжүүлэлтийн ажлыг төлөвлөхөд ашиглаж болохуйц, шалгаж болох тодорхой жагсаалт гарсан. |

Хоёр prompt хоёулаа код өөрчлөхгүй байхыг заасан тул AI код бичээгүй. Сайжруулсан prompt нь AI-д хэрэгжүүлэлт хийлгэх prompt биш, харин анализыг илүү бүрэн, шалгаж болохоор гаргуулах prompt байсан.

## 5. AI ашиглан код бичүүлэх

Сайжруулсан prompt ашиглан системийн нэвтрэлтийн функционалтай холбоотой жижиг хэмжээний хөгжүүлэлтийн ажил сонгож, AI-аар email validation функц боловсруулав.

**AI-д өгсөн prompt:**

```text
I am developing a СӨХ Management System using Flutter.

Implement an email validation function in Dart.

Requirements:
1. Create a pure function named validateEmail(String email).
2. Return an error message if the email is empty.
3. Return an error message if the email format is invalid.
4. Return null if the email is valid.
5. Trim leading and trailing whitespace before validation.
6. Do not modify the existing authentication flow.
7. Do not modify any unrelated files.

Write the implementation and corresponding unit tests.

Before making changes, explain which files you intend to create or modify.
```

### 5.1. AI-ийн үүсгэсэн файлууд

AI дараах хоёр файлыг үүсгэсэн.

| Файл | Зориулалт |
|---|---|
| `lib/validators/email_validator.dart` | Email validation функц |
| `test/validators/email_validator_test.dart` | Unit test |

`validateEmail(String email)` функц нь:
- Хоосон утгыг шалгах.
- Email форматыг Regex ашиглан шалгах.
- Эхлэл болон төгсгөлийн зайг арилгах.
- Зөв email хаягт `null` буцаах.
- Алдаатай email хаягт Монгол хэлээр алдааны мэдээлэл буцаах.

### 5.2. Эхний Unit Test-ийн үр дүн

Эхний хувилбарын тестийг дараах командаар ажиллуулж, бүх тест амжилттай болсныг шалгав.

```bash
cd soh_app
flutter test test/validators/email_validator_test.dart
```

- Нийт тест: 5
- Амжилттай: 5
- Амжилтгүй: 0

Мөн одоо байгаа authentication flow болон бусад файлуудад өөрчлөлт оруулаагүй.

## 6. AI-аар кодын Review хийлгэх

AI-аар үүсгэсэн кодыг дахин шалгуулахын тулд дараах prompt ашиглав.

**Ашигласан prompt:**

```text
Perform a critical code review of the newly implemented
validateEmail(String email) function and its unit tests.

Do not modify any files.

Review the implementation against these criteria:
1. Empty and whitespace-only input.
2. Common email formats.
3. Leading and trailing whitespace.
4. Incorrectly accepted invalid email addresses.
5. Unit test coverage.
6. Missing edge cases.

Identify potential issues and provide specific examples
and recommendations.
```

### 6.1. Review-ийн үр дүн

Review-ээр дараах асуудал, хязгаарлалтууд илэрсэн.

| № | Олдсон асуудал | Жишээ / шалтгаан | Засвар |
|---|---|---|---|
| 1 | Нийт уртын хязгаар байгаагүй | Backend-ийн resident email талбар 150 тэмдэгтээр хязгаарлагддаг. Frontend helper урт хаягийг хүчинтэй гэж үзэж болох байв. | Trim хийсний дараах нийт уртыг 150-аас хэтрэхгүй болгож, 150 болон 151 тэмдэгтийн тест нэмсэн. |
| 2 | Local-part-ийн уртын хязгаар байгаагүй | Жишээ нь 65 тэмдэгттэй local-part нь бусад regex нөхцөлийг хангаж байсан. | Local-part-ийг 64 тэмдэгтээр хязгаарлаж, 64 ба 65 тэмдэгтийн заагийг тестэлсэн. |
| 3 | Хэвийн болон алдаатай форматын тест цөөн байсан | Эхний багцад `name@example..com` байсан ч local-part-ийн эхлэл/төгсгөлийн болон дараалсан цэг, давхар `@`, domain-ийн зураас, `+tag`, subdomain-ийн жишээ дутуу байв. | Эдгээр алдаатай жишээ болон `first.last+tag@sub.example.com` зэрэг хэвийн хаягийг тестэд нэмсэн. |

**Форматын хамрах хүрээ:** Regex нь түгээмэл ASCII local-part болон цэгтэй domain хаягийг шалгана. RFC-ийн quoted local-part (`"first last"@example.com`) болон олон улсын тэмдэгттэй local-part-ийг дэмжихгүй. Энэ жижиг даалгаварт түгээмэл интернет email хаягийг зорьсон бөгөөд DNS-д бүртгэлтэй эсэхийг шалгахгүй; шаардлага өөрчлөгдвөл форматын бодлогыг тусад нь шийдэх хэрэгтэй.

### 6.2. Review-ийн дүгнэлт

Эхний 5 тест амжилттай болсон нь үндсэн нөхцөлүүд ажиллаж байгааг харуулсан боловч уртын зааг болон олон төрлийн формат хамрагдаагүй байв. Review-ийн дараа нийт болон local-part-ийн уртыг хязгаарлаж, тестийн хамрах хүрээг нэмэгдүүлсэн. Backend-ийн 150 тэмдэгтийн хязгаар нь resident-ийн email талбарт хамаарах бөгөөд одоогоор resident email/password login endpoint байхгүйг мөн ялгаж тэмдэглэв.

## 7. Кодын сайжруулалт ба дахин тест хийх

Review-ийн дагуу дараах өөрчлөлтийг хийв.

- Trim хийсний дараах нийт email уртыг 150, local-part уртыг 64 тэмдэгтээр хязгаарлав.
- Зөв subdomain, `+tag`, local-part-ийн цэгийн дүрэм, domain-ийн зураас болон уртын заагийг тестлэв.
- Одоо байгаа authentication flow-д өөрчлөлт оруулаагүй.

### 7.1. Дахин тест хийх үр дүн

Засварласан кодыг Flutter unit test-ээр шалгав.

```bash
cd soh_app
flutter test test/validators/email_validator_test.dart
```

- Нийт тестийн тохиолдол: **9**
- Амжилттай: **9**
- Амжилтгүй: **0**

### 7.2. Эцсийн засварласан хувилбар

Эцсийн хэрэгжүүлэлт `soh_app/lib/validators/email_validator.dart` файлд, тестүүд `soh_app/test/validators/email_validator_test.dart` файлд байна.

```dart
const _maxEmailLength = 150;
const _maxLocalPartLength = 64;

final _emailPattern = RegExp(
  r"^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*@"
  r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
  r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$',
);

String? validateEmail(String email) {
  final trimmedEmail = email.trim();
  if (trimmedEmail.isEmpty) return 'И-мэйл хаягаа оруулна уу.';
  if (trimmedEmail.length > _maxEmailLength) {
    return 'И-мэйл хаяг 150 тэмдэгтээс уртгүй байна.';
  }

  final atIndex = trimmedEmail.indexOf('@');
  if (atIndex > _maxLocalPartLength || !_emailPattern.hasMatch(trimmedEmail)) {
    return 'И-мэйл хаяг буруу байна.';
  }
  return null;
}
```

# Лаборатори 13: Prometheus ба Grafana ашиглан хяналтын самбар хийх

Энэхүү лабораторийн ажлаар **СӨХ Backend** системийн ажиллагаа, хурд болон алдааг шууд хянах самбар хийсэн. Үүний тулд **Prometheus**, **Grafana** хоёр программыг Docker ашиглан ажиллуулсан.

---

## 1. Эдгээр программууд яг юу хийдэг вэ?

* **Prometheus (`:9090`) — Мэдээлэл цуглуулагч:** Backend сервер рүү 5 секунд тутам хандаж, хэдэн хүн хандаж байна, хэр хурдан хариу өгч байна зэрэг тоон мэдээллийг цуглуулж хадгална. Мөн ачаалал хэт ихэсвэл анхааруулга (alert) өгнө.
* **Grafana (`:3001`) — Дэлгэц дээр зураг болгож харуулагч:** Prometheus-ийн цуглуулсан тоонуудыг хүний нүдэнд ойлгомжтой график, хүснэгт болгож харуулна.

**Ажиллах зарчим:**
`Backend сервер` ➔ *(5 сек тутам мэдээлэл авна)* ➔ `Prometheus` ➔ *(график болгож харуулна)* ➔ `Grafana дэлгэц`

---

## 2. Зорилго

1. Prometheus, Grafana хоёрыг Docker ашиглан компьютер дээрээ асаах.
2. Backend аппликейшнаас ажиллагааны мэдээлэл (metrics) гаргаж Prometheus-тэй холбох.
3. Grafana дээр хяналтын самбар хийж, хиймэл ачаалал өгөөд график хэрхэн өөрчлөгдөхийг шалгах.

---

## 3. Файлуудын бүтэц

```text
monitoring/
├── docker-compose.yml                 # Prometheus, Grafana хоёрыг зэрэг асаах тохиргоо
├── up.sh                              # Windows болон WSL-ийн сүлжээг холбож асаах файл
├── load-test.mjs                      # Сервер рүү олон хүсэлт зэрэг явуулж шалгах тест
├── .env.example                       # Grafana-гийн нууц үг бичих загвар файл
├── prometheus/
│   ├── prometheus.yml                 # Backend-ээс 5 сек тутам мэдээлэл татах тохиргоо
│   └── alert.rules.yml                # Анхааруулга өгөх 3 дүрэм
└── grafana/
    ├── provisioning/                  # Grafana асах үед самбарыг автоматаар бэлэн болгох тохиргоо
    └── dashboards/soh-backend.json    # 9 төрлийн график бүхий хяналтын самбар
backend/src/middlewares/metrics.js     # Backend-ээс мэдээлэл цуглуулж гаргах код
lab13_monitoring/                      # Дэлгэцийн зураг (screenshot) болон тестийн үр дүн
```

---

## 4. Хэрхэн ажиллуулах вэ?

Backend нь Windows дээрх өгөгдлийн сантай шууд холбогддог тул Docker дотор биш, компьютер дээрээ шууд асаана. Харин Prometheus, Grafana хоёр нь Docker дотроос backend руу хандаж мэдээллээ авна.

```bash
# 1. Backend серверийг асаах
cd backend && npm run dev                   # http://localhost:4000/metrics

# 2. Grafana-гийн нууц үгийг тохируулах (кодонд нууц үг хадгалахгүйн тулд)
cp monitoring/.env.example monitoring/.env  # .env файл дотор нууц үгээ бичнэ

# 3. Prometheus ба Grafana-г асаах
cd monitoring && ./up.sh                    # эсвэл: docker compose up -d

# 4. Хиймэл ачаалал өгч шалгах (2 минутын турш олон хүсэлт явуулна)
node monitoring/load-test.mjs --duration 120 --concurrency 10
```

| Программ | Орох хаяг | Юу харах вэ? |
| :--- | :--- | :--- |
| **Backend Metrics** | `http://localhost:4000/metrics` | Серверээс гарч буй түүхий тоон мэдээллүүд |
| **Prometheus** | `http://localhost:9090` | Холболт хэвийн эсэх (`/targets`), анхааруулгууд (`/alerts`) |
| **Grafana** | `http://localhost:3001` | 9 графиктай хяналтын самбар |

---

## 5. Юу хийсэн бэ?

### 1) Backend-ээс мэдээлэл гаргах (`metrics.js`)
Backend дээр ирж буй хүсэлт бүрийг тоолдог код нэмсэн. Үүнд:
* **Нийт хүсэлтийн тоо:** Хэдэн удаа хандалт ирснийг тоолно.
* **Хариу өгөх хугацаа:** Хүсэлт бүрт хэдэн миллисекунд зарцуулсныг хэмжинэ.
* **Санах ой ба CPU:** Сервер хэр их RAM ашиглаж байгааг хянана.

*Анхаарсан зүйл:* `/complaints/1`, `/complaints/2` гэх мэт дугаар бүрийг тусад нь тоолбол санах ой дүүрэх тул `/complaints/:id` гэж нэгтгэж тоолсон.

### 2) Grafana хяналтын самбар (9 график)
Графикуудыг гараар нэг бүрчлэн зуралгүй, файлаас шууд уншдаг (`provisioning`) болгосон тул асаахад шууд бэлэн гарч ирнэ. Самбар дээр дараах 9 зүйл харагдана:
1. **Сервер төлөв:** Ажиллаж байна уу, унтарсан уу.
2. **Хүсэлтийн хурд:** Секундэд хэдэн хүсэлт ирж байна.
3. **Нийт хүсэлт:** Нийт хэдэн хүсэлт орж ирсэн бэ.
4. **Хариу өгөх дээд хугацаа (p95):** Хэрэглэгчдийн 95% нь хэр хурдан хариу авч байна.
5. **Алдааны хувь:** Нийт хүсэлтийн хэдэн хувь нь алдаа заасан бэ.
6. **Хандалт ихтэй хэсгүүд:** Аль хуудас/API руу хамгийн их хандаж байна.
7. **Хурдны харьцуулалт:** Дундаж хурд болон хамгийн удаан уншсан хугацаа.
8. **Хариуны төрөл:** Амжилттай (200) болон эрхгүй (401) хүсэлтүүдийн тоо.
9. **Санах ой (RAM):** Программ хэр их санах ой эзэлж байна.

### 3) Анхааруулгын дүрэм (Alert)
Системд асуудал гарвал мэдэгдэх 3 дүрэм оруулсан:
* **`SohHighRequestRate`:** Секундэд 5-аас олон хүсэлт 15 секунд тасралтгүй ирвэл анхааруулна.
* **`SohSlowResponses`:** Хариу өгөх хугацаа 0.5 секундээс удааширвал анхааруулна.
* **`SohBackendDown`:** Backend сервер унтарвал шууд мэдэгдэнэ.

---

## 6. Туршилт ба Үр дүн

`load-test.mjs` файлаар 2 минутын турш сервер рүү зориуд ачаалал өгч шалгасан.
* **Нийт явуулсан хүсэлт:** 33,047 (секундэд дунджаар 275 хүсэлт)
* **Хариу өгсөн хурд:** Ихэнх хүсэлт 11–28 миллисекунд буюу маш хурдан ажилласан.

**Үр дүн:**
1. Секундэд ирэх хүсэлтийн тоо 5-аас давсан тул **`SohHighRequestRate`** анхааруулга улаан болж ажилласан (`FIRING`).
2. Grafana дээрх графикууд тэр дорхноо өөрчлөгдөж, ачаалал ихэссэнийг бодитоор харуулсан.

![Prometheus alerts](lab13_monitoring/prometheus-alerts.png)

![Grafana dashboard ачааллын үед](lab13_monitoring/grafana-dashboard.png)

* **Сервер (`Ажиллаж байна`):** Их ачаалал ирсэн ч сервер унтралгүй хэвийн ажилласан.
* **Хүсэлтийн хурд (`126.21 req/s`):** Яг тэр агшинд секундэд дунджаар 126 хүсэлт орж ирж байсныг харуулна.
* **Нийт хүсэлт (`41K`):** Сүүлийн 15 минутын хугацаанд сервер дээр нийт ~41,000 хүсэлт ирсэн (үүнд 2 минутын туршилтын 33,047 хүсэлт болон өмнөх хандалтууд багтсан).
* **p95 хариу өгөх хугацаа (`9.423 ms`):** Нийт хүсэлтүүдийн 95%-д нь 9.4 миллисекунд буюу нүд ирмэхийн зуур маш хурдан хариу өгсөн.
* **Алдааны хувь (`27.8%`):** Энэ нь сервер эвдэрсэн алдаа биш юм. Ачааллын тест зориуд нэвтрэх эрхгүй (токенгүй) хүсэлт илгээж `401` хариу авсны хувь юм.
* **Доод талын 4 график:**
  * **Зүүн дээд:** Аль хаяг (`route`) руу хэр их хүсэлт орсныг харуулна.
  * **Баруун дээд:** Хариу өгөх хурд ачааллын үед хэрхэн тогтворжсоныг харуулна.
  * **Зүүн доод:** Амжилттай (`200` - ногоон) болон зөвшөөрөлгүй (`401` - улбар шар) хүсэлтүүдийн харьцааг харуулна.
  * **Баруун доод:** Ачааллын үед Node.js-ийн санах ойн хэрэглээ гэнэт өсөөгүй бөгөөд event loop lag нь 16–24 ms орчимд тогтвортой байсан нь сервер ачааллыг гацалгүй дааж байгааг харуулна.
## 7. Дүгнэлт

* Үндсэн кодыг өөрчлөхгүйгээр серверийн хурд, ачаалал, алдааг хянах боломжтой болсон.
* Бүх тохиргоо файл хэлбэрээр хадгалагдсан тул өөр компьютер дээр хуулаад асаахад шууд ажиллана.
* **Цаашид:** Анхааруулга (alert) ажиллах үед и-мэйл эсвэл Slack руу шууд зурвас ирдэг болгож сайжруулах боломжтой.
