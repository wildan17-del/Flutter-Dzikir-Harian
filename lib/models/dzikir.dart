import 'package:flutter/material.dart';

/// Model data dzikir: bacaan, arti, jumlah target, dan kategorinya.
class Dzikir {
  final String id;
  final String bacaan; // latin
  final String arab; // teks Arab
  final String arti; // terjemahan Indonesia
  final String sumber; // sumber hadits
  final String kategori; // 'pagi' | 'petang' | 'sholat' | 'pilihan' | 'kustom'
  final int target; // jumlah pengulangan, mis. 33

  const Dzikir({
    required this.id,
    required this.bacaan,
    required this.arab,
    required this.arti,
    required this.sumber,
    required this.kategori,
    this.target = 33,
  });
}

/// Daftar kategori yang tampil di beranda, lengkap dengan warna khas.
class Kategori {
  final String id;
  final String nama;
  final String deskripsi;
  final String ikon; // nama ikon material
  final Color warna; // warna khas kategori
  final Color warnaMuda; // versi transparan untuk background

  const Kategori({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.ikon,
    required this.warna,
    required this.warnaMuda,
  });
}

const daftarKategori = [
  Kategori(
    id: 'pagi',
    nama: 'Dzikir Pagi',
    deskripsi: 'Dzikir di waktu pagi',
    ikon: 'wb_sunny',
    warna: Color(0xFFF9A825), // kuning hangat
    warnaMuda: Color(0xFFFFF8E1),
  ),
  Kategori(
    id: 'petang',
    nama: 'Dzikir Petang',
    deskripsi: 'Dzikir di waktu petang',
    ikon: 'nights_stay',
    warna: Color(0xFF6A1B9A), // ungu
    warnaMuda: Color(0xFFF3E5F5),
  ),
  Kategori(
    id: 'sholat',
    nama: 'Sesudah Sholat',
    deskripsi: 'Dzikir setelah sholat fardu',
    ikon: 'mosque',
    warna: Color(0xFF2E7D32), // hijau
    warnaMuda: Color(0xFFE8F5E9),
  ),
  Kategori(
    id: 'pilihan',
    nama: 'Dzikir Pilihan',
    deskripsi: 'Dzikir pilihan sehari-hari',
    ikon: 'favorite',
    warna: Color(0xFFD81B60), // merah muda
    warnaMuda: Color(0xFFFCE4EC),
  ),
  Kategori(
    id: 'kustom',
    nama: 'Dzikir Kustom',
    deskripsi: 'Rutinitas dzikir buatanmu',
    ikon: 'edit',
    warna: Color(0xFF1565C0), // biru
    warnaMuda: Color(0xFFE3F2FD),
  ),
];

/// Cari kategori by id.
Kategori kategoriById(String id) =>
    daftarKategori.firstWhere((k) => k.id == id, orElse: () => daftarKategori[0]);
