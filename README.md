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

*(Silakan sesuaikan pembagian peran di atas dengan pembagian tugas aktual kelompokmu.)*

---

## Latar Belakang & Justifikasi Blockchain

### Masalah
Surat resmi dan dokumen administrasi rentan dipalsukan atau diubah isinya secara diam-diam setelah diterbitkan, sementara proses verifikasi manual membutuhkan waktu lama dan bergantung pada satu pihak terpusat.

### Solusi & Mengapa Blockchain?
- **Integritas & Bukti Waktu (*Timestamp*):** Dengan menyimpan hash dokumen (`bytes32`) dan `block.timestamp` di blockchain, perubahan 1 karakter saja pada dokumen *off-chain* akan menghasilkan hash berbeda sehingga langsung terdeteksi saat diverifikasi.
- **Audit Trail & Manajemen Versi:** Pembaruan dokumen tidak menghapus riwayat lama, melainkan menautkan versi lama ke versi baru (`supersede`) dan mencatatnya melalui *event* (`DocumentRegistered`, `DocumentSuperseded`).
- **Efisiensi Biaya (*On-Chain* vs *Off-Chain*):** Berkas asli tetap disimpan *off-chain* (misalnya di penyimpanan lokal/instansi), sedangkan blockchain hanya menyimpan hash dan metadata ringkas untuk menekan konsumsi *gas*.

---

## Struktur Repositori

```text
├── contracts/
│   └── DocumentVerification.sol   # Smart contract utama (Solidity 0.8.24)
├── tests/
│   └── test_cases.md              # Dokumentasi >= 10 skenario pengujian & bukti hasil
├── docs/
│   └── architecture_and_security.md # Diagram arsitektur, alur transaksi, & analisis risiko
├── scripts/
│   └── (opsional) skrip helper / ABI
├── .gitignore
└── README.md
```

---

## Spesifikasi Smart Contract

- **Nama Kontrak:** `DocumentVerification`
- **Versi Compiler:** `0.8.24` (`pragma solidity 0.8.24;`)
- **Jaringan Deployment:** Remix VM (Cancun) / Local Testnet
- **Contract Address:** `<ISI_ALAMAT_CONTRACT_HASIL_DEPLOY_DI_REMIX>` *(contoh: `0xd9145CCE52D386f254917e481eB44e9943F39138`)*
- **Chain ID:** `<ISI_CHAIN_ID>` *(contoh: `1` / `1337` / `31337` sesuai environment yang dipakai)*

### Komponen Utama
- **Struktur Data:** `struct DocumentRecord` (`docHash`, `issuer`, `timestamp`, `supersededBy`, `exists`) dan `mapping(bytes32 => DocumentRecord)`.
- **Access Control:** `onlyOwner` (mengatur daftar `authorizedIssuers` via `setIssuer`) dan `onlyIssuer` (membatasi hak `register` dan `supersede`).
- **Fungsi Utama:**
  1. `register(bytes32 _docHash)` — Mendaftarkan hash dokumen baru beserta penandatangan dan waktu blok.
  2. `verify(bytes32 _docHash)` — Memeriksa keberadaan dokumen, penerbit, waktu pencatatan, hash pengganti, dan status apakah masih versi terbaru (`isLatest`).
  3. `supersede(bytes32 _oldHash, bytes32 _newHash)` — Mengganti dokumen lama dengan hash versi baru tanpa menghapus jejak versi sebelumnya.
  4. `setIssuer(address _issuer, bool _allowed)` — Menambah atau mencabut hak akses penerbit dokumen oleh `owner`.
- **Events (Audit Trail):** `IssuerUpdated`, `DocumentRegistered`, `DocumentSuperseded`.
- **Custom Errors:** `Unauthorized`, `InvalidAddress`, `InvalidHash`, `DocumentAlreadyExists`, `DocumentNotFound`, `AlreadySuperseded`.

---

## Cara Menjalankan & Menguji di Remix IDE

