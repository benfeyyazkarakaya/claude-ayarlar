#!/usr/bin/env bash
# Bir projeye claude-ayarlar'ı kurar.
#
#   scripts/projeye-kur.sh <proje-klasoru> [eklenti ...] [--kopya | --eklenti] [--claude-md]
#
#   eklenti      cekirdek | icerik | medya   (varsayılan: cekirdek)
#   --kopya      (varsayılan) Her yerde çalışan yol: bulut oturumu, yerel Claude Code, Antigravity.
#                - skill'leri <proje>/.agents/skills/ altına kopyalar (Antigravity bunu okur)
#                - her birini <proje>/.claude/skills/ içine sembolik bağlar (Claude Code bunu okur)
#                - alt ajanları <proje>/.claude/agents/ altına, hook'ları .claude/settings.json'a ekler
#                Claude bulut oturumları repo ayarındaki eklentileri kendiliğinden KURMAZ; bu yüzden
#                bulutta kullanılan projelerde bu mod gerekir. Tekrar çalıştırınca günceller; projenin
#                kendi skill'lerine/ajanlarına dokunmaz (.claude-ayarlar listelerine bakar).
#   --eklenti    Yalnızca yerel Claude Code için: settings.json'a pazarı ve eklentileri ekler.
#                --kopya ile birlikte kullanma (skill'ler iki kez görünür).
#   --claude-md  Projede CLAUDE.md yoksa CLAUDE-sablon.md'yi kopyalar.
set -euo pipefail

KOK="$(cd "$(dirname "$0")/.." && pwd)"
PAZAR="claude-ayarlar"
REPO="benfeyyazkarakaya/claude-ayarlar"

[ $# -ge 1 ] || { sed -n '2,18p' "$0"; exit 1; }
PROJE="$(cd "$1" && pwd)"; shift

eklentiler=(); mod=kopya; claudemd=0
for a in "$@"; do
  case "$a" in
    --kopya|--antigravity) mod=kopya ;;
    --eklenti) mod=eklenti ;;
    --claude-md) claudemd=1 ;;
    cekirdek|icerik|medya) eklentiler+=("$a") ;;
    *) echo "Bilinmeyen argüman: $a" >&2; exit 1 ;;
  esac
done
[ ${#eklentiler[@]} -gt 0 ] || eklentiler=(cekirdek)
mkdir -p "$PROJE/.claude"
AYAR="$PROJE/.claude/settings.json"

if [ $mod = eklenti ]; then
  python3 - "$AYAR" "$PAZAR" "$REPO" "${eklentiler[@]}" <<'PY'
import json, os, sys
yol, pazar, repo, *eklentiler = sys.argv[1:]
s = json.load(open(yol)) if os.path.exists(yol) else {}
s.setdefault("extraKnownMarketplaces", {})[pazar] = {"source": {"source": "github", "repo": repo}}
ep = s.setdefault("enabledPlugins", {})
for e in eklentiler:
    ep[f"{e}@{pazar}"] = True
with open(yol, "w") as f:
    json.dump(s, f, indent=2, ensure_ascii=False); f.write("\n")
print(f"Eklentiler açıldı: {yol} ({', '.join(eklentiler)})")
PY
else
  # Önceki kurulumun izlerini kaldır (yalnızca listede olanları)
  temizle(){ local klasor="$1" liste="$1/.claude-ayarlar"
    if [ -f "$liste" ]; then while IFS= read -r s; do [ -n "$s" ] && rm -rf "${klasor:?}/$s"; done < "$liste"; fi
    mkdir -p "$klasor"; : > "$liste"; }
  SK="$PROJE/.agents/skills"; CS="$PROJE/.claude/skills"; AJ="$PROJE/.claude/agents"
  temizle "$SK"; temizle "$CS"; temizle "$AJ"
  n=0
  for e in "${eklentiler[@]}"; do
    for d in "$KOK/plugins/$e/skills"/*/; do
      s="$(basename "$d")"
      if [ -e "$SK/$s" ] || [ -e "$CS/$s" ] || [ -L "$CS/$s" ]; then echo "Atlandı (projenin kendi skill'i): $s"; continue; fi
      cp -R "$d" "$SK/$s"; echo "$s" >> "$SK/.claude-ayarlar"
      ln -s "../../.agents/skills/$s" "$CS/$s"; echo "$s" >> "$CS/.claude-ayarlar"
      n=$((n+1))
    done
    if [ -d "$KOK/plugins/$e/agents" ]; then
      for f in "$KOK/plugins/$e/agents"/*.md; do
        a="$(basename "$f")"
        if [ -e "$AJ/$a" ]; then echo "Atlandı (projenin kendi ajanı): $a"; continue; fi
        cp "$f" "$AJ/$a"; echo "$a" >> "$AJ/.claude-ayarlar"
      done
    fi
  done
  # Hook'ları settings.json'a ekle (aynı komut zaten varsa eklemez)
  hooks=(); for e in "${eklentiler[@]}"; do [ -f "$KOK/plugins/$e/hooks/hooks.json" ] && hooks+=("$KOK/plugins/$e/hooks/hooks.json"); done
  python3 - "$AYAR" "${hooks[@]}" <<'PY'
import json, os, sys
yol, *kaynaklar = sys.argv[1:]
s = json.load(open(yol)) if os.path.exists(yol) else {}
h = s.setdefault("hooks", {})
for k in kaynaklar:
    for olay, girisler in json.load(open(k))["hooks"].items():
        mevcut = h.setdefault(olay, [])
        var = {json.dumps(g, sort_keys=True) for g in mevcut}
        for g in girisler:
            if json.dumps(g, sort_keys=True) not in var:
                mevcut.append(g)
if not h: s.pop("hooks")
with open(yol, "w") as f:
    json.dump(s, f, indent=2, ensure_ascii=False); f.write("\n")
PY
  echo "Kopya: $n skill (.agents/skills + .claude/skills bağları), $(wc -l < "$AJ/.claude-ayarlar") ajan, hook'lar -> $AYAR"
fi

if [ $claudemd = 1 ] && [ ! -e "$PROJE/CLAUDE.md" ]; then
  cp "$KOK/CLAUDE-sablon.md" "$PROJE/CLAUDE.md"; echo "CLAUDE.md şablondan oluşturuldu."
fi
