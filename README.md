# Build Script untuk Redwood (Kernel 6.18)

Skrip untuk mengunduh source PenguinOS dan membangun ROM untuk **Poco X5 pro 5G (redwood)** dengan kernel **6.18**. Build bersifat **non-official**

## Isi

```
~/setup/
├── build.sh      # skrip utama
└── redwood.xml   # local manifest untuk device redwood
```

## Kebutuhan

- Linux 64-bit (disarankan Ubuntu 22.04 atau lebih baru)
- Disk kosong minimal sekitar 200 GB, RAM 16 GB atau lebih
- `git`, `git-lfs`, dan [`repo`](https://source.android.com/docs/setup/download#installing-repo)
- Paket build AOSP umum (`build-essential`, `python3`, `zip`, `unzip`, `curl`, dan lainnya)

## Cara pakai

Jalankan dari **folder kosong**:

```bash
mkdir ~/p && cd ~/p
~/setup/build.sh -i
```

## Opsi

| Opsi | Fungsi |
|------|--------|
| `-i` | Jalankan installclean sebelum build |
| `-s` | Lewati download dan sync, langsung build (untuk build ulang) |

## Variabel lingkungan

| Variabel | Default | Fungsi |
|----------|---------|--------|
| `ROM_MANIFEST` | `https://github.com/penguin-redwood/manifest` | Manifest ROM |
| `ROM_BRANCH` | `celerity` | Branch manifest ROM (dipakai saat `repo init`) |

Contoh:

```bash
ROM_BRANCH=nama-branch ~/setup/build.sh -i
```

## Alur kerja

1. `repo init` dari manifest ROM (`--git-lfs`), hanya jika folder belum berisi source.
2. Menyalin `redwood.xml` ke `.repo/local_manifests/`.
3. `repo sync`.
4. Memeriksa bahwa device tree adalah versi 6.18 dan file kernel `Image` tersedia.
5. Build: `./rom-build.sh redwood -t user`.
6. Mencari zip hasil build dan menyalin `boot.img`, `vendor_boot.img`, `dtbo.img` ke `images/`.

## Hasil build

- ROM (zip flashable): di root tree atau di `out/target/product/redwood/`. Lokasi persisnya ditampilkan di akhir skrip.
- Image untuk fastboot: `images/boot.img`, `images/vendor_boot.img`, `images/dtbo.img`.
