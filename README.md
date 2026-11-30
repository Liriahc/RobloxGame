# RobloxGame

Proyek game Roblox menggunakan [Rojo](https://rojo.space) + Luau.

## Struktur

```
RobloxGame/
├── default.project.json   # Konfigurasi Rojo (mapping folder -> Roblox)
├── src/
│   ├── server/            # -> ServerScriptService.Server
│   ├── client/            # -> StarterPlayer.StarterPlayerScripts.Client
│   └── shared/            # -> ReplicatedStorage.Shared
└── assets/                # Tempat aset (model, audio, gambar, dll.)
```

## Cara pakai

1. Install Rojo (CLI atau plugin Studio): https://rojo.space/docs/installation
2. Jalankan `rojo serve` di folder proyek ini.
3. Di Roblox Studio, buka tempat/game kamu, lalu connect ke Rojo dari plugin.
4. Edit file `.luau` di `src/`, perubahan akan langsung sync ke Studio.

## Catatan

- File berakhiran `.server.luau` hanya jalan di server.
- File berakhiran `.client.luau` hanya jalan di client.
- Letakkan modul bersama di `src/shared/` lalu `require` dari server/client.
