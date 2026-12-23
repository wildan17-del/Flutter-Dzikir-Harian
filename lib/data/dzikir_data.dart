import '../models/dzikir.dart';

/// Data dzikir bawaan aplikasi (hardcode, tanpa backend).
const daftarDzikir = <Dzikir>[
  // ---------- Dzikir Pagi ----------
  Dzikir(
    id: 'subhanallah',
    bacaan: 'Subhanallah',
    arab: 'سُبْحَانَ اللَّهِ',
    arti: 'Maha Suci Allah',
    sumber: 'HR. Muslim',
    kategori: 'pagi',
    target: 33,
  ),
  Dzikir(
    id: 'alhamdulillah',
    bacaan: 'Alhamdulillah',
    arab: 'الْحَمْدُ لِلَّهِ',
    arti: 'Segala puji bagi Allah',
    sumber: 'HR. Muslim',
    kategori: 'pagi',
    target: 33,
  ),
  Dzikir(
    id: 'allahu_akbar',
    bacaan: 'Allahu Akbar',
    arab: 'اللَّهُ أَكْبَرُ',
    arti: 'Allah Maha Besar',
    sumber: 'HR. Muslim',
    kategori: 'pagi',
    target: 34,
  ),
  Dzikir(
    id: 'istighfar',
    bacaan: 'Astaghfirullah',
    arab: 'أَسْتَغْفِرُ اللَّهَ',
    arti: 'Mohon ampun kepada Allah',
    sumber: 'HR. Bukhari',
    kategori: 'pagi',
    target: 100,
  ),
  Dzikir(
    id: 'tahlil',
    bacaan: 'La ilaha illallah wahdahu la syarika lah',
    arab: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
    arti: 'Tidak ada tuhan selain Allah, tanpa sekutu bagi-Nya',
    sumber: 'HR. Muslim',
    kategori: 'pagi',
    target: 100,
  ),

  // ---------- Dzikir Petang ----------
  Dzikir(
    id: 'subhanallah_pmg',
    bacaan: 'Subhanallah',
    arab: 'سُبْحَانَ اللَّهِ',
    arti: 'Maha Suci Allah',
    sumber: 'HR. Muslim',
    kategori: 'petang',
    target: 33,
  ),
  Dzikir(
    id: 'alhamdulillah_pmg',
    bacaan: 'Alhamdulillah',
    arab: 'الْحَمْدُ لِلَّهِ',
    arti: 'Segala puji bagi Allah',
    sumber: 'HR. Muslim',
    kategori: 'petang',
    target: 33,
  ),
  Dzikir(
    id: 'allahu_akbar_pmg',
    bacaan: 'Allahu Akbar',
    arab: 'اللَّهُ أَكْبَرُ',
    arti: 'Allah Maha Besar',
    sumber: 'HR. Muslim',
    kategori: 'petang',
    target: 34,
  ),
  Dzikir(
    id: 'istighfar_pmg',
    bacaan: 'Astaghfirullah',
    arab: 'أَسْتَغْفِرُ اللَّهَ',
    arti: 'Mohon ampun kepada Allah',
    sumber: 'HR. Bukhari',
    kategori: 'petang',
    target: 100,
  ),
  Dzikir(
    id: 'tahlil_pmg',
    bacaan: 'La ilaha illallah wahdahu la syarika lah',
    arab: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
    arti: 'Tidak ada tuhan selain Allah, tanpa sekutu bagi-Nya',
    sumber: 'HR. Muslim',
    kategori: 'petang',
    target: 100,
  ),

  // ---------- Sesudah Sholat ----------
  Dzikir(
    id: 'sayyidul_istighfar',
    bacaan: 'Allahumma antas-salam wa minkas-salam, tabarakta ya dzal-jalali wal-ikram',
    arab: 'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
    arti: 'Wahai Allah, Engkaulah Pemberi keselamatan dan dari-Mu keselamatan',
    sumber: 'HR. Muslim',
    kategori: 'sholat',
    target: 1,
  ),
  Dzikir(
    id: 'sholawat',
    bacaan: "Allahumma salli 'ala Muhammad",
    arab: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
    arti: 'Ya Allah, berilah shalawat kepada Muhammad',
    sumber: 'HR. Bukhari',
    kategori: 'sholat',
    target: 10,
  ),
  Dzikir(
    id: 'tahlil_sholat',
    bacaan: 'La ilaha illallah wahdahu la syarika lah',
    arab: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
    arti: 'Tidak ada tuhan selain Allah, tanpa sekutu bagi-Nya',
    sumber: 'HR. Muslim',
    kategori: 'sholat',
    target: 10,
  ),

  // ---------- Dzikir Pilihan ----------
  Dzikir(
    id: 'hasbunallah',
    bacaan: "Hasbunallah wa ni'mal wakil",
    arab: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
    arti: 'Cukuplah Allah sebagai penolong kami dan Allah sebaik-baik pelindung',
    sumber: 'HR. Bukhari',
    kategori: 'pilihan',
    target: 10,
  ),
  Dzikir(
    id: 'hawla',
    bacaan: 'La hawla wa la quwwata illa billah',
    arab: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    arti: 'Tidak ada daya dan kekuatan kecuali dengan pertolongan Allah',
    sumber: 'HR. Bukhari',
    kategori: 'pilihan',
    target: 10,
  ),
  Dzikir(
    id: 'rabbi_zidni',
    bacaan: "Rabbi zidni 'ilman nafi'an",
    arab: 'رَبِّ زِدْنِي عِلْمًا نَافِعًا',
    arti: 'Ya Tuhanku, tambahkanlah ilmu yang bermanfaat bagiku',
    sumber: 'HR. Ibnu Majah',
    kategori: 'pilihan',
    target: 10,
  ),
];

/// Cari dzikir berdasarkan kategori.
List<Dzikir> dzikirPerKategori(String kategori) =>
    daftarDzikir.where((d) => d.kategori == kategori).toList();

/// Kategori yang cocok dengan waktu sekarang (pagi 04-11, petang 15-19, selain itu pagi).
String kategoriWaktuSekarang() {
  final jam = DateTime.now().hour;
  if (jam >= 15 && jam < 19) return 'petang';
  return 'pagi';
}
