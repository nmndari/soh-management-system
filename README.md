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

## 6. Лаборатори 12: Статик шинжилгээ, эмзэг байдал илрүүлэх

### Зорилго

1. Linter тохируулж, кодын стиль болон алдааг автоматаар илрүүлэх.
2. Dependency scanning ашиглан гуравдагч талын сангийн эмзэг байдлыг олох.
3. Илэрсэн асуудлыг ач холбогдлоор нь ангилж, засах төлөвлөгөө гаргах.

### Ашигласан хэрэгсэл

| Хэрэгсэл | Хувилбар | Хаана |
|---|---|---|
| ESLint (`@eslint/js` recommended) | 9.39.1 | `web/`, `backend/` |
| eslint-plugin-react, react-hooks, react-refresh | 7.37.5, 5.2.0, 0.4.24 | `web/` |
| oxlint (төсөлд өмнө нь байсан) | 1.94.0 | `web/` |
| npm audit | npm 11.19.0 | `web/`, `backend/` |

Бүх гаралтын файл [`lab12_static_analysis/`](lab12_static_analysis/) хавтсанд байна.

### Алхам 1–2. Linter суулгаж, тохиргоо үүсгэх

```bash
cd backend
npm install --save-dev eslint @eslint/js globals

cd ../web
npm install --save-dev eslint @eslint/js globals eslint-plugin-react eslint-plugin-react-hooks eslint-plugin-react-refresh
```

ESLint 9-өөс эхлэн `.eslintrc` хуучирсан тул тохиргоог шинэ **flat config** хэлбэрээр `eslint.config.js` файлд бичсэн:

- [`backend/eslint.config.js`](backend/eslint.config.js): `js.configs.recommended` суурь багц, Node орчны глобал хувьсагчид, нэмэлт дүрмүүд (`eqeqeq`, `no-var`, `prefer-const`, `no-shadow`, `no-duplicate-imports`, `no-throw-literal`).
- [`web/eslint.config.js`](web/eslint.config.js): суурь багц, React hook-ийн дүрмүүд, JSX доторх хувьсагчийн хэрэглээг таних `react/jsx-uses-vars`, Jest тестийн глобал хувьсагчид.

### Алхам 3. Linter ажиллуулах (засварын өмнө)

```bash
cd backend && npx eslint .
cd web && npx eslint . && npx oxlint src
```

| Шалгалт | Алдаа (error) | Анхааруулга (warning) | Гаралт |
|---|---|---|---|
| ESLint — backend | 1 | 6 | [eslint-backend-before.txt](lab12_static_analysis/eslint-backend-before.txt) |
| ESLint — web | 1 | 0 | [eslint-web-before.txt](lab12_static_analysis/eslint-web-before.txt) |
| oxlint — web | 0 | 6 | [oxlint-web-before.txt](lab12_static_analysis/oxlint-web-before.txt) |

ESLint болон oxlint хоёулаа `ArrowDownRight` импортыг илрүүлсэн. Давхардлыг нэг гэж тооцвол **нийт 13 асуудал** илэрсэн.

### Алхам 4. Илэрсэн асуудлыг засах

| № | Файл | Дүрэм | Асуудал | Хэрхэн зассан |
|---|---|---|---|---|
| 1 | `backend/src/repositories/transaction.repository.js` | `no-unused-vars` (error) | `columns(t)` функцийн `t` параметр ашиглагдаагүй | Функцийг `COLUMNS` тогтмол болгосон |
| 2 | `backend/src/middlewares/errorHandler.js` | Unused eslint-disable (warning) | Шаардлагагүй `eslint-disable` тайлбар | Хасаж, Express-ийн алдааны middleware яагаад 4 параметртэйг тайлбарласан |
| 3–7 | `backend/src/services/{announcement,complaint,meeting,poll,resident}.service.js` | `no-shadow` (warning) | Транзакц доторх `id` гадна талын `id`-г халхалж байсан | Гадна талын хувьсагчийг `newId` болгосон |
| 8 | `web/src/pages/Expenses.jsx` | `no-unused-vars` (error) | `ArrowDownRight` импорт ашиглагдаагүй | Импортыг хассан |
| 9 | `web/src/pages/Dashboard.jsx` | `react(purity)` (warning) | Render бүрт `new Date()` дуудагдаж байсан | `useState(() => new Date())` болгож нэг удаа үүсгэдэг болгосон |
| 10–13 | `web/src/pages/{Residents,Expenses,Announcements,Meetings}.jsx` | `react(set-state-in-effect)` (warning) | `useEffect` дотор `setLoading(true)`-г шууд дуудаж нэмэлт render үүсгэж байсан | Ачааллын төлвийг "хариу нь ирсэн хүсэлт" одоогийнхтой таарч байгаагаар тооцдог болгосон. Мөн шүүлтүүр солигдоход хуучин хүсэлтийн хариуг хаядаг (`cancelled`) болгосон. Ингэснээр хайлтыг хурдан бичих үед хуучин хариу шинэ хариуг дардаг байсан алдаа давхар засагдсан |

