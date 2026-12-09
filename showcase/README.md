# Stickman Video Director — o'rnatish va imkoniyatlar namoyishi

Bu repozitoriyda **Stickman Video Director** loyihasining to'liq nusxasi ishchi holatda
o'rnatilgan. Bu Claude Code (va Codex) uchun skill: mavzu, maqola yoki ssenariydan
stickman (chiziqli odamcha) uslubidagi animatsion video tayyorlaydi. Tushuntiruvchi
videolar, qisqa hikoyalar, YouTube, Shorts va TikTok uchun yuzsiz kontent shular jumlasidan.
Asl manba: [kaomei/stickman-video-director](https://github.com/kaomei/stickman-video-director),
MIT litsenziyasi.

Skillda ikki rejim bor:

- **A · Model Engine.** Hikoya rejasi, storyboard va har bir sahna uchun video-model
  promptlarini tayyorlaydi (masalan, Google Flow uchun). Kerakli vositalar bo'lsa, agent
  kliplarni o'zi yaratib, videoni yig'ib beradi. Uslublar: A1–A9.
- **B · Code Engine.** Videoni agent ishlayotgan kompyuterning o'zida kod bilan chizadi va
  render qiladi (Node.js canvas, Python, FFmpeg): ovoz, subtitr va tovush effektlari bilan.
  Uslublar: B1–B9.

Barcha uslublarning namunalari asosiy [README](../README.md#a-styles) da.

## Namoyish: shu muhitda render qilingan 4 ta video

Quyidagi videolar shu repozitoriyda, internet va API kalitlarisiz, skillning lokal
rendererlari bilan yaratildi. Rasm ustiga bosing: ovozli MP4 ochiladi.

| | |
|:---:|:---:|
| <a href="renders/b8-midas-replay.mp4"><img src="previews/b8-midas-replay.gif" alt="B8 · Yunon mifologiyasi: Shoh Midas" width="400"></a><br>**B8 · Yunon mifologiyasi** — «Shoh Midas» | <a href="renders/b6-hong-kong-v90-preview.mp4"><img src="previews/b6-hong-kong-v90-preview.gif" alt="B6 · Meme hikoya: Gonkong" width="400"></a><br>**B6 · Meme hikoya** — «Gonkong» |
| <a href="renders/b5-causal-interruption.mp4"><img src="previews/b5-causal-interruption.gif" alt="B5 · Avatar explainer: it va kitob" width="400"></a><br>**B5 · Avatar explainer** — «Why your lap?» | <a href="renders/b1-narrated-preview.mp4"><img src="previews/b1-narrated-preview.gif" alt="B1 · Minimal chiziqli uslub: ovozli explainer" width="400"></a><br>**B1 · Minimal Line Art** — ovozli explainer |

| Demo | Format | Nimani ko'rsatadi | Avtomatik tekshiruv natijasi |
|---|---|---|---|
| [B8 · Shoh Midas](renders/b8-midas-replay.mp4) | 1280×720, 60 fps, 20 s, ovozli | B8 renderer mualliflar tasdiqlagan filmni qayta yarata oladi | Tasdiqlangan asl film bilan SSIM (1.0 = aynan bir xil): 1200 kadr bo'yicha o'rtacha **0.993**, eng pasti **0.987** |
| [B6 · Gonkong V90](renders/b6-hong-kong-v90-preview.mp4) | 1280×720, 30 fps, 9.9 s, ovozli | Qo'g'irchoq (puppet) kompozitori, kamera harakati, subtitr va ovoz | 600 kadr; **2742** qo'l va **968** oyoq pozasi tekshirildi; qo'l va buyum orasidagi tegish xatosi ≈ 0 px |
| [B5 · Why your lap?](renders/b5-causal-interruption.mp4) | 1920×1080, 30 fps, 10 s, ovozsiz sahna | Sabab-oqibatli harakat: it kitob o'qiyotgan odamning tizzasiga chiqadi | Geometriya tekshiruvi **o'tdi**: 1001 nuqta, suyak xatosi ≈ 0 |
| [B1 · Explainer](renders/b1-narrated-preview.mp4) | 1280×720, 30 fps, 16.4 s, ovozli | Ovoz, 9 ta subtitr va matnga bog'langan harakat | Harakat qoidasi (kadr 2.5 s dan ortiq jim turmasin) **o'tdi**: 58 ta 2.25 soniyalik oynaning har birida hikoyaga bog'langan harakat bor; to'liq dekod **o'tdi** |

Har bir videoning SHA-256 xeshi, davomiyligi, render vaqti va tekshiruv natijalari
[renders/manifest.json](renders/manifest.json) da. Butun videoning kadrlar varag'i:
`previews/*-sheet.jpg`.

> **Muhim.** Bular loyiha bilan birga kelgan namunalarning qayta renderi: ular o'rnatish
> to'g'ri ishlashini isbotlaydi. Avtomatik tekshiruvlar vizual qabulni almashtirmaydi.
> Skill har bir yangi video uchun insonning ko'rib chiqishini va sizning tasdig'ingizni
> talab qiladi, shuning uchun B1 va B6 hisobotlarida holat «ko'rib chiqish kutilmoqda».
> Skill bilan kelgan B1 namunasida harakat izohlari yo'q, shuning uchun skillning hozirgi
> harakat qoidasi uning previewini to'xtatadi. Demo uchun namunaning nusxasiga hikoyaga
> bog'langan harakat izohlari qo'shiladi ([tools/b1-motion-patch.py](tools/b1-motion-patch.py));
> skill ichidagi asl namuna o'zgarmaydi.

## Demolarni qayta yaratish

Repozitoriy ildizida:

```bash
./setup.sh
```

```bash
bash showcase/render-demos.sh
```

`setup.sh` bir marta ishlatiladi: Node.js 20+ va FFmpeg (libx264) borligini tekshiradi,
skillning qotirilgan Node paketlarini o'rnatadi (`npm ci`), Python uchun `.venv` yaratib
Pillow, NumPy, SciPy va OpenCV ni o'rnatadi, oxirida skillning `doctor` tekshiruvlarini
ishlatadi. `render-demos.sh` to'rtala demoni taxminan 6–7 daqiqada qayta render qiladi.
Faqat ba'zilarini tanlash ham mumkin: `bash showcase/render-demos.sh b5 b1`.

Skill buyruqlarini qo'lda ishlatishdan oldin har bir yangi terminalda muhitni yuklang:

```bash
source ./env.sh
```

## O'z videongizni yaratish

Repozitoriyni Claude Code'da oching: skill avtomatik yuklanadi
(`.claude/skills/directing-stickman-videos`). Yangi muhitda Claude avval `./setup.sh` ni
ishga tushiradi (bu [CLAUDE.md](../CLAUDE.md) da yozilgan). So'rovni o'zbekcha yozishingiz mumkin.
Videoning o'zi qaysi tilda bo'lishini alohida ayting (aytilmasa, ingliz tili).

**B · Code Engine** (video shu yerda render qilinadi):

```text
Code Engine (B) bilan quyidagi mavzu bo'yicha qiziqarli stickman video tayyorla:
[mavzu, maqola yoki ssenariy]

Talablar: 16:9, 1 daqiqa, B1 «Minimal Line Art» uslubi, ovoz, subtitr va tovush effektlari bilan.
Video tili: ingliz tili.

Avval ssenariy va boshlang'ich 20 soniyaning ovozli previewini ber.
Ikkalasini tasdiqlaganimdan keyin to'liq videoni lokal render qil.
```

**A · Model Engine** (video-model uchun storyboard va promptlar):

```text
Model Engine (A) bilan quyidagi mavzuni stickman videoga aylantir:
[mavzu yoki matn]

Talablar: 16:9, A3 «Prehistoric Cave» uslubi, 30 soniya.
Avval hikoya rejasi, audio reja va storyboard ber.
Tasdiqlaganimdan keyin har bir sahna uchun mustaqil video promptlarini yoz.
```

Ish tartibi skillning qoidasi bilan belgilangan: mavzu → ssenariy yoki storyboard → qisqa
preview → sizning tasdig'ingiz → to'liq render. Tasdiqlangan qismlar keyingi tahrirlarda
o'zgarmaydi; faqat siz ko'rsatgan joy qayta ishlanadi.

Yangi video uchun nimalar kerak bo'lishi mumkin:

- **Ovoz.** B uslublari nomlangan TTS ovozidan foydalanadi (masalan, ElevenLabs). Skill avval
  mavjud vositani tekshiradi, yetishmasa aniq aytadi.
- **Rasm.** Rasmli uslublar yangi hikoya uchun rasm yaratish vositasini talab qiladi:
  B6 va B8 uchun tashqi rasm API (masalan, APIMart, Gemini yoki gpt-image), B5 da yangi
  taqdimotchi uchun ham rasm vositasi kerak.
- **A rejimida tayyor video** uchun video-model (masalan, Google Flow) kerak. Ularsiz ham
  storyboard va promptlarni olasiz.

Video tayyor bo'lgach, shu suhbatda muqova (thumbnail), sarlavha va tavsif ham so'rash mumkin.

## Repozitoriy tuzilishi

```text
.
├── skills/directing-stickman-videos/   skillning o'zi: SKILL.md, scripts/, references/, assets/, examples/
├── .claude/skills/directing-stickman-videos → ../../skills/directing-stickman-videos
│                                        Claude Code skillni shu repoda avtomatik topishi uchun havola
├── assets/  docs/  tests/  scripts/     README media, hujjatlar (audio litsenziya arxivi), tekshiruvlar
├── README.md, README.*.md               asl README (9 tilda), CHANGELOG, CONTRIBUTING, LICENSE
├── setup.sh, env.sh                     qo'shildi: bir martalik o'rnatish va ish muhiti
├── CLAUDE.md                            qo'shildi: Claude Code uchun shu repo bo'yicha ko'rsatmalar
└── showcase/                            qo'shildi: shu qo'llanma, demo skripti, videolar va previewlar
```

Asl loyiha fayllari o'zgartirilmagan. Faqat yangi fayllar qo'shilgan, `.gitattributes` ga
`-text` qoidasi va `.gitignore` ga `.venv/` yozildi.

## Arxivlardan qanday yig'ildi

Loyiha hajmi katta bo'lgani uchun 3 ta RAR arxivga bo'lib yuborilgan edi. Ular ko'p jildli
arxiv emas, har biri mustaqil va loyihaning bir qismini saqlaydi:

| Arxiv | Tarkibi |
|---|---|
| `01 stickman-video-director-main.rar` | `.github/`, `assets/` (README media), `docs/` |
| `02 stickman-video-director-main.rar` | ildizdagi fayllar, `scripts/`, skill kodi va hujjatlari, `tests/` |
| `03. E2skillsdirecting-stickman-videosassets.rar` | skillning og'ir assetlari: B audio kutubxonasi, B7/B8/B9 referenslari, shriftlar, uslub previewlari |

1. Har bir arxiv CRC bo'yicha tekshirildi va alohida papkaga ochildi.
2. Uchala qism bitta daraxtga birlashtirildi: **2300 ta fayl**. Har bir fayl asl arxivdagisi
   bilan bayt-ma-bayt solishtirildi.
3. Git'ga mantiqiy qismlarga bo'lib commit qilindi: kod va hujjatlar, skill media va
   shriftlari, audio kutubxonasi, README media, so'ng o'rnatish va shu namoyish.
4. Litsenziya dalillari orasida Windows (CRLF) qator oxirli fayllar bor, ularning SHA-256
   xeshi `catalog.json` va boshqa manifestlarda qayd etilgan. Git ularni o'zgartirmasligi
   uchun `.gitattributes` ga `-text` qoidasi qo'shildi: har qanday yangi clone'da xeshlar
   to'g'ri chiqadi.

## Tekshiruv natijalari

| Tekshiruv | Natija |
|---|---|
| `doctor`: umumiy (B1–B5), B4, B6, B8 | hammasi o'tdi |
| Skill Node testlari (`npm test`) | **613 / 613** o'tdi |
| B8 testlari (`npm run test:b8`) | Node **30 / 30**, Python **56 / 56** o'tdi |
| B5 art-kit testi (`tests/b5-art-kit.test.cjs`) | **1 / 1** o'tdi |
| Skill Python testlari (B6, B7, B8, B9) | **313** tadan **310** tasi o'tdi; 1 tasi Linux'ga bog'liq, 2 tasi o'tkazib yuborildi (pastda) |
| A6 referens testlari | **20 / 20** o'tdi |
| Repo tekshiruvlari `tests/verify-*.py` | **14** tadan **11** tasi o'tdi; 3 tasi muhitga bog'liq (pastda) |
| `tests/verify-readmes.sh`, `tests/verify-classic-character.sh` | o'tdi |
| `tests/b6_asset_isolation_test.py` | **17 / 17** o'tdi |
| Litsenziya dalillari: 68 ta manifestdagi 1078 ta SHA-256 yozuvi | hammasi mos |
| Demo renderlarining takrorlanishi | har biri kamida ikki marta render qilindi; SHA-256 xeshlari bayt-ma-bayt bir xil |
| Toza clone'da o'rnatish | `git clone` → `./setup.sh` → `doctor` OK; ishchi daraxt toza, 1078 ta xesh mos; B5 va B1 qayta render qilinganda videolar ham, previewlar ham bayt-ma-bayt bir xil |

### Muhitga bog'liq ma'lum holatlar

Quyidagilar o'rnatish xatosi emas; sababi aniqlangan:

- **`tests/verify-a-mode-workflow.py`** «B reference inventory changed» deydi. Uning ro'yxati
  (`tests/fixtures/a-mode-b-boundary.json`) mualliflar keyinroq qo'shgan 5 ta yangi
  hujjatni (B9 fayllari va `b6-b8-cross-platform-production.md`) hali o'z ichiga olmaydi.
  Hech bir fayl yo'qolmagan: ro'yxatdagi barcha fayllar joyida.
- **`tests/verify-a6-finishing.py`** macOS'dagi Impact shriftini talab qiladi (bu
  `CONTRIBUTING.md` da ham yozilgan).
- **`tests/verify-voice-continuity.py`** `origin/main` bilan solishtiradi. Bu branch `main`
  ga qo'shilgach o'tadi (vaqtincha `main` sifatida shu holat ko'rsatilganda o'tdi).
- **B6 subtitr kengligi testi** Linux'da 3–8 px farq qiladi: Pillow bu yerda Raqm matn
  joylashuvidan foydalanadi, mualliflarning macOS'ida esa oddiy (basic) joylashuv. Renderer
  fayli xesh bilan himoyalangani uchun o'zgartirilmadi. Ikki B6 testi tijoriy Arial Black
  shrifti yo'qligi sababli o'tkazib yuboriladi.
- **`PYTHONPYCACHEPREFIX`** `env.sh` da o'rnatiladi. B6 renderer sahna ochgan har bir faylni
  tekshiradi; Python bytecode keshini loyiha yonida qidirsa, buni ruxsat etilmagan fayl deb
  hisoblab, renderni to'xtatadi. Mualliflar sinagan macOS Python keshni loyihadan tashqarida
  saqlaydi; `env.sh` shu holatni takrorlaydi.

## Litsenziya va kreditlar

- Kod va hujjatlar: [MIT](../LICENSE), © Stickman Video Director contributors.
- Audio, shrift va media fayllar o'z litsenziyalarini saqlaydi; manbalari skill ichida qayd
  etilgan, masalan [b-audio-library/CREDITS.md](../skills/directing-stickman-videos/assets/b-audio-library/CREDITS.md),
  [b5/CREDITS.md](../skills/directing-stickman-videos/assets/b5/CREDITS.md) va namunalar
  ichidagi provenance fayllari.
- Bu yerdagi demo videolar loyiha namunalaridan render qilingan. Ularni ommaviy
  platformalarga joylashdan oldin shu fayllardagi shartlarni tekshiring.
