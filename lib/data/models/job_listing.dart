/// Welp-themed job listing data for the アルバイト (part-time job) system.
class JobListing {
  final String id;
  final String nameJp;
  final String nameEn;
  final int hourlyWage;
  final int durationHours;
  final bool isFoodService;
  final int requiredSkill;
  final String descriptionJp;
  final String descriptionEn;

  const JobListing({
    required this.id,
    required this.nameJp,
    required this.nameEn,
    required this.hourlyWage,
    required this.durationHours,
    required this.isFoodService,
    required this.requiredSkill,
    required this.descriptionJp,
    required this.descriptionEn,
  });

  int get totalWage => hourlyWage * durationHours;
  int get durationMinutes => durationHours * 60;

  String name(String lang) => lang == 'jp' ? nameJp : nameEn;
  String description(String lang) =>
      lang == 'jp' ? descriptionJp : descriptionEn;
}

const List<JobListing> welpJobListings = [
  JobListing(
    id: 'welp_cafe',
    nameJp: 'ウェルプカフェ',
    nameEn: 'Welp Cafe',
    hourlyWage: 1100,
    durationHours: 3,
    isFoodService: true,
    requiredSkill: 0,
    descriptionJp: 'おしゃれカフェでドリンク作り♪ まかない付き！',
    descriptionEn: 'Make drinks at a stylish cafe! Free meals included!',
  ),
  JobListing(
    id: 'convenience_pucchi',
    nameJp: 'コンビニ ぷっち',
    nameEn: 'Convenience Pucchi',
    hourlyWage: 1050,
    durationHours: 4,
    isFoodService: true,
    requiredSkill: 0,
    descriptionJp: '深夜シフトも歓迎！ まかない有り',
    descriptionEn: 'Night shifts welcome! Free snacks provided',
  ),
  JobListing(
    id: 'delivery_partner',
    nameJp: '配達パートナー',
    nameEn: 'Delivery Partner',
    hourlyWage: 1200,
    durationHours: 3,
    isFoodService: false,
    requiredSkill: 1,
    descriptionJp: '自転車で街を駆け巡ろう！ 体力自信ある方',
    descriptionEn: 'Ride through the city! For the energetic ones',
  ),
  JobListing(
    id: 'office_support',
    nameJp: '事務サポート',
    nameEn: 'Office Support',
    hourlyWage: 1300,
    durationHours: 5,
    isFoodService: false,
    requiredSkill: 2,
    descriptionJp: 'データ入力＆電話対応 オフィスワーク',
    descriptionEn: 'Data entry & phone support. Office work',
  ),
  JobListing(
    id: 'it_engineer',
    nameJp: 'ITエンジニア',
    nameEn: 'IT Engineer',
    hourlyWage: 1800,
    durationHours: 6,
    isFoodService: false,
    requiredSkill: 3,
    descriptionJp: 'Webアプリ開発のお仕事 スキルUP！',
    descriptionEn: 'Web app development. Level up your skills!',
  ),
  JobListing(
    id: 'welp_hq',
    nameJp: 'ウェルプ本社',
    nameEn: 'Welp HQ',
    hourlyWage: 2500,
    durationHours: 8,
    isFoodService: false,
    requiredSkill: 4,
    descriptionJp: '本社で企画＆マーケティング 最高時給！',
    descriptionEn: 'Planning & marketing at HQ. Top pay!',
  ),
];

JobListing? getJobById(String id) {
  try {
    return welpJobListings.firstWhere((j) => j.id == id);
  } catch (_) {
    return null;
  }
}
