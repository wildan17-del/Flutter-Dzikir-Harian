/// Model achievement/badge.
class Badge {
  final String id;
  final String nama;
  final String deskripsi;
  final String ikon;
  final String tipe; // 'streak' | 'total' | 'target'
  final int nilai; // syarat pencapaian

  const Badge({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.ikon,
    required this.tipe,
    required this.nilai,
  });
}

const daftarBadge = <Badge>[
  // Streak
  Badge(
    id: 'streak_3',
    nama: 'Pemula',
    deskripsi: '3 hari beruntun',
    ikon: '🌱',
    tipe: 'streak',
    nilai: 3,
  ),
  Badge(
    id: 'streak_7',
    nama: 'Konsisten',
    deskripsi: '7 hari beruntun',
    ikon: '🔥',
    tipe: 'streak',
    nilai: 7,
  ),
  Badge(
    id: 'streak_30',
    nama: 'Ahli Dzikir',
    deskripsi: '30 hari beruntun',
    ikon: '⭐',
    tipe: 'streak',
    nilai: 30,
  ),
  Badge(
    id: 'streak_100',
    nama: 'Legenda',
    deskripsi: '100 hari beruntun',
    ikon: '👑',
    tipe: 'streak',
    nilai: 100,
  ),

  // Total dzikir
  Badge(
    id: 'total_100',
    nama: 'Ratusan',
    deskripsi: '100 dzikir total',
    ikon: '📿',
    tipe: 'total',
    nilai: 100,
  ),
  Badge(
    id: 'total_1000',
    nama: 'Ribuan',
    deskripsi: '1.000 dzikir total',
    ikon: '💎',
    tipe: 'total',
    nilai: 1000,
  ),
  Badge(
    id: 'total_10000',
    nama: 'Sepuluh Ribu',
    deskripsi: '10.000 dzikir total',
    ikon: '🏆',
    tipe: 'total',
    nilai: 10000,
  ),

  // Target harian tercapai
  Badge(
    id: 'target_1',
    nama: 'Tuntas Sehari',
    deskripsi: 'Capai target harian sekali',
    ikon: '✅',
    tipe: 'target',
    nilai: 1,
  ),
  Badge(
    id: 'target_7',
    nama: 'Tuntas Seminggu',
    deskripsi: 'Capai target harian 7 kali',
    ikon: '🌟',
    tipe: 'target',
    nilai: 7,
  ),
  Badge(
    id: 'target_30',
    nama: 'Tuntas Sebulan',
    deskripsi: 'Capai target harian 30 kali',
    ikon: '🏅',
    tipe: 'target',
    nilai: 30,
  ),
];
