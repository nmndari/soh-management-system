# Лаборатори 14 — DORA тайлан ба Sprint Retrospective

## Өгөгдлийн хамрах хүрээ

Excel файлд тооцоог харуулах 12 мөрийн **сургалтын жишээ өгөгдөл** оруулсан. Дараах тоонууд төслийн бодит production гүйцэтгэл биш.

Retrospective нь төслийн Git түүх, README-ийн Лаб 11–13-ын тайлбар болон хадгалсан мониторингийн үр дүнд тулгуурласан. Git commit огноо нь production deploy болсон гэсэн нотолгоо биш.

## DORA тооцоо

Жишээ dataset-д 2026-11-17–2026-12-05-ны хооронд 12 deployment оролдлого, 10 амжилттай deployment байна. Ангиллыг metric бүрээр тусад нь харуулав.

| Үзүүлэлт | Жишээ тооцоо | Ангилал |
|---|---:|---|
| Deployment Frequency | 10 амжилттай deploy / 19 хоног × 7 = **3.68 deploy/долоо хоног** | High |
| Lead Time for Changes | Амжилттай deploy-д хүрсэн commit→deploy хугацааны дундаж = **4.20 цаг** | Elite |
| Change Failure Rate | 2 амжилтгүй deploy / 12 нийт оролдлого = **16.7%** | High, 2024 оны ойролцоо жишиг утгатай харьцуулсан |
| Time to Restore Service | 2 сэргээх хугацааны дундаж (2 цаг ба 5 цаг) = **3.50 цаг** | High, сургалтын босгоор |

DORA 2024 тайланд Elite/High/Medium/Low түвшнүүдийг урьдчилан тогтоосон хатуу cutoff бус, тухайн жилийн survey хариултаас гарсан cluster гэж тайлбарласан. CFR-ийн жишиг утгууд нь Elite 5%, Medium 10%, High 20%, Low 40% тул 16.7% нь High жишигт ойр. Сэргээх хугацаанд High ба Medium түвшний жишиг хоёулаа нэг өдрөөс богино гэж гардаг тул workbook сургалтын ангиллаар High гэж тэмдэглэсэн. Босгоны дэлгэрэнгүйг Excel-ийн `DORA` tab-аас харна.

Сургалтын даалгавар дөрвөн үзүүлэлт болон дөрвөн ангиллыг хүсэж байгаа учраас workbook тэр хэлбэрийг баримталсан. [Одоогийн DORA metric guide](https://dora.dev/guides/dora-metrics/) таван үзүүлэлтийг тайлбарладаг. [2025 DORA тайлан](https://dora.dev/research/2025/dora-report/) мөн багийн долоон profile-ийг танилцуулсан тул энэ лабораторийн дөрвөн ангиллыг course benchmark гэж үзнэ.

## Sprint Retrospective

### Юу сайн болсон бэ?

- Лаб 11-д тестийн failure-ийг зориуд гаргаж, засварын дараа CI амжилттай болсныг шалгасан. CI автомат тест нь алдааг merge хийхээс өмнө илрүүлэхэд тусалсан.
- Лаб 12-т ESLint асуудлууд болон backend dependency audit-ийн high эрсдэлийг засаж, шалгалтуудыг CI-д холбосон.
- Лаб 13-т Prometheus, Grafana, `/metrics` болон alert rule-ууд нэмсэн. Ачааллын туршилтаар 33,047 хүсэлт илгээхэд холболт тасраагүй, p95 хугацаа 28.8 ms байсан. High request-rate alert ассан.

### Юуг сайжруулах вэ?

- Repo-д deployment бүрийн production огноо, амжилт/алдааны төлөв, rollback болон сэргээсэн цагийн бүртгэл алга. Тиймээс бодит DORA үр дүнг одоогоор гаргах боломжгүй.
- README-д CI шалгалт баримтжуулсан боловч production CD/deployment түүх байхгүй.
- Alertmanager-аар alert хүргэх болон `/metrics` endpoint-ийн хандалтыг хязгаарлах ажлууд цаашдын сайжруулалтаар дурдагдсан.

### Дараагийн спринтэд хийх action items

| № | Action item | Хариуцах үүрэг | Хугацаа | Дууссаны шалгуур |
|---:|---|---|---|---|
| 1 | Production deploy бүрээс commit SHA, commit/deploy цаг, төлөв, incident холбоос, restore дууссан цагийг pipeline-аар бүртгэх. | CI/CD хариуцагч | Дараагийн спринт | Production release бүр зайлшгүй талбараа автоматаар бүртгэдэг. |
| 2 | Deploy-ийн өмнөх test, lint, dependency audit gate болон дараах health-check smoke test нэмэх. | Backend + Web хөгжүүлэгчид | Дараагийн спринт | Gate failure deploy-ийг зогсооно; амжилттай deploy health-check давна. |
| 3 | Rollback/restore runbook бичиж, staging дээр restore drill хийж хугацааг хэмжих. | Release хариуцагч | Дараагийн спринт | Restore drill бүртгэгдсэн; дараагийн давталтад 60 минутаас доош хугацааны зорилт тавьсан. |
| 4 | `/metrics`-ийн хандалтыг зөвшөөрөгдсөн орчноор хязгаарлаж, critical болон p95 alert-ыг эзэнтэй сувгаар хүргэх. | Monitoring хариуцагч | Дараагийн спринт | Metrics дотоод орчноос л нээгдэнэ; alert хүргэлт туршилтаар батлагдсан. |

## Төслийн нотолгоо

- [README.md](../../README.md) — Лекц 11-ийн CI, Лаб 12-ын static analysis/audit, Лаб 13-ын monitoring тайлан.
- [Load test result](../../lab13_monitoring/load-test-result.txt) — хүсэлтийн тоо болон latency.
- [Metrics sample](../../lab13_monitoring/metrics-sample.txt) — Prometheus metric-ийн жишээ.
- [2024 DORA performance levels](https://dora.dev/research/2024/dora-report/2024-dora-accelerate-state-of-devops-report.pdf) — дөрвөн түвшний survey cluster.
