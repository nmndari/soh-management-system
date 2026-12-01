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
3. **Эрсдэлээр ангилах:** Илэрсэн асуудлуудыг хэр аюултайгаар нь эрэмбэлж, **алийг нь** яаралтай засах, **алийг нь** яагаад хойшлуулах төлөвлөгөө гаргах.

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
