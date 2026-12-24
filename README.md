# Failover Dual WAN & Manajemen Bandwidth PCQ

> Projek Kelas 10 — Implementasi jalur cadangan otomatis (*recursive failover*) dan pembagian bandwidth download merata menggunakan **PCQ (Per Connection Queue)** serta **Queue Tree** pada MikroTik RouterOS v7.22.

## 👤 Identitas Pembuat
* **Nama:** [Haerul Fahda K.F ]
* **Kelas:** [X.TJKT]

## 📋 Informasi Projek
* **Mata Pelajaran / Jenjang:** Projek Kelas 10
* **Perangkat:** MikroTik RB941-2nD (RouterOS v7.22)
* **Fitur Utama:** Recursive Failover Dual WAN + Firewall Mangle + Queue Tree (PCQ)
* **Tenggat Waktu Pengumpulan:** 25/12/2026

Topologi Failover Duel WAN & Manajemen Bandwidth PCQ
![Screenshot_20261223-231100.jpg](https://github.com/user-attachments/assets/38f32297-0d73-4496-bdf7-72d476dd4753)

## 🎯 Latar Belakang & Tujuan
Pada jaringan dengan banyak klien, koneksi internet dapat terganggu apabila jalur utama mengalami putus sambung serta bandwidth terpakai tidak merata saat unduhan besar berlangsung. Projek ini bertujuan untuk:
1. Menyediakan **jalur cadangan otomatis (failover)** antara WAN utama (`ether1`) dan WAN backup (`ether2`) menggunakan pemantauan target IP (`8.8.4.4`).
2. Membagi total bandwidth download sebesar **10 Mbps** secara adil antar klien pada jaringan LAN (`10.10.10.0/24`) menggunakan **PCQ** berbasis `dst-address`.

---

## 🌐 Topologi & Pengalamatan IP
* **WAN 1 (Utama):** `ether1` — `192.168.10.2/24` (Gateway ISP 1: `192.168.10.1`, juga terdapat `dhcp-client` aktif pada `ether1`)
* **WAN 2 (Backup):** `ether2` — `192.168.20.2/24` (Gateway ISP 2: `192.168.20.1`)
* **LAN Klien:** `ether3` — `10.10.10.1/24` (Network `10.10.10.0/24`, IP Pool `10.10.10.2-10.10.10.254`)
* **DNS Router:** `8.8.8.8`, `1.1.1.1` (`allow-remote-requests=yes`)
* **Zona Waktu:** `Asia/Jakarta`

---

## ⚙️ Ringkasan Konfigurasi

### 1. Firewall Mangle (Penandaan Koneksi & Paket)
* Menandai koneksi baru dari subnet klien `10.10.10.0/24` di chain `forward` dengan `connection-mark=con-klien`.
* Menandai paket dari koneksi `con-klien` dengan `packet-mark=pkt-klien` (`passthrough=no`) agar dapat diproses oleh *Queue Tree*.

### 2. Queue Type & Queue Tree (Bandwidth Management PCQ)
* Membuat tipe antrean `pcq-down` (`kind=pcq`, `pcq-classifier=dst-address`).
* Membuat parent `Total-Download` pada `parent=global` dengan `max-limit=10M`.
* Menambahkan child `Limit-Klien-PCQ` (`max-limit=10M`, `packet-mark=pkt-klien`, `queue=pcq-down`) di bawah `Total-Download`.

### 3. Routing & Recursive Failover
* Mengarahkan rute spesifik `8.8.4.4/32` ke gateway `192.168.10.1` (`scope=10`).
* Menetapkan rute default `0.0.0.0/0` melalui `8.8.4.4` dengan `distance=1` dan `check-gateway=ping` (`target-scope=11`) sebagai jalur utama.
* Menetapkan rute default cadangan `0.0.0.0/0` melalui `192.168.20.1` dengan `distance=2` (`scope=30`, `target-scope=10`) sebagai jalur backup.

### 4. Firewall NAT (Masquerade)
* Mengaktifkan `srcnat` (`action=masquerade`) untuk trafik keluar melalui `ether2` dan untuk trafik `src-address=10.10.10.0/24` keluar melalui `ether1`.

---

## 📁 Struktur Repositori
* `README.md` — Dokumentasi projek.
* `config.rsc` (atau `export.rsc`) — File skrip konfigurasi hasil ekspor MikroTik.
* `docs/` — Folder berisi screenshot konfigurasi, topologi, dan hasil pengujian *(opsional)*.

---

## 🧪 Catatan & Pengujian
* **Pengujian Failover:** Uji koneksi internet dari klien `10.10.10.0/24`, lalu simulasi putusnya jalur WAN 1 (`ether1` / `192.168.10.1`) dan pastikan trafik beralih ke `192.168.20.1` (`distance=2`), kemudian kembali ke jalur utama saat `8.8.4.4` kembali terjangkau.
* **Pengujian PCQ:** Uji unduhan bersamaan di beberapa perangkat klien pada `10.10.10.0/24` untuk memastikan bandwidth terbagi merata dalam batas `10M`.
* **Catatan Konfigurasi:** Pada konfigurasi saat ini, `dhcp-server` (`dhcp1`) pada `ether3` masih berstatus `disabled=yes` dan `ether1` memiliki `dhcp-client` sekaligus IP statis `192.168.10.2/24`—sesuaikan kembali saat uji coba lapangan jika diperlukan.

---
