# Optimasi Debit Pompa Sistem Tiga Tangki: fmincon vs Genetic Algorithm

Tugas Besar Pemrosesan Sinyal dan Optimisasi, kelas B, Semester Ganjil 2026/2027.

Program MATLAB ini mencari debit dua pompa, q1 dan q2, agar air di tangki 3 mencapai ketinggian target dengan daya pompa sekecil mungkin. Masalahnya diselesaikan secara analitik (syarat KKT), dengan `fmincon`, dan dengan Genetic Algorithm yang ditulis sendiri mengikuti buku Rao, lalu hasilnya dibandingkan. Penjelasan model, penurunan rumus, dan analisis hasil ada di PPT.

## Anggota dan peran

| Nama | NRP | Peran | File |
| --- | --- | --- | --- |
| Adika Rasendriya Arya Putra | 5009241033 | Ketua dan perumus masalah | Repo, `README.md`, `tinggi_tunak.m`, `objektif.m`, `kendala.m` |
| Harits Dananjaya Surya Atmaja | 5009241137 | Pemrogram metode analitik dan numerik | `solusi_analitik.m`, `main_fmincon.m`, `bandingkan.m` |
| Bachrul Fikri Achmad | 5009241117 | Pemrogram Genetic Algorithm | `ga_manual.m`, `main_ga.m` |
| Dzakwano Suharyanto | 5009241145 | PPT dan video | `model_tangki.m`, `jalankan_semua.m`, folder `hasil/` |

## Masalah optimasi

```math
\min_{q_1,\,q_2} \; P = \rho\, g\,(q_1 h_1 + q_2 h_2)
```

```math
\text{dengan} \quad h_3 \ge 30 \text{ cm}, \qquad h_1 \le 62 \text{ cm}, \qquad 0 \le q_1,\, q_2 \le 120 \text{ mL/s}
```

P adalah daya hidrolik kedua pompa, sedangkan h1, h2, dan h3 adalah ketinggian air saat tunak yang dihitung dari model tiga tangki Widjiantoro dkk. (arXiv:2304.04144). Daya dihitung dengan asumsi tiap pompa mengalirkan air ke dasar tangkinya, sehingga melawan kolom air setinggi h1 atau h2 (paper tidak menyebut letak masukan pompa). Kalau pompa mengisi dari atas tangki, P sebanding dengan q1 + q2 dan optimumnya pindah ke q2 = 0 dengan q1 ≈ 48,7 mL/s. Di dalam kode, debit memakai satuan mL/s, ketinggian cm, dan daya mW.

## Cara menjalankan

1. Buka MATLAB dan pindah ke folder `kode/`.
2. Ketik `jalankan_semua` di Command Window.
3. Gambar, tabel, dan log tersimpan di folder `hasil/`.

Kalau ingin per tahap, jalankan berurutan: `solusi_analitik`, `main_fmincon`, `main_ga`, lalu `bandingkan`.

Kebutuhan:

- MATLAB R2026b dengan Optimization Toolbox (untuk `fmincon`).
- Global Optimization Toolbox, hanya untuk fungsi `ga` bawaan. Kalau tidak ada, bagian itu dilewati otomatis.

## Struktur repo

```
identifikasi-tiga-tangki-pso/
├── README.md
├── kode/
│   ├── tinggi_tunak.m      ketinggian air tunak dari debit pompa
│   ├── objektif.m          fungsi tujuan: daya pompa P
│   ├── kendala.m           kendala ketinggian tangki 3 dan tangki 1
│   ├── solusi_analitik.m   solusi analitik (KKT) dan solusi grafis
│   ├── main_fmincon.m      fmincon dari 20 titik awal acak
│   ├── ga_manual.m         Genetic Algorithm tulis sendiri (Rao 13.2.5)
│   ├── main_ga.m           GA manual (kode biner dan Gray) dan ga bawaan
│   ├── model_tangki.m      simulasi dinamis untuk mengecek hasil
│   ├── bandingkan.m        tabel dan grafik perbandingan
│   └── jalankan_semua.m    menjalankan semua tahap berurutan
└── hasil/                  gambar, tabel, dan log
```

## Hasil

Solusi analitik: q1 = q2 = 33,93 mL/s dengan daya minimum P* = 199,73 mW. Metode lainnya masing-masing dijalankan 20 kali.

| Metode | q1 (mL/s) | q2 (mL/s) | P (mW) | Selisih P rata-rata (%) | Run berhasil | Evaluasi fungsi rata-rata |
| --- | --- | --- | --- | --- | --- | --- |
| Analitik (KKT) | 33,93 | 33,93 | 199,73 | 0 | - | - |
| `fmincon` | 33,93 | 33,93 | 199,73 | 0,000 | 20 dari 20 | 32,2 |
| GA biner | 34,25 | 33,31 | 199,69 | 2,245 | 14 dari 20 | 5050 |
| GA Gray | 34,25 | 33,31 | 199,69 | 0,304 | 19 dari 20 | 5050 |
| `ga` bawaan | 34,02 | 33,76 | 199,72 | 5,243 | 8 dari 20 | 3640 |

Kolom q1, q2, dan P diambil dari run terbaik tiap metode. Sebuah run dianggap berhasil jika P paling banyak 1% di atas P* dan pelanggaran kendalanya paling besar 0,1 cm. Angka lengkap, termasuk waktu komputasi, ada di `hasil/perbandingan.csv`.

GA manual selalu berjalan 100 generasi (50 + 100 × 50 = 5.050 evaluasi), karena uji konvergensi Langkah 7 sengaja dimatikan (sfmax = 0) agar setiap run memakai anggaran evaluasi yang sama. Waktu komputasi tidak sepenuhnya sebanding: `ga_manual` menghitung satu populasi dalam sekali panggil, sedangkan `fmincon` dan `ga` bawaan memanggil `objektif` satu titik per panggilan. Karena itu pembanding yang adil adalah jumlah evaluasi fungsi.

![Hasil 20 run tiap metode di sekitar titik optimum](hasil/hasil_semua_run.png)

## Video demo

Link video (Google Drive): https://drive.google.com/file/d/1KpJIV-ElFbIWpgbj9lcRxxnyEKjk-Osb/view?usp=drivesdk

## Referensi

1. B. L. Widjiantoro, K. Indriawati, M. K. Wafi, "Adaptive Covariance Kalman Filtering and Nonlinear Decoupling Control via Feedback Linearization for a Three-Tank Process," arXiv:2304.04144, 2023. Versi pertamanya di arXiv (v1, April 2023) berjudul "Adaptive Kalman Filtering with Exact Linearization and Decoupling Control on Three-Tank Process".
2. S. S. Rao, *Engineering Optimization: Theory and Practice*, 5th ed. Wiley, 2020.
