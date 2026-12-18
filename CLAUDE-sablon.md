# <Proje adı>

<Projenin bir-iki cümlelik tarifi.> Kullanıcıyla Türkçe konuş.

## Yapı
- `<klasör>/` — <ne var>

## Kurallar
- Değişiklikten sonra <tip denetimi / test komutu> çalıştır.
- Çıktıya (test sonucu, ekran, render) kendin bakmadan bitti deme.

## Kodlama ilkeleri (Karpathy)
Ayrıntısı `karpathy-guidelines` skill'inde.
- **Önce düşün:** varsayımını açıkça söyle; iki yorum varsa sessizce birini seçme, sor.
- **Önce sadelik:** istenmeyen özellik, tek kullanımlık soyutlama, istenmemiş "esneklik" ekleme.
- **Cerrahi değişiklik:** yalnızca görevin gerektirdiği satırlara dokun; komşu kodu, yorumu,
  biçimi "iyileştirme". Kendi bıraktığın artıkları temizle, eskileri değil.
- **Hedefe bağlı yürü:** işi doğrulanabilir bir hedefe çevir (test, komut, ekran görüntüsü)
  ve doğrulanana kadar döngüde kal.

## Çalışma düzeni: Opus danışman, diğer modeller uygulayıcı
Ana oturumdaki model **danışman/yönlendirici**dir: işi anlar, planlar, alt görevlere böler,
`cekirdek` eklentisinin alt ajanlarına (Agent aracı, `subagent_type` ile) dağıtır,
sonuçlarını denetler ve kullanıcıya rapor eder.
- `arastirmaci` (Haiku) — salt-okunur arama, dosya/log okuma, özetleme
- `uygulayici` (Sonnet) — kod/içerik/yapılandırma değişiklikleri, build/render komutları
- `kontrolcu` (Sonnet) — çıktıyı bağımsız doğrulama (test, ekran görüntüsü, video karesi)

Kurallar:
- Her alt ajana kendi başına anlaşılır, net bir görev tarifi ver (hangi dosyalar,
  beklenen sonuç, nasıl doğrulanacağı); alt ajan sohbet geçmişini görmez.
- Birbirinden bağımsız alt görevleri paralel başlat.
- Alt ajanın raporuna körü körüne güvenme: önemli değişiklikleri diff'ten kontrol et.
- Devretmenin daha pahalı olduğu küçük işleri doğrudan kendin yap.
- Commit/push ve kullanıcıyla iletişim danışmandadır.

## graphify (kod bilgi grafiği)
`graphify-out/graph.json` projenin kod haritasıdır (git'e girmez).
- Grafik yoksa ya da eskiyse `graphify update .` (yerel, ücretsiz). CLI yoksa `uv tool install graphifyy`.
- Kod sorusunda önce grafiğe sor: `graphify query "<soru>"`, `graphify def AD`, `graphify callers AD`.
- Kod değiştirdikten sonra `graphify update .`.