1. Buka [Remix IDE](https://remix.ethereum.org) melalui browser.
2. Buat atau unggah file `contracts/DocumentVerification.sol` ke dalam workspace Remix.
3. Buka tab **Solidity Compiler** (ikon huruf **S** di panel kiri):
   - Pilih versi compiler **`0.8.24`**.
   - Klik **Compile DocumentVerification.sol** hingga muncul tanda centang hijau.
4. Buka tab **Deploy & Run Transactions** (ikon Ethereum di panel kiri):
   - Pada **ENVIRONMENT**, pilih **`Remix VM (Cancun)`** (menggunakan akun simulasi latihan).
   - Pastikan kontrak **`DocumentVerification`** terpilih, lalu klik **Deploy**.
5. Uji alur utama pada panel **Deployed Contracts**:
   - **Register:** Masukkan hash `bytes32` (contoh: `0x4a7f9c2e1b8d4063a5f1c8e2d9b47061c3e5a7f92b4d6081e2c4a6f80b1d3e57`) ke fungsi `register`, lalu klik **transact**.
   - **Verify:** Masukkan hash yang sama ke fungsi `verify` dan klik **call** untuk memastikan `exists = true` dan `isLatest = true`.
   - **Supersede:** Masukkan `_oldHash` (`0x4a7f...3e57`) dan `_newHash` (`0x9d2e4f6a8b0c1d3e5f7a9b2c4d6e8f0123456789abcdef0123456789abcdef01`) ke fungsi `supersede`, lalu klik **transact**. Panggil `verify` pada `_oldHash` untuk memastikan `isLatest` berubah menjadi `false` dan `supersededBy` mengarah ke `_newHash`.

---

## Ringkasan Pengujian (10 Test Case)

| ID | Kategori | Skenario | Hasil Diharapkan | Status |
| --- | --- | --- | --- | --- |
| TC-01 | Positif | Deploy kontrak menetapkan `owner` & `issuer` awal | `owner` = deployer, `authorizedIssuers[owner]` = `true` | Lulus |
| TC-02 | Positif | `register` dokumen valid oleh `issuer` berwenang | Transaksi sukses, data tersimpan, event `DocumentRegistered` muncul | Lulus |
| TC-03 | Positif | `verify` dokumen yang sudah terdaftar | Mengembalikan `exists: true`, `issuer`, `timestamp`, `isLatest: true` | Lulus |
| TC-04 | Positif | `verify` hash dokumen yang diubah / tidak terdaftar | Mengembalikan `exists: false`, `isLatest: false` | Lulus |
| TC-05 | Positif | `supersede` dokumen lama dengan hash versi baru | Versi lama `isLatest: false`, versi baru `isLatest: true`, event `DocumentSuperseded` muncul | Lulus |
| TC-06 | Negatif | `register` dengan hash kosong (`0x000...000`) | Transaksi *revert* dengan `InvalidHash` | Lulus |
| TC-07 | Negatif | `register` dengan hash yang sudah pernah didaftarkan | Transaksi *revert* dengan `DocumentAlreadyExists` | Lulus |
| TC-08 | Negatif | `supersede` dengan `_oldHash == _newHash` | Transaksi *revert* dengan `InvalidHash` | Lulus |
| TC-09 | State | `supersede` berulang pada dokumen lama yang sudah diganti | Transaksi *revert* dengan `AlreadySuperseded` | Lulus |
| TC-10 | Access Control | Pemanggilan `register` / `supersede` oleh akun non-issuer | Transaksi *revert* dengan `Unauthorized` | Lulus |

---

## Analisis Keamanan & Keterbatasan

1. **Penyalahgunaan Akun Issuer (*Single Point of Failure*):** Jika kunci privat akun `owner` atau `issuer` bocor, pihak tidak sah dapat mendaftarkan dokumen palsu. *Mitigasi:* Pembatasan hak akses berbasis `onlyOwner` dan `onlyIssuer`, serta kemampuan mencabut akses melalui `setIssuer(address, false)`.
2. **Pemalsuan Dokumen Sebelum Pencatatan (*Garbage In, Garbage Out*):** Smart contract menjamin integritas sejak hash dicatat, tetapi tidak dapat memvalidasi kebenaran isi dokumen *off-chain* sebelum di-hash. *Mitigasi:* Prosedur verifikasi administratif oleh `issuer` sebelum memanggil `register`.
3. **Manipulasi Timestamp Blok Skala Kecil:** Validator/penambang memiliki toleransi pergeseran `block.timestamp` beberapa detik. *Mitigasi:* Toleransi ini dapat diterima untuk pencatatan administratif harian dan tidak memengaruhi urutan versi dokumen.
4. **Privasi Data On-Chain:** Semua data dan parameter transaksi di blockchain bersifat publik. *Mitigasi:* Hanya nilai hash (`bytes32`) yang disimpan *on-chain*, sedangkan dokumen asli disimpan *off-chain*.

---

## Analisis Konsumsi Gas

| Fungsi | Tipe Operasi | Estimasi Gas Used | Keterangan |
| --- | --- | --- | --- |
| `Deployment` | Write (Constructor) | `<ISI_GAS_DEPLOY>` | Satu kali saat kontrak di-deploy |
| `register(bytes32)` | Write (Transact) | `<ISI_GAS_REGISTER>` | Menyimpan `struct` baru ke *storage* + emit event |
| `supersede(bytes32,bytes32)` | Write (Transact) | `<ISI_GAS_SUPERSEDE>` | Memperbarui `supersededBy` lama + simpan versi baru |
| `verify(bytes32)` | Read (Call) | `0 gas` (off-chain call) | Membaca state tanpa mengubah data blockchain |
