# claude-ayarlar

Projeler arası ortak Claude Code ayarları: skill'ler, alt ajanlar, kurallar ve hook'lar.
Bir **eklenti pazarı** (plugin marketplace) olarak çalışır; her proje ihtiyacı olan eklentiyi açar.

| Eklenti | İçerik | Kimin için |
|---|---|---|
| `cekirdek` | Çalışma düzeni (superpowers), Karpathy kuralları, caveman, tasarım, graphify, alt ajanlar (`arastirmaci`, `uygulayici`, `kontrolcu`), graphify hook'ları | Her proje |
| `icerik` | Sosyal medya, pazarlama, YouTube | İçerik/pazarlama işi olan projeler |
| `medya` | Remotion, ElevenLabs, ffmpeg, ses tasarımı, motion design, AI video | Video/ses projeleri |

## Bir projeye kurmak

```bash
git clone https://github.com/benfeyyazkarakaya/claude-ayarlar ~/claude-ayarlar
~/claude-ayarlar/scripts/projeye-kur.sh ~/projem cekirdek                       # yalnızca çekirdek
~/claude-ayarlar/scripts/projeye-kur.sh ~/projem cekirdek icerik medya --claude-md
```

Varsayılan mod (**kopya**) her yerde çalışır — Claude bulut oturumu, yerel Claude Code, Antigravity:
- skill'ler projenin `.agents/skills/` klasörüne kopyalanır (Antigravity okur) ve `.claude/skills/`
  içine sembolik bağlanır (Claude Code okur),
- alt ajanlar `.claude/agents/` altına kopyalanır, hook'lar `.claude/settings.json`'a eklenir,
- hangi dosyaların buradan geldiği `.claude-ayarlar` listelerinde tutulur; betiği yeniden çalıştırmak
  günceller, projenin kendi skill'lerine/ajanlarına dokunmaz. Kopyaları projeye commit et.

**Neden eklenti değil de kopya?** Claude bulut oturumları, repo ayarında (`enabledPlugins`) açılan
eklentileri kendiliğinden kurmuyor; eklentiyle kurulan bir projede bulutta skill'ler hiç yüklenmez.
Kaynak yine burasıdır: bir skill'i burada güncelle, sonra betiği projede yeniden çalıştır.

**Bulutta yeni projeler için otomatik (Default ortam):** Claude bulut ortamının *Default* ortamında şu açılış
betiği var; her yeni oturum başlarken `cekirdek` kullanıcı düzeyinde kurulur ve repo ayarı gerekmez
(skill/ajan adları `cekirdek:` önekli görünür). Kopyası alınmış projelerde (ör. faze) kendi ortamları kullanılır.

```bash
if command -v claude >/dev/null 2>&1; then
  claude plugin marketplace add benfeyyazkarakaya/claude-ayarlar || true
  claude plugin install cekirdek@claude-ayarlar || true
fi
```

Diğer seçenekler:
- `--claude-md`: projede CLAUDE.md yoksa `CLAUDE-sablon.md`'den başlatır (Karpathy ilkeleri,
  Opus danışman düzeni, graphify).
