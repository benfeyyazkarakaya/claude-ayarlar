#!/usr/bin/env bash
# Bir projeye claude-ayarlar eklentilerini kurar.
#
#   scripts/projeye-kur.sh <proje-klasoru> [eklenti ...] [--antigravity] [--claude-md]
#
#   eklenti        cekirdek | icerik | medya   (varsayılan: cekirdek)
#   --antigravity  Seçilen eklentilerin skill'lerini <proje>/.agents/skills/ altına kopyalar
#                  (Antigravity Claude eklentilerini okumaz). Tekrar çalıştırınca günceller;
#                  projenin kendi skill'lerine dokunmaz (.claude-ayarlar listesine bakar).
#   --claude-md    Projede CLAUDE.md yoksa CLAUDE-sablon.md'yi kopyalar.
#
# Claude Code için <proje>/.claude/settings.json içine pazarı ve eklentileri ekler;
# mevcut ayarları korur.
set -euo pipefail

KOK="$(cd "$(dirname "$0")/.." && pwd)"
PAZAR="claude-ayarlar"
REPO="benfeyyazkarakaya/claude-ayarlar"

[ $# -ge 1 ] || { sed -n '2,13p' "$0"; exit 1; }
PROJE="$(cd "$1" && pwd)"; shift

eklentiler=(); antigravity=0; claudemd=0
for a in "$@"; do
  case "$a" in
    --antigravity) antigravity=1 ;;
    --claude-md) claudemd=1 ;;
    cekirdek|icerik|medya) eklentiler+=("$a") ;;
    *) echo "Bilinmeyen argüman: $a" >&2; exit 1 ;;
  esac
done
[ ${#eklentiler[@]} -gt 0 ] || eklentiler=(cekirdek)

# 1) Claude Code ayarları
mkdir -p "$PROJE/.claude"
python3 - "$PROJE/.claude/settings.json" "$PAZAR" "$REPO" "${eklentiler[@]}" <<'PY'
import json, os, sys
yol, pazar, repo, *eklentiler = sys.argv[1:]
s = json.load(open(yol)) if os.path.exists(yol) else {}
s.setdefault("extraKnownMarketplaces", {})[pazar] = {"source": {"source": "github", "repo": repo}}
ep = s.setdefault("enabledPlugins", {})
for e in eklentiler:
    ep[f"{e}@{pazar}"] = True
with open(yol, "w") as f:
    json.dump(s, f, indent=2, ensure_ascii=False); f.write("\n")
print(f"Claude ayarları: {yol} ({', '.join(eklentiler)})")
PY

# 2) Antigravity kopyası
if [ $antigravity = 1 ]; then
  HEDEF="$PROJE/.agents/skills"; LISTE="$HEDEF/.claude-ayarlar"
  mkdir -p "$HEDEF"
  if [ -f "$LISTE" ]; then   # önceki kurulumun skill'lerini kaldır
    while IFS= read -r s; do [ -n "$s" ] && rm -rf "${HEDEF:?}/$s"; done < "$LISTE"
  fi
  : > "$LISTE"
  for e in "${eklentiler[@]}"; do
    for d in "$KOK/plugins/$e/skills"/*/; do
      s="$(basename "$d")"
      if [ -e "$HEDEF/$s" ]; then echo "Atlandı (projenin kendi skill'i): $s"; continue; fi
      cp -R "$d" "$HEDEF/$s"; echo "$s" >> "$LISTE"
    done
  done
  echo "Antigravity: $(wc -l < "$LISTE") skill -> $HEDEF"
fi

# 3) CLAUDE.md şablonu
if [ $claudemd = 1 ] && [ ! -e "$PROJE/CLAUDE.md" ]; then
  cp "$KOK/CLAUDE-sablon.md" "$PROJE/CLAUDE.md"; echo "CLAUDE.md şablondan oluşturuldu."
fi
