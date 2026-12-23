/// Kutipan harian: ayat & hadits tentang dzikir.
class Kutipan {
  final String teks;
  final String sumber;

  const Kutipan({required this.teks, required this.sumber});
}

const daftarKutipan = <Kutipan>[
  Kutipan(
    teks: 'Ketahuilah dengan mengingat Allah akan menjadi tenang hati.',
    sumber: 'QS. Ar-Ra\'d: 28',
  ),
  Kutipan(
    teks: 'Orang-orang yang beriman dan hati mereka menjadi tenang dengan mengingat Allah.',
    sumber: 'QS. Ar-Ra\'d: 28',
  ),
  Kutipan(
    teks: 'Dzikir adalah cahaya di hati, keselamatan di tubuh, dan ketenangan di jiwa.',
    sumber: 'HR. Muslim',
  ),
  Kutipan(
    teks: 'Perumpamaan orang yang menyebut Tuhannya seperti pohon yang lebat buahnya.',
    sumber: 'QS. Ibrahim: 24-25',
  ),
  Kutipan(
    teks: 'Dzikir adalah kesyirikan kecil? Tidak. Dzikir adalah kesyirikan terbesar.',
    sumber: 'HR. Abu Dawud',
  ),
  Kutipan(
    teks: 'Bacalah Al-Qur\'an, karena ia akan datang pada hari Kiamat sebagai syafaat bagi para pembacanya.',
    sumber: 'HR. Muslim',
  ),
  Kutipan(
    teks: 'Sebaik-baik dzikir adalah lailahaillallah, dan sebaik-baik doa adalah alhamdulillah.',
    sumber: 'HR. Tirmidzi',
  ),
  Kutipan(
    teks: 'Tiada amal yang lebih utama daripada dzikir kepada Allah.',
    sumber: 'HR. Bukhari',
  ),
  Kutipan(
    teks: 'Dzikir adalah pohon yang tidak pernah layu, buah yang tidak pernah kering.',
    sumber: 'HR. Baihaqi',
  ),
  Kutipan(
    teks: 'Hati yang tidak mengingat Allah adalah hati yang mati.',
    sumber: 'QS. Az-Zumar: 22',
  ),
  Kutipan(
    teks: 'Beristighfarlah kepada Allah, niscaya Allah akan mengirimkan hujan yang lebat.',
    sumber: 'HR. Abu Dawud',
  ),
  Kutipan(
    teks: 'Orang yang banyak mengingat Allah di antara dua orang yang lupa akan Allah.',
    sumber: 'HR. Bukhari',
  ),
  Kutipan(
    teks: 'Subhanallah walhamdulillah wala ilaha illallah wallahu akbar.',
    sumber: 'HR. Muslim',
  ),
  Kutipan(
    teks: 'Wahai orang-orang yang beriman, ingatlah Allah dengan dzikir yang banyak.',
    sumber: 'QS. Al-Ahzab: 41',
  ),
  Kutipan(
    teks: 'Dzikir menghapus dosa seperti air memadamkan api.',
    sumber: 'HR. Tirmidzi',
  ),
];

/// Kutipan berdasarkan hari dalam tahun (berubah tiap hari).
Kutipan kutipanHariIni() {
  final hari = DateTime.now().difference(DateTime(2024)).inDays;
  return daftarKutipan[hari % daftarKutipan.length];
}
