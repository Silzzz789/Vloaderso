# Vloader Multi-ABI Porting Kit (32-bit + 64-bit)

## Penjelasan Jujur: Apa Isi Paket Ini & Batasannya

Paket ini **bukan** file biner `libVloader.so` tertutup milik VoN yang sudah terkompilasi ulang dari biner ARM32.
Biner ARM32 (`armeabi-v7a`) tidak dapat diubah secara langsung menjadi `arm64-v8a` tanpa *source code* C/C++ aslinya.

Paket ini adalah **kerangka plugin C++17 bersih (*clean-room porting kit*) siap kompilasi** yang menghasilkan dua biner:
- `armeabi-v7a/libVloader.so` (32-bit)
- `arm64-v8a/libVloader.so` (64-bit)

### Yang SUDAH berfungsi penuh di dalam kit ini:
- Build multi-ABI (`armeabi-v7a` dan `arm64-v8a`) dengan `c++_static` dan **16 KB ELF page alignment** (wajib Android 15+).
- Deteksi nama package otomatis dari `/proc/self/cmdline` (tidak lagi hardcode daftar client).
- Pencarian folder `vloader/` lintas Scoped Storage Android 11–15+ (`Android/data/<pkg>/files/...`, `Android/media/...`, dll.).
- Pencarian base address `libGTASA.so` & `libsamp*.so` / `libsamp64.so` via `/proc/self/maps`.
- Dukungan init **AML maupun non-AML** (tidak langsung mati saat `libAML.so` tidak ada).
- Pemindai folder kategori (`skin/`, `skins/`, `vehicle/`, `weapon/`, `environment/`, `toys/`, `hud/`, `object/`, `anim/`, `data/`, `effect/`), dukungan `disabled.txt`, dan deteksi duplikat.
- Pembuat arsip **`vloader.img` format GTA SA IMG v2 (`VER2`)** asli (sektor 2048-byte, penulisan atomik).
- Diagnostik lengkap di `vloader.log` dan `status.ini` + helper pemilihan GLSL ES2/ES3 (`#version 100` vs `#version 300 es`).
- GitHub Actions workflow (`.github/workflows/build-plugin.yml`) untuk kompilasi otomatis **tanpa PC**.

### Yang BELUM ada (butuh source asli VoN atau pengembangan tambahan):
- UI overlay Dear ImGui `1.91.5` (menu in-game).
- Hook runtime lintas ABI (misalnya **Dobby** / **GlossHook** / **AML SDK**) untuk memanggil `VloaderOnGameThreadTick()` pada thread game utama, me-redirect `CStreaming`, serta `heavy entity pool rebuild` untuk replace kendaraan/skin secara live.
- Modul khusus `vloader_timecyc`, `vloader_anim`, `vloader_effect`, `DFF env-matrix`, dan `toys normalization` dari versi tertutup `1.0-beta-ui25`.

---

## Cara Kompilasi Jadi `libVloader.so` (32-bit + 64-bit)

### Opsi A — Tanpa PC (GitHub Actions, Paling Mudah)
1. Buat repository baru di GitHub.
2. Upload seluruh isi folder `Vloader-MultiABI-PortingKit/` ke repository tersebut (pastikan folder `.github/workflows/build-plugin.yml` ikut ter-upload).
3. Buka tab **Actions** → pilih workflow **Build Vloader Multi-ABI Plugin** → klik **Run workflow**.
4. Tunggu beberapa menit hingga centang hijau, lalu download artifact **`Vloader-MultiABI-Plugin`** yang berisi:
   - `armeabi-v7a/libVloader.so`
   - `arm64-v8a/libVloader.so`
   - `Vloader-MultiABI-Plugin.zip`

### Opsi B — Lokal di Linux / WSL / PC
```bash
export ANDROID_NDK_HOME=/path/ke/android-ndk-r27c
chmod +x build.sh
./build.sh
```
Hasil build ada di `dist/armeabi-v7a/libVloader.so`, `dist/arm64-v8a/libVloader.so`, dan `dist/Vloader-MultiABI-Plugin.zip`.

### Jika Ingin Menggabungkan dengan AML SDK Resmi
```bash
USE_AML_SDK=ON AML_SDK_DIR=/path/ke/aml_sdk ./build.sh
```