**Засварын дараах үр дүн:**

| Шалгалт | Өмнө | Дараа | Гаралт |
|---|---|---|---|
| ESLint — backend | 1 error, 6 warning | **0** | [eslint-backend-after.txt](lab12_static_analysis/eslint-backend-after.txt) |
| ESLint — web | 1 error | **0** | [eslint-web-after.txt](lab12_static_analysis/eslint-web-after.txt) |
| oxlint — web | 6 warning | **0** | [oxlint-web-after.txt](lab12_static_analysis/oxlint-web-after.txt) |

Засварын дараа вебийн unit тест (4/4) болон `vite build` амжилттай ажилласан.

### Алхам 5. Dependency scan (`npm audit`)

```bash
cd backend && npm audit
cd web && npm audit
```

| Хэсэг | Critical | High | Moderate | Low | Гаралт |
|---|---|---|---|---|---|
| backend | 0 | 5 | 1 | 0 | [npm-audit-backend-before.txt](lab12_static_analysis/npm-audit-backend-before.txt) |
| web | 0 | 0 | 18 | 0 | [npm-audit-web-before.txt](lab12_static_analysis/npm-audit-web-before.txt) |

### Алхам 6. Үр дүнг ангилж, засах

**Backend**

| Сан | Түвшин | Эмзэг байдал | Шийдвэр | Үр дүн |
|---|---|---|---|---|
| `multer` ≤2.4.0 | **High** | Олон төрлийн DoS, файлын хэмжээний хязгаарыг тойрох (9 advisory, жишээ нь [GHSA-xf7r-hgr6-v32p](https://github.com/advisories/GHSA-xf7r-hgr6-v32p)) | Шууд шинэчилнэ. Оршин суугчдын гомдлын зураг хүлээн авахад ашиглагддаг тул хамгийн өндөр эрсдэлтэй | 2.0.2 → **2.5.0** |
| `body-parser` ≤1.20.8 | **High** | Буруу хэмжээ болон шахсан body-оор DoS ([GHSA-v422-hmwv-36x6](https://github.com/advisories/GHSA-v422-hmwv-36x6)) | `express`-ийн дотоод сан. `express`-ийг шинэчилнэ | 1.20.3 → **1.20.9** |
| `path-to-regexp` <0.1.13 | **High** | Олон параметртэй замаар ReDoS ([GHSA-37ch-88jc-xwx2](https://github.com/advisories/GHSA-37ch-88jc-xwx2)) | `express`-ийн дотоод сан | 0.1.12 → **0.1.13** |
| `express` ≤4.22.2 | **High** (дээрх сангуудаас) | Эмзэг дотоод сан ашигладаг | `npm audit fix` | 4.21.2 → **4.22.3** |
| `zod` <4.6.6 | **High** | Том хэмжээтэй массивыг шалгахад санах ой дүүргэх ([GHSA-mrhx-c7xc-m3w5](https://github.com/advisories/GHSA-mrhx-c7xc-m3w5)) | Засвар нь зөвхөн 4-р хувилбарт байгаа тул том хувилбар руу шилжсэн (доорх тайлбарыг үзнэ үү) | 3.25 → **4.6.7** |
| `qs` ≤6.16.0 | Moderate | arrayLimit тойрох, DoS ([GHSA-w7fw-mjwx-w883](https://github.com/advisories/GHSA-w7fw-mjwx-w883)) | `express`-ийн дотоод сан | 6.13.0 → **6.16.2** |

**`zod` 3 → 4 шилжилт:** энэ нь эвдрэлтэй (breaking) шинэчлэл тул кодонд дараах өөрчлөлт хийсэн:
- `required_error`, `invalid_type_error` → `error`. Хуучнаар нь үлдээвэл монгол алдааны мессеж чимээгүй алга болох байсан.
- `z.string().datetime()` → `z.iso.datetime()`.

Шилжилтийн дараа validation зөв ажиллаж байгааг баталгаажуулахын тулд [`backend/test/validators.test.js`](backend/test/validators.test.js) дотор 19 unit тест нэмсэн (`npm test`). Мөн серверийг асааж, бодит HTTP хүсэлтээр алдааны мессеж хэвээр ирж байгааг шалгасан.

**Web**

| Сан | Түвшин | Эмзэг байдал | Шийдвэр |
|---|---|---|---|
| `glob` 9.0.0–14.0.1 | Moderate | AbortSignal-ийг тойрч файл системээр хайх ([GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4)) | **Түр хүлээн зөвшөөрнө** |
| `minimatch` 7.0.0–11.0.0 | Moderate | Glob загвараар DoS ([GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249)) | **Түр хүлээн зөвшөөрнө** |
| `jest` 30 болон түүний дотоод 15 сан | Moderate (дээрх хоёроос) | Эмзэг `glob`, `minimatch` ашигладаг | **Түр хүлээн зөвшөөрнө** |

Шинэчлээгүй шалтгаан:
- Эдгээр нь зөвхөн тест ажиллуулах `jest`-ийн хөгжүүлэлтийн хамаарал (devDependency). Production build-д ордоггүй: `npm audit --omit=dev` → **0 эмзэг байдал** ([npm-audit-web-prod-after.txt](lab12_static_analysis/npm-audit-web-prod-after.txt)).
- Хамгийн сүүлийн `jest` 30.5.2 хувилбар ч эмзэг хэвээр. `npm audit fix --force` нь `jest`-ийг 29 рүү буцаадаг бөгөөд энэ нь том хувилбарыг ухраах (breaking) өөрчлөлт.
- Эмзэг байдал нь зөвхөн хөгжүүлэгчийн өөрийн тестийн файлууд дээр ажилладаг тул халдлагын боломж бага.

**Төлөвлөгөө:** `jest` засвартай хувилбар гаргахад шинэчилнэ. CI-ийн `npm audit --audit-level=high` алхам нь эдгээрийн түвшин High болвол pipeline-ийг автоматаар унагана.

**Засварын дараах үр дүн:**

| Хэсэг | Өмнө | Дараа | Гаралт |
|---|---|---|---|
| backend | 5 High, 1 Moderate | **0** | [npm-audit-backend-after.txt](lab12_static_analysis/npm-audit-backend-after.txt) |
| web (production) | 0 | **0** | [npm-audit-web-prod-after.txt](lab12_static_analysis/npm-audit-web-prod-after.txt) |
| web (dev орсон) | 18 Moderate | 18 Moderate (хүлээн зөвшөөрсөн) | [npm-audit-web-after.txt](lab12_static_analysis/npm-audit-web-after.txt) |

### Алхам 7. CI-д нэгтгэх

Лекц 11-д үүсгэсэн [`.github/workflows/test.yml`](.github/workflows/test.yml)-ийг өргөтгөсөн. `main` руу push хийх болон pull request бүр дээр хоёр job зэрэг ажиллана:

| Job | Алхмууд |
|---|---|
| `test` (web) | `npm ci` → `npx eslint .` → `npx oxlint src` → `npm test` → `npm audit --audit-level=high` |
| `backend` | `npm ci --ignore-scripts` → `npx eslint .` → `npm test` → `npm audit --audit-level=high` |

Бусад өөрчлөлт:
- Node.js 20 хувилбарын дэмжлэг 2026 оны 4-р сард дууссан тул **22** болгосон. Мөн backend-ийн `node --test "test/**/*.test.js"` glob нь Node 21-ээс хойш л ажилладаг.
- `msnodesqlv8` нь Windows ODBC-ийн native модуль тул `optionalDependencies` руу шилжүүлж, CI дээр `--ignore-scripts`-ээр суулгадаг болгосон. Ингэснээр Linux runner дээр build амжилтгүй болохоос сэргийлнэ.
- Linter эсвэл тест унах, эсвэл High/Critical эмзэг байдал илрэхэд pipeline амжилтгүй болж, pull request-ийг merge хийхээс өмнө илэрнэ.

CI-ийн алхмуудыг локал дээр цэвэр хавтсанд дуурайлган ажиллуулахад бүгд амжилттай болсон.

### Локал дээр ажиллуулах командууд

| Хавтас | Команд | Тайлбар |
|---|---|---|
| `web/` | `npm run lint` | ESLint + oxlint |
| `backend/` | `npm run lint` | ESLint |
| `backend/` | `npm test` | Validation-ийн unit тест (node:test) |
| `web/`, `backend/` | `npm audit` | Сангийн эмзэг байдал шалгах |

### Дүгнэлт

Статик шинжилгээгээр кодонд 13 асуудал илэрсний 2 нь алдаа, 11 нь анхааруулга байсан бөгөөд бүгдийг зассан. Засварын явцад вебийн хайлтын хуудсуудад хуучин хүсэлтийн хариу шинэ хариуг дардаг (race condition) бодит алдааг илрүүлж засаж чадсан. Dependency scan-аар backend-ийн 5 High, 1 Moderate эмзэг байдлыг илрүүлж бүгдийг шинэчилсэн. Үүнд оршин суугчдын зураг хүлээн авдаг `multer`-ийн DoS эмзэг байдал болон эвдрэлтэй шинэчлэл шаардсан `zod` орсон. Вебийн 18 Moderate эмзэг байдал нь зөвхөн тестийн хэрэгсэлд байгаа бөгөөд засвартай хувилбар гараагүй тул үндэслэлтэйгээр түр хүлээн зөвшөөрсөн. Эцэст нь lint, unit тест, эмзэг байдлын шалгалтыг CI pipeline-д нэгтгэснээр цаашид код push хийх бүрт эдгээр шалгалт автоматаар хийгдэнэ.

## Суулгах
npm install recharts
