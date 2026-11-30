# 🐾 Paws Ranch — Game Pelihara Hewan

Game Roblox bertema **pelihara hewan** (bukan obby). Rawat hewan dari Ayam → Kambing → Kuda → Naga → Phoenix, lalu pamerkan di Showcase Plaza.

## Konsep
- Dunia di **dataran**: rumput, kandang, lumbung, kolam, tempat makan.
- Hewan ternak di awal, hewan fantasi di tier tinggi.
- Pemain merawat: **Makan** (5 koin), **Bersih** (gratis), **Main** (gratis).
- Tiap rawatan menaikkan stat (Kenyang / Senang / Bersih) dan **Growth**.
- Growth 100% → **Evolusi** ke hewan berikutnya (butuh Koin atau Token).
- Pamer di Plaza lewat podium berisi kartu profil + HEWAN sesuai tier.

## Economy & progresi
- **Koin**: hadiah rawat (+3 tiap aksi), dipakai beli makanan & evolusi.
- **Token**: dari daily quest, dipakai evolusi ke **Phoenix (Mythic)**.
- **Daily quest**: kumpulkan 20 / 50 / 100 koin → 2 / 3 / 5 Token.
- **Streak login**: Pemula → Rajin → Setia (muncul di kartu podium).
- Free player bisa tetap naik tier dengan rajin; paid item murni kosmetik (fitur lanjutan).

## Struktur
```
RobloxGame/
├── default.project.json
├── assets/
│   ├── PetRanch.rbxmx        # Peternakan (dataran)
│   └── ShowcasePlaza.rbxmx   # Plaza + 12 podium
└── src/
    ├── server/
    │   ├── init.server.luau
    │   ├── GameManager.luau     # Rawat, evolusi, leaderstats
    │   ├── FeaturesManager.luau # Plaza, podium, quest, streak, teleport
    │   ├── SaveManager.luau     # DataStore + fallback memory
    │   └── VisualsManager.luau  # Tampilan ranch & plaza
    ├── client/
    │   ├── init.client.luau
    │   ├── UI.luau              # HUD stat hewan
    │   └── FlyTest.luau         # Fly khusus Studio (F)
    └── shared/
        └── Config.luau
```

## Jalankan
1. Buka `PawsGame.rbxl` di Roblox Studio.
2. Rojo connect di `localhost:34872` (atau pakai MCP yang sudah terhubung).
3. Play → tekan tombol **Makan / Bersih / Main / Evolusi**.

Place `.rbxl` tidak di-commit; yang di Git adalah source + konfigurasi Rojo.
