# Garuda Frontline (prototipe)

Shooter jalan kaki open-world untuk Godot 4.7.2 dan Android.

**Status: sintaks GDScript sudah diperiksa, tetapi game belum pernah dijalankan.**
Lingkungan pembuatnya tidak bisa mengunduh Godot atau plugin.

## Menjalankan di PC
1. Pasang Godot 4.7.2.
2. Jalankan `bash tools/fetch_plugins.sh` (butuh GitHub CLI yang sudah login), atau unduh manual:
   Terrain3D v1.1.0, Voxel Tools GDExtension v1.7x, EffekseerForGodot4 1.80.5.1 ke folder `addons/`.
3. Buka `project.godot`, tekan F5. Panel Output menulis plugin mana yang aktif.

Kontrol PC: klik untuk mengunci mouse, WASD, Spasi, R, Esc.
Kontrol HP: sisi kiri untuk gerak, sisi kanan untuk melihat, tombol TEMBAK / LOMPAT / ISI.

## Membuat APK
Unggah folder ini ke repositori GitHub (sertakan folder tersembunyi `.github`).
Tab Actions > Build APK > unduh artifact `garuda-apk`, lalu pasang di HP.

## Status fitur
| Fitur | Keadaan |
|---|---|
| Jolt Physics | Aktif (bawaan Godot). Gravitasi, tabrakan, drag udara pada puing dan jatuhnya pemain |
| Terrain3D | Area pusat 1 x 1 km bila plugin ada |
| Dunia prosedural | Chunk 64 m dibuat di thread; gunung, hutan, laut datar, kota balok |
| Voxel Tools | Benteng yang bisa dilubangi; lubang hilang bila Anda pergi jauh. Tanpa plugin: tumpukan balok fisika |
| Navigasi (Recast) | Navmesh dipanggang ulang di sekitar pemain; formasi baji, kepung, garis |
| Effekseer | Kode siap; berkas efek `.efkefc` belum ada, sementara memakai CPUParticles |
| Cuaca dan langit | Siklus 8 menit, awan, kabut, hujan |
| PBR pesawat | Tekstur prosedural (albedo, roughness, normal, metallic) pada model placeholder |
| Pilot dan co-pilot | Model kotak dengan animasi jalan |
| Suara | Disintesis: tembakan, ledakan, angin, hujan. Belum ada suara mesin |
| Optimasi HP | Renderer Mobile, skala 3D 0.8, MultiMesh, bayangan 80 m, ETC2/ASTC |

## Belum ada / batasan
- Bukan kualitas AAA: perlu model karakter, pesawat, bangunan, tekstur, dan audio sungguhan.
- Engine tidak dimodifikasi; optimasi hanya lewat pengaturan proyek.
- Performa di HP belum diukur. Lihat angka FPS di layar; jika berat, turunkan `RADIUS` di
  `scripts/world.gd` dan `scaling_3d/scale` di `project.godot`.
- Belum ada menu, simpan data, atau penerbangan pesawat.
- Koordinat sangat jauh (puluhan km) belum ditangani (floating origin).
