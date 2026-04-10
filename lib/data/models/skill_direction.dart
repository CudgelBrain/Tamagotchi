/// Skill direction definitions for the training and job system.
/// Each direction represents a career path with an age requirement.
class SkillDirection {
  final String id;
  final String nameJp;
  final String nameEn;
  final int requiredAge;

  const SkillDirection({
    required this.id,
    required this.nameJp,
    required this.nameEn,
    required this.requiredAge,
  });

  String name(String lang) => lang == 'jp' ? nameJp : nameEn;
}

const List<SkillDirection> skillDirections = [
  SkillDirection(
    id: 'cleaning',
    nameJp: '清掃',
    nameEn: 'Cleaning',
    requiredAge: 6,
  ),
  SkillDirection(
    id: 'service',
    nameJp: '接客',
    nameEn: 'Service',
    requiredAge: 6,
  ),
  SkillDirection(
    id: 'cooking',
    nameJp: '調理',
    nameEn: 'Cooking',
    requiredAge: 6,
  ),
  SkillDirection(
    id: 'delivery',
    nameJp: '配達',
    nameEn: 'Delivery',
    requiredAge: 7,
  ),
  SkillDirection(id: 'sales', nameJp: '販売', nameEn: 'Sales', requiredAge: 7),
  SkillDirection(
    id: 'construction',
    nameJp: '建設',
    nameEn: 'Construction',
    requiredAge: 7,
  ),
  SkillDirection(id: 'office', nameJp: '事務', nameEn: 'Office', requiredAge: 8),
  SkillDirection(id: 'care', nameJp: '介護', nameEn: 'Care Work', requiredAge: 8),
  SkillDirection(id: 'it', nameJp: 'IT', nameEn: 'IT', requiredAge: 9),
  SkillDirection(
    id: 'design',
    nameJp: 'デザイン',
    nameEn: 'Design',
    requiredAge: 9,
  ),
  SkillDirection(
    id: 'language',
    nameJp: '語学',
    nameEn: 'Languages',
    requiredAge: 10,
  ),
  SkillDirection(
    id: 'management',
    nameJp: 'マネジメント',
    nameEn: 'Management',
    requiredAge: 11,
  ),
];

SkillDirection? getDirectionById(String id) {
  for (final d in skillDirections) {
    if (d.id == id) return d;
  }
  return null;
}

List<SkillDirection> getAvailableDirections(int age) {
  return skillDirections.where((d) => age >= d.requiredAge).toList();
}
