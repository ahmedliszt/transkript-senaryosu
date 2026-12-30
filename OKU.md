# Not senaryosu: kurulum

## 1. Veritabanı (Supabase)
1. supabase.com'da hesap ve proje aç. Bölge olarak Avrupa seç.
2. SQL Editor'e `kurulum.sql` içeriğini yapıştır, çalıştır.
3. Authentication > Users bölümünden kendine bir kullanıcı ekle. Yeni üye kaydını (sign up) kapat.
4. Kullanıcının UID'sini kopyala, SQL Editor'de çalıştır:
   `insert into public.yoneticiler values ('UID-BURAYA');`

## 2. Ayarlar
`config.js` içindeki boşlukları doldur. Yalnızca publishable (anon) anahtarı yaz. Secret / service_role anahtarını hiçbir dosyaya koyma.
Bütün alanlar dolmadan katkı kutusu sitede görünmez.

## 3. Site (GitHub Pages)
1. GitHub'da `not-senaryosu` adlı herkese açık bir depo aç, bu klasördeki dosyaları yükle.
2. Settings > Pages > Deploy from a branch > main seç.
3. Adres: `https://KULLANICIADIN.github.io/not-senaryosu/`

## 4. Yayına almadan önce
- `gizlilik.html` ve katkı kutusunu üniversitenin hukuk kliniğine ya da bir avukata okut. Sunucu yurt dışındaysa veri aktarımını özellikle sor.
- Kendi transkriptinle katkı ver, `panel.html`'de gör, sonra "Verimi sil" ile sil. Panelde kaybolmalı.
- Her ay panelden "Süresi dolan kayıtları sil"e bas. Bu otomatik değil.

## Bilmen gerekenler
- Panel küçük grupları gizler, ama Supabase'e giren biri kayıtları tek tek görebilir. Şifreyi kimseyle paylaşma, iki adımlı doğrulamayı aç.
- Sahte katkıyı engelleyen bir koruma yok. Kötüye kullanım olursa CAPTCHA eklemek gerekir.
