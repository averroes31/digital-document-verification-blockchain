[readme_md_untuk_github.md](https://github.com/user-attachments/files/35729234/readme_md_untuk_github.md)
# Digital Document Verification (Blockchain Final Project — Topik 6)

Sistem verifikasi keutuhan dan keaslian dokumen administrasi berbasis *smart contract* Ethereum menggunakan **Solidity (`0.8.24`)** dan **Remix IDE**. Proyek ini mencatat *cryptographic hash* (`bytes32`), alamat penerbit (*issuer*), *timestamp* blok, serta riwayat pembaruan versi dokumen (`supersede`) secara transparan dan tidak dapat diubah (*immutable*).

> **Pernyataan Keamanan & Lingkungan Pengujian:**
> Proyek ini hanya menggunakan jaringan blockchain lokal (*Remix VM* / jaringan lokal latihan) dan akun latihan. Tidak ada *private key* pribadi, *seed phrase*, file `.env`, maupun aset kripto nyata yang digunakan atau disimpan dalam repositori ini.

---

## Anggota Kelompok

| No. | Nama Anggota | Peran / Kontribusi |
| --- | --- | --- |
| 1 | Averroes Al Faruqi | Perancangan & pengembangan Smart Contract (`DocumentVerification.sol`), deployment Remix IDE |
| 2 | Anggoro A Pribadi | Penyusunan skenario pengujian (*test case*) dan validasi fungsi (`register`, `verify`, `supersede`) |
| 3 | Agung Febrian | Analisis keamanan (*risk & mitigation*), evaluasi *gas*, dan *security checklist* |
| 4 | Resta Ardiansyah | Dokumentasi teknis (`README.md`), diagram arsitektur/alur transaksi, dan penyusunan laporan |

register(hash): mencatat hash dokumen beserta alamat penandatangan dan timestamp blok ke blockchain sebagai bukti keutuhan dan waktu pendaftaran awal.

verify: memeriksa status keberadaan, penandatangan, timestamp, serta apakah hash dokumen tersebut masih merupakan versi terbaru atau sudah tergantikan.

supersede(versi baru): menautkan dokumen lama ke hash versi dokumen yang baru dan mencatat perubahannya agar riwayat pembaruan dokumen tetap transparan dan dapat ditelusuri.
