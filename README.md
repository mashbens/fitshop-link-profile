# FitShop Linktree

Halaman link-in-bio FitShop: **Lokasi**, **WhatsApp Admin**, **Testimoni**.
Go (tanpa dependency) + HTML/CSS. Tidak ada dashboard: semua isi ada di **`content.json`**.

## Mengedit isi

Buka `content.json`, lalu ubah:

- `location.maps_url`: link Google Maps toko (Share → Copy link)
- `whatsapp.number`: nomor admin format `62…` (tanpa 0/+ di depan), `message` untuk teks awal chat
- `testimonials.items`: daftar testimoni (`name`, `city`, `rating` 1–5, `text`)

Setelah diedit: `git push`, lalu `make deploy`.

## Perintah

```bash
make            # daftar perintah
make dev        # lokal, http://localhost:8080
make up         # build image Docker + jalankan di http://localhost:8091
make down       # hentikan container
make deploy     # clone/git pull + docker compose di VM (push ke GitHub dulu)
make nginx      # salin config nginx ke VM + reload (cukup sekali)
```

## Deploy pertama kali

1. Buat repo GitHub `mashbens/fitshop-link-profile`, lalu push:
   ```bash
   git init && git add . && git commit -m "Linktree FitShop"
   git branch -M main
   git remote add origin git@github.com:mashbens/fitshop-link-profile.git
   git push -u origin main
   ```
2. `make deploy`: clone repo ke `/root/fitshop-link-profile` di VM, lalu `docker compose up -d --build`.
3. `make nginx`: pasang `deploy/fitshop-bgcipta-web-id.conf` ke nginx di VM.
4. Di Cloudflare, pastikan `fitshop.bgcipta.web.id` mengarah ke VM (wildcard `*.bgcipta.web.id` biasanya sudah cukup).

Login SSH pakai SSH key, atau `SSHPASS=... make deploy` (butuh `sshpass`).