- `--eklenti`: yalnızca yerel Claude Code kullanan bir proje için kopya yerine `settings.json`'a pazarı
  ve eklentileri ekler. Kopyayla birlikte kullanma (skill'ler iki kez görünür).
- Bilgisayarındaki **tüm** projeler için yerel Claude Code'da bir kez:
  `/plugin marketplace add benfeyyazkarakaya/claude-ayarlar`, sonra `/plugin install cekirdek@claude-ayarlar`
  (kopyalı projelerde aynı skill'ler iki kez görünür; zararsız ama gerekmez).

## Notlar
- **caveman** hook'suz alındı: kendiliğinden açılmaz, `/caveman` ile açılır, "normal mode" ile kapanır.
  Özgün eklentinin her oturumu ve alt ajanı otomatik caveman'e çeviren hook'ları bilerek eklenmedi.
  `/caveman ultra` ve `/caveman wenyan` takma adlarının yönlendirdiği `ultracave`/`megacave` alınmadı.
- **karpathy-guidelines** her kod işinde geçerli ilkeler; kısa Türkçe özeti `CLAUDE-sablon.md` içinde.
- **graphify hook'ları** (`cekirdek/hooks/hooks.json`): CLI yoksa sessizce geçer; oturum başında
  `graphifyy`'yi arka planda kurar.
- ElevenLabs skill'leri `ELEVENLABS_API_KEY`, `gemini-api-dev` `GEMINI_API_KEY` ister (projenin `.env`'inde).
- `last30days` Python 3.12+ ister; anahtarlar isteğe bağlı (`~/.config/last30days/.env`).
- `ffmpeg-skill` FFmpeg 6.1+ ve Python 3.10+ ister; yalnızca `SKILL.md`, `scripts/`, `references/`, `templates/` alındı.
- `cli-hub-meta-skill` gerektiğinde `pip install cli-anything-hub` kurar.
- social-media-skills metinlerinde geçen ve burada olmayan skill'ler (ör. `short-form-video-script`) yoksa atlanır.

## Kaynaklar ve lisanslar

| Kaynak | Lisans | Eklenti | Skill'ler |
|---|---|---|---|
| [obra/superpowers](https://github.com/obra/superpowers) | MIT | cekirdek | `brainstorming`, `writing-plans`, `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents`, `systematic-debugging`, `test-driven-development`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review`, `using-git-worktrees`, `finishing-a-development-branch`, `writing-skills`, `using-superpowers`, `diagnosing-superpowers` |
| [forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) | MIT | cekirdek | `karpathy-guidelines` |
| [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Apache-2.0 | cekirdek | `caveman` |
| [anthropics/skills](https://github.com/anthropics/skills) | Apache-2.0 | cekirdek | `frontend-design`, `skill-creator`, `canvas-design` |
| [vercel-labs/skills](https://github.com/vercel-labs/skills) / [agent-skills](https://github.com/vercel-labs/agent-skills) | MIT | cekirdek | `find-skills`, `web-design-guidelines` |
| [github/awesome-copilot](https://github.com/github/awesome-copilot) | MIT | cekirdek | `anti-ui-slop` |
| [graphify](https://pypi.org/project/graphifyy/) | — | cekirdek | `graphify` |
| [HKUDS/CLI-Anything](https://github.com/HKUDS/CLI-Anything) | Apache-2.0 | cekirdek | `cli-hub-meta-skill` |
| [mvanhorn/last30days-skill](https://github.com/mvanhorn/last30days-skill) | MIT | cekirdek | `last30days` |
| [google-gemini/gemini-skills](https://github.com/google-gemini/gemini-skills) | Apache-2.0 | cekirdek | `gemini-api-dev` |
| [social-media-skills/skills](https://github.com/social-media-skills/skills) | MIT | icerik | `brand-profile`, `hook-writer`, `reels-script`, `caption-writer`, `hashtag-strategy`, `infographic-and-data-viz`, `before-after-and-transformation`, `talking-head-and-piece-to-camera`, `instagram-reels-publishing`, `instagram-growth`, `viral-reverse-engineering`, `thumbnail-design`, `quote-cards-and-text-graphics` |
| [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) | MIT | icerik | `video`, `social`, `copywriting`, `ad-creative`, `content-strategy`, `ai-seo`, `seo-audit`, `pricing` |
| [Jakeschincariol/youtube-agent-skill](https://github.com/Jakeschincariol/youtube-agent-skill) | MIT | icerik | `yt-script`, `yt-shorts`, `yt-package`, `yt-retention`, `yt-seo` |
| [remotion-dev/skills](https://github.com/remotion-dev/skills) | resmi | medya | `remotion-*` (14) |
| [elevenlabs/skills](https://github.com/elevenlabs/skills) | resmi | medya | `text-to-speech`, `speech-to-text`, `sound-effects`, `music`, `dubbing`, `voice-isolator`, `voice-changer`, `onboarding`, `setup-api-key` |
| [digitalsamba/agent-video-toolkit](https://github.com/digitalsamba/agent-video-toolkit) | MIT | medya | `ffmpeg`, `playwright-recording`, `video-design`, `synthetic-ui-demo` |
| [kajisho5/ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) | MIT | medya | `ffmpeg-skill` |
| [Leonxlnx/earshot](https://github.com/Leonxlnx/earshot) | MIT | medya | `earshot`, `real-sound` |
| [iart-ai/motion-skills](https://github.com/iart-ai/motion-skills) | MIT | medya | `motion-art-direction`, `animation-principles`, `animated-infographic`, `chart-animation`, `explainer-video` |
| [smixs/visual-skills](https://github.com/smixs/visual-skills) | CC-BY-4.0 (Serge Shima) | medya | `ai-video-director` (özgün adı `video`; çakışmayı önlemek için yeniden adlandırıldı) |
| [kar2phi/video-lens](https://github.com/kar2phi/video-lens) | MIT | medya | `video-lens` |

`kaynaklar-kilit.json`: skill'lerin alındığı repo ve commit kaydı (faze'deki `skills-lock.json`; `npx skills` artık bu düzeni yönetmez, güncelleme elle yapılır).

## Skill ekleme rehberi
Yeni bir skill'i ait olduğu eklentinin `skills/` klasörüne koy ve yukarıdaki tabloya kaynağını yaz.
Bir projeye özgü skill'ler (o projenin koduna bağlı olanlar) o projenin `.claude/skills/` klasöründe kalır.
Yeni skill aramak için: `find-skills` skill'i ya da
[awesome-claude-skills](https://github.com/ComposioHQ/awesome-claude-skills) kataloğu.
