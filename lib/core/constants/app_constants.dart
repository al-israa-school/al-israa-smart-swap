/// School-wide immutable constants, official timings, and configuration
/// for Al-Israa Secondary School for Girls (Chemistry & Physics Dept).
abstract final class AppConstants {
  static const String appTitle = 'منظومة التبديل الذكي والاحتياط';
  static const String motto = 'ربع تعاونوا ما ذلوا';
  static const String ministry = 'وزارة التربية';
  static const String district = 'منطقة العاصمة التعليمية';
  static const String schoolName = 'ثانوية الإسراء للبنات';
  static const String country = 'دولة الكويت';
  static const String departmentName = 'قسم الكيمياء والفيزياء';
  static const String departmentShort = 'الكيمياء – الفيزياء';
  static const String departmentHead = 'أ. بدور السلطان';
  static const String principal = 'أ. مريم المزين';
  static const String preparedBy = 'أ. شيماء عاطف';
  static const String officialScheduleDate = '22/11/2026';
  static const String countryDialCode = '965';

  static const String chemPhysDeptId = 'chem_phys';
  static const String bioGeoDeptId = 'bio_geo';
  static const String physicsSpecialty = 'فيزياء';
  static const String chemistrySpecialty = 'كيمياء';
  static const String meetingMarker = 'اجتماع';

  /// Period 7 is automatically excluded for Chemistry & Physics.
  static const int excludedPeriodNumber = 7;
  static const int maxEligiblePeriod = 6;
  static const int totalPeriods = 7;

  static const List<String> schoolDays = <String>[
    'الأحد',
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
  ];

  static const List<PeriodSlotInfo> periodSlots = <PeriodSlotInfo>[
    PeriodSlotInfo(
      number: 1,
      ordinalLabel: 'الأولى',
      startTime: '07:55',
      endTime: '08:40',
    ),
    PeriodSlotInfo(
      number: 2,
      ordinalLabel: 'الثانية',
      startTime: '08:45',
      endTime: '09:30',
    ),
    PeriodSlotInfo(
      number: 3,
      ordinalLabel: 'الثالثة',
      startTime: '09:35',
      endTime: '10:20',
    ),
    PeriodSlotInfo(
      number: 4,
      ordinalLabel: 'الرابعة',
      startTime: '10:35',
      endTime: '11:20',
    ),
    PeriodSlotInfo(
      number: 5,
      ordinalLabel: 'الخامسة',
      startTime: '11:25',
      endTime: '12:10',
    ),
    PeriodSlotInfo(
      number: 6,
      ordinalLabel: 'السادسة',
      startTime: '12:20',
      endTime: '01:05',
    ),
    PeriodSlotInfo(
      number: 7,
      ordinalLabel: 'السابعة',
      startTime: '01:10',
      endTime: '01:55',
      isExcludedForChemPhys: true,
    ),
  ];

  static const List<String> substitutionReasons = <String>[
    'استئذان رسمي',
    'غياب طارئ',
    'تبديل متفق عليه',
    'حضور ورشة / اجتماع',
    'ظرف صحي',
    'مهمة مدرسية',
  ];

  static PeriodSlotInfo periodInfo(int periodNumber) {
    final index = (periodNumber - 1).clamp(0, periodSlots.length - 1);
    return periodSlots[index];
  }

  static String dayName(int dayIndex) {
    if (dayIndex < 0 || dayIndex >= schoolDays.length) {
      return schoolDays.first;
    }
    return schoolDays[dayIndex];
  }
}

/// Immutable timing metadata for a single school period.
class PeriodSlotInfo {
  const PeriodSlotInfo({
    required this.number,
    required this.ordinalLabel,
    required this.startTime,
    required this.endTime,
    this.isExcludedForChemPhys = false,
  });

  final int number;
  final String ordinalLabel;
  final String startTime;
  final String endTime;
  final bool isExcludedForChemPhys;

  String get timeRange => '$startTime - $endTime';
  String get shortLabel => 'الحصة $number';
  String get compactLabel => 'ح$number';
}
