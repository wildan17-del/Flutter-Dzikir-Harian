/// Data doa harian (terpisah dari dzikir).
class DoaHarian {
  final String id;
  final String nama;
  final String arab;
  final String latin;
  final String arti;
  final String sumber;

  const DoaHarian({
    required this.id,
    required this.nama,
    required this.arab,
    required this.latin,
    required this.arti,
    required this.sumber,
  });
}

const daftarDoa = <DoaHarian>[
  // ---------- Doa Sebelum Tidur ----------
  DoaHarian(
    id: 'tidur',
    nama: 'Doa Sebelum Tidur',
    arab: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    latin: "Bismika Allahumma amutu wa ahya",
    arti: 'Dengan nama-Mu ya Allah, aku mati dan aku hidup',
    sumber: 'HR. Bukhari',
  ),
  DoaHarian(
    id: 'tidur2',
    nama: 'Doa Masuk Kamar Tidur',
    arab: 'اللَّهُمَّ بِاسْمِكَ أَعُوذُ بِكَ مِنْ شَرِّ مَا خَلَقْتَ',
    latin: "Allahumma bismika a'udzu bika min syarri ma khalaqt",
    arti: 'Ya Allah, dengan nama-Mu aku berlindung dari kejahatan sesuatu yang Engkau ciptakan',
    sumber: 'HR. Muslim',
  ),

  // ---------- Doa Bangun Tidur ----------
  DoaHarian(
    id: 'bangun',
    nama: 'Doa Bangun Tidur',
    arab: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
    latin: "Alhamdulillahilladzi ahyana ba'da ma amatana wa ilayhin nusyur",
    arti: 'Segala puji bagi Allah yang telah menghidupkan kami setelah mematikan kami, dan kepada-Nya kami kembali',
    sumber: 'HR. Bukhari',
  ),

  // ---------- Doa Masuk Kamar Mandi ----------
  DoaHarian(
    id: 'kamar_mandi',
    nama: 'Doa Masuk Kamar Mandi',
    arab: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
    latin: "Allahumma inni a'udzu bika minal khubutsi wal khabaits",
    arti: 'Ya Allah, aku berlindung kepada-Mu dari segala kotoran dan penyakit',
    sumber: 'HR. Bukhari',
  ),

  // ---------- Doa Makan ----------
  DoaHarian(
    id: 'makan',
    nama: 'Doa Sebelum Makan',
    arab: 'بِسْمِ اللَّهِ وَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
    latin: "Bismillahi walakal hamdu walakasy syukr",
    arti: 'Dengan nama-Mu ya Allah, segala puji dan syukur untuk-Mu',
    sumber: 'HR. Bukhari',
  ),
  DoaHarian(
    id: 'makan_selesai',
    nama: 'Doa Sesudah Makan',
    arab: 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مِنَ الْمُسْلِمِينَ',
    latin: "Alhamdulillahilladzi ath'amana wa saqana wa ja'alanasil muslimin",
    arti: 'Segala puji bagi Allah yang telah memberi makan dan minum kami, serta menjadikan kami orang Muslim',
    sumber: 'HR. Abu Dawud',
  ),

  // ---------- Doa Keluar Rumah ----------
  DoaHarian(
    id: 'keluar_rumah',
    nama: 'Doa Keluar Rumah',
    arab: 'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    latin: "Bismillahi tawakkaltu 'alallah wa la haula wa la quwwata illa billah",
    arti: 'Dengan nama Allah, aku bertawakal kepada Allah. Tiada daya dan kekuatan kecuali dengan pertolongan Allah',
    sumber: 'HR. Abu Dawud',
  ),

  // ---------- Doa Masuk Rumah ----------
  DoaHarian(
    id: 'masuk_rumah',
    nama: 'Doa Masuk Rumah',
    arab: 'بِسْمِ اللَّهِ وَلَجْنَا وَبِسْمِ اللَّهِ خَرَجْنَا وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
    latin: "Bismillahi walajna wa bismillahi kharajna wa 'alallah rabbbina tawakkalna",
    arti: 'Dengan nama Allah kami masuk, dengan nama Allah kami keluar, dan kepada Allah kami bertawakal',
    sumber: 'HR. Abu Dawud',
  ),

  // ---------- Doa Ketakutan ----------
  DoaHarian(
    id: 'takut',
    nama: 'Doa Ketakutan',
    arab: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ هَمْلٍ وَحَزَنٍ وَعَجْزٍ وَكَسَلٍ',
    latin: "Allahumma inni a'udzu bika min hamlin wa huzni wa ajzi wa kasal",
    arti: 'Ya Allah, aku berlindung kepada-Mu dari ketergelinciran, kesedihan, kelemahan, dan kemalasan',
    sumber: 'HR. Bukhari',
  ),

  // ---------- Doa Masuk Masjid ----------
  DoaHarian(
    id: 'masuk_masjid',
    nama: 'Doa Masuk Masjid',
    arab: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    latin: "Allahummaktah li abwaba rahmatik",
    arti: 'Ya Allah, bukakanlah untukku pintu-pintu rahmat-Mu',
    sumber: 'HR. Muslim',
  ),

  // ---------- Doa Sesudah Sholat ----------
  DoaHarian(
    id: 'sesudah_sholat',
    nama: 'Doa Sesudah Sholat',
    arab: 'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
    latin: "Allahumma a'inni 'ala dzikrika wa syukrika wa husni ibadatik",
    arti: 'Ya Allah, tolonglah aku untuk berdzikir, bersyukur, dan beribadah dengan baik kepada-Mu',
    sumber: 'HR. Abu Dawud',
  ),
];

/// Cari doa berdasarkan kategori waktu (untuk pengingat).
List<DoaHarian> doaPagi() => [
      daftarDoa[3], // sebelum makan
      daftarDoa[6], // keluar rumah
      daftarDoa[9], // masuk masjid
    ];

List<DoaHarian> doaPetang() => [
      daftarDoa[0], // sebelum tidur
      daftarDoa[1], // masuk kamar tidur
      daftarDoa[7], // masuk rumah
    ];
