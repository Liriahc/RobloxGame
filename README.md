# Petualangan Paws 🐾

Game obby pendek bertema hewan lucu untuk Roblox, dengan progresi dan fitur pamer.

## Cara main
- Lompat antar 12 pulau apung menuju garis **Finish** (45 detik).
- Kumpulkan koin kuning (muncul lagi setelah beberapa detik).
- **Checkpoint** di pulau 4 & 8 — kalau jatuh, kembali ke checkpoint terakhir.
- Finish dalam waktu tersisa → bonus koin.
- Koin dipakai untuk membuka pet: Kucing → Anjing → Rubah → Naga.
- **Token** dari daily quest dipakai untuk pet event **Phoenix (Mythic)**.

## Sprint 2 — Plaza & progresi
- Tombol **Ke Plaza** / **Ke Obby** di HUD.
- **Showcase Plaza**: 12 podium, tiap player dapat podium dengan profile card (nama, tier pet, streak) dan bola pet berwarna sesuai tier.
- **Daily quest**: kumpulkan 20 / 50 / 100 koin per hari → 2 / 3 / 5 Token event. Reset tiap hari UTC.
- **Streak login**: naik tiap hari berturut-turut; judul podium berubah (Pemula → Rajin → Setia).
- Progres disimpan ke DataStore kalau tersedia; di Studio pakai fallback memory.

## Fly khusus Studio
Di Play, tekan **F** untuk fly. WASD gerak, Q/E turun/naik, I/J/K/L putar kamera. Nonaktif di game published.

## Struktur

```
RobloxGame/
├── default.project.json        # Mapping Rojo -> Studio
├── assets/
│   ├── GameMap.rbxmx           # Peta obby statis (kelihatan di editor)
│   └── ShowcasePlaza.rbxmx     # Plaza + 12 podium
└── src/
    ├── server/
    │   ├── init.server.luau
    │   ├── GameManager.luau    # Obby, koin, pet, leaderstats
    │   ├── FeaturesManager.luau# Plaza, podium, quest, streak, teleport
    │   └── SaveManager.luau    # DataStore + fallback
    ├── client/
    │   ├── init.client.luau
    │   ├── UI.luau             # HUD koin/waktu/token/streak/quest
    │   └── FlyTest.luau
    └── shared/
        └── Config.luau         # Angka, warna, tier, quest
```

## Jalankan
1. `rojo serve` di folder ini (aktif di `localhost:34872`).
2. Di Studio, buka `RobloxGame.rbxl`, klik **Rojo → Connect**.
3.Play untuk tes.

Place `.rbxl` sengaja tidak di-commit; yang di Git adalah source + konfigurasi Rojo.
