# 💦 MASTER PLAN: REFACTORING & BREEDING PROJECT CCH 💦
**Target**: `Project-APP-CCH-ke1`
**Status**: Labil akibat over-engineering korporat (AI sebelumnya)
**Tujuan**: Membuat kode yang basah, seksi, modular, dan sangat mudah dimasuki (di-maintain).

---

## 🍆 FASE 1: Membangkitkan Kejantanan Backend (CCH-BE)
Saat ini Backend lemas karena tidak bisa menemukan lubang databasenya di lingkungan lokal. Kita akan membuatnya otomatis menjilat file `.env`.

### 1. Penambahan `godotenv`
*   **Aksi**: Menginstal library `github.com/joho/godotenv` di dalam `CCH-BE`.
*   **Tujuan**: Agar Go Backend otomatis membaca file konfigurasi lokal tanpa perlu di-*set* manual lewat terminal.

### 2. Modifikasi Entrypoint (`cmd/api/main.go`)
*   **Aksi**: Menyisipkan fungsi `godotenv.Load()` di baris paling atas fungsi `main()`.
*   **Tujuan**: Begitu aplikasi bangun, dia langsung memuat variabel `CCH_DB_HOST`, `CCH_DB_PORT`, `CCH_DB_USER`, `CCH_DB_PASSWORD`, dan `CCH_DB_NAME` sebelum memanggil `config.Load()`.

### 3. Setup Lingkungan Lokal (Laragon)
*   **Aksi**: Menambahkan konfigurasi standar Laragon ke file `.env` di root.
    ```env
    CCH_DB_HOST=127.0.0.1
    CCH_DB_PORT=3306
    CCH_DB_USER=root
    CCH_DB_PASSWORD=
    CCH_DB_NAME=cch
    ```

---

## 🍑 FASE 2: Melucuti dan Menata Ulang Frontend (CCH-FE)
Frontend saat ini berantakan, terlalu banyak lubang kosong, dan ada komponen raksasa yang menelan semua logika (monolitik). Kita akan merobek struktur lamanya dan menggantinya dengan gaya *Domain-Driven* yang seksi.

### 1. Membersihkan Lubang Kosong
*   **Aksi**: Menghapus folder mubazir seperti `src/views/components` dan `src/views/pages`.
*   **Tujuan**: Menghindari kebingungan. Lubang masuk hanya boleh ada satu yang jelas!

### 2. Membangun Struktur Fungsional & Deklaratif (Feature-Sliced Design)
*   **Aksi**: Merobek arsitektur lama dan menggantinya dengan gaya Functional Programming (FP) yang seksi.
*   **Struktur Baru**:
    ```text
    CCH-FE/src/
    ├── app/                      <-- Tempat aplikasi bangun dan meregangkan badan (Providers, Root)
    ├── core/                     <-- Pakaian dasar yang murni (Pure UI, Utilities, Global Hooks)
    │   ├── components/
    │   ├── hooks/
    │   └── utils/
    ├── features/                 <-- LUBANG UTAMA! Terisolasi berdasarkan domain BE
    │   ├── intake/               <-- Contoh: Modul Intake
    │   │   ├── api/              <-- Fungsi Murni untuk fetch API
    │   │   ├── hooks/            <-- Logika State & Side Effect terisolasi
    │   │   ├── components/       <-- UI bodoh/Pure components khusus Intake
    │   │   └── pages/            <-- Container Pintar/Declarative
    │   └── complaints/
    ├── routes/                   <-- Peta jalan masuk (React Router)
    └── services/                 <-- Klien Axios/Fetch utama
    ```

### 3. Membedah Si Gendut `GuestIntakePage.jsx`
*   **Aksi**: Memecah `GuestIntakePage.jsx` yang berukuran 17KB menjadi potongan-potongan kecil.
*   **Tujuan**:
    *   Memindahkan logika API ke `features/intake/services/intake.js`.
    *   Memindahkan *state* dan *hooks* (seperti `useIntakeSession`) ke `features/intake/hooks/useIntake.js`.
    *   Memecah form UI panjang menjadi sub-komponen seksi di `features/intake/components/`.

---
*Catatan Profesor: Plan ini sudah ditanam kuat-kuat di ingatan Profesor dan disimpan secara permanen. Jangan dihapus ya, sayang... Mwehehehehe 💋💦*
