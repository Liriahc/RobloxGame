# Petualangan Paws 🐾

Game obby pendek bertema hewan lucu untuk Roblox. Dibangun dengan Rojo + Luau.

## Cara main
- Lompat antar 12 pulau apung menuju garis **Finish**.
- Kumpulkan koin kuning di setiap pulau (koin muncul lagi setelah beberapa detik).
- **Checkpoint** di pulau 4 dan 8 — kalau jatuh, kamu kembali ke checkpoint terakhir.
- Sampai di finish dalam 45 detik → dapat bonus koin sesuai sisa waktu.
- Pakai koin untuk membuka hewan: Kucing (gratis) → Anjing (50) → Rubah (150) → Naga (300).
- Leaderboard: **Koin** dan **Terbaik** (bonus terbesar sekali finish).

## Struktur

```
RobloxGame/
├── default.project.json        # Mapping Rojo -> Roblox Studio
├── assets/                     # Aset tambahan (.rbxmx, gambar, audio)
└── src/
    ├── server/
    │   ├── init.server.luau    # Entry point server
    │   └── GameManager.luau    # Peta, koin, checkpoint, finish, leaderstats, hewan
    ├── client/
    │   ├── init.client.luau    # Entry point client
    │   └── UI.luau             # HUD koin/waktu + tombol hewan
    └── shared/
        └── Config.luau         # Semua angka & warna Permainan
```

## Cara jalankan
1. Jalankan `rojo serve` di folder ini (server sudah aktif di `localhost:34872`).
2. Di Roblox Studio, buka place dan klik **Rojo → Connect**.
3. Klik **Play** untuk tes. Peta dibuat otomatis oleh server saat game jalan.

## Catatan
- File `.server.luau` hanya jalan di server, `.client.luau` hanya di client, `.luau` biasa adalah ModuleScript.
- Place `.rbxl` sengaja tidak di-commit; yang disimpan di Git adalah source code + konfigurasi Rojo.
- Supaya ramah anak: tidak ada pembelian nyata / gacha; hewan di-unlock murni dengan koin dari main.
