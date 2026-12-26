import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_date_formatter.dart';
import '../../../schedules/domain/entities/teacher.dart';
import '../../domain/entities/engine_models.dart';
import '../../domain/entities/substitution_record.dart';

/// Native iOS/Android modal sheet for confirming a substitution, selecting
/// a mutual compensation slot (or manual note), and editing the reason.
class ConfirmSubstitutionSheet extends StatefulWidget {
  const ConfirmSubstitutionSheet({
    super.key,
    required this.originalTeacher,
    required this.candidate,
    required this.dayIndex,
    required this.date,
    required this.period,
    required this.targetSection,
    required this.initialReason,
  });

  final Teacher originalTeacher;
  final SubstituteCandidate candidate;
  final int dayIndex;
  final DateTime date;
  final int period;
  final String targetSection;
  final String initialReason;

  @override
  State<ConfirmSubstitutionSheet> createState() =>
      _ConfirmSubstitutionSheetState();
}

class _ConfirmSubstitutionSheetState extends State<ConfirmSubstitutionSheet> {
  static const int _manualIndex = -1;

  late int _selectedSuggestionIndex;
  late final TextEditingController _reasonController;
  late final TextEditingController _manualNoteController;

  @override
  void initState() {
    super.initState();
    _selectedSuggestionIndex = widget.candidate.suggestions.isNotEmpty
        ? 0
        : _manualIndex;
    _reasonController = TextEditingController(text: widget.initialReason);
    _manualNoteController = TextEditingController();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _manualNoteController.dispose();
    super.dispose();
  }

  void _submit() {
    final slot =
        _selectedSuggestionIndex >= 0 &&
            _selectedSuggestionIndex < widget.candidate.suggestions.length
        ? widget.candidate.suggestions[_selectedSuggestionIndex]
        : null;

    final actionType = widget.candidate.actionType;
    final status = actionType.requiresCompensation
        ? CompensationStatus.pending
        : CompensationStatus.notRequired;

    final record = SubstitutionRecord(
      id: 'rec_${DateTime.now().microsecondsSinceEpoch}',
      createdAtIso: DateTime.now().toIso8601String(),
      dateIso: ArabicDateFormatter.toIsoDate(widget.date),
      dayIndex: widget.dayIndex,
      period: widget.period,
      section: widget.targetSection,
      subject: widget.originalTeacher.specialty,
      originalTeacherId: widget.originalTeacher.id,
      originalTeacherName: widget.originalTeacher.formalName,
      substituteTeacherId: widget.candidate.teacher.id,
      substituteTeacherName: widget.candidate.teacher.formalName,
      substituteDepartmentName: widget.candidate.department.shortName,
      actionType: actionType,
      compensationStatus: status,
      reason: _reasonController.text.trim().isEmpty
          ? widget.initialReason
          : _reasonController.text.trim(),
      compensationSlot: slot,
      manualCompensationNote: slot == null
          ? _manualNoteController.text.trim()
          : null,
    );

    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final periodInfo = AppConstants.periodInfo(widget.period);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final topSuggestions = widget.candidate.suggestions.take(6).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.subtleBorder,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'تأكيد اعتماد التبديل / الاحتياط',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: p.titleText,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    style: IconButton.styleFrom(backgroundColor: p.cardBgAlt),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.tealSoftBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.tealBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _SummaryLine(
                      label: 'المعلمة الأصلية:',
                      value:
                          '${widget.originalTeacher.formalName} (${widget.originalTeacher.specialty})',
                    ),
                    const SizedBox(height: 4),
                    _SummaryLine(
                      label: 'المعلمة البديلة:',
                      value:
                          '${widget.candidate.teacher.formalName} (${widget.candidate.department.shortName})',
                    ),
                    const SizedBox(height: 4),
                    _SummaryLine(
                      label: 'الحصة الأصلية:',
                      value:
                          '${AppConstants.dayName(widget.dayIndex)} ${ArabicDateFormatter.toDisplayDate(widget.date)} • ${periodInfo.shortLabel} (${periodInfo.timeRange}) • صف ${widget.targetSection}',
                    ),
                    const SizedBox(height: 4),
                    _SummaryLine(
                      label: 'نوع الإجراء:',
                      value: widget.candidate.actionType.officialLabel,
                      valueColor: p.tealText,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'الحصة البديلة / التعويض (اختياري أو من المقترحات الذكية):',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: p.mutedText,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                initialValue: _selectedSuggestionIndex,
                isExpanded: true,
                dropdownColor: p.cardBg,
                items: <DropdownMenuItem<int>>[
                  for (var i = 0; i < topSuggestions.length; i++)
                    DropdownMenuItem<int>(
                      value: i,
                      child: Text(
                        topSuggestions[i].isSameSection
                            ? '${topSuggestions[i].detailedLabel} (نفس الفصل!)'
                            : topSuggestions[i].detailedLabel,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const DropdownMenuItem<int>(
                    value: _manualIndex,
                    child: Text(
                      'إدخال يدوي / بدون تحديد حالياً',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedSuggestionIndex = value);
                  }
                },
              ),
              if (_selectedSuggestionIndex == _manualIndex) ...<Widget>[
                const SizedBox(height: 10),
                TextField(
                  controller: _manualNoteController,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظة التعويض اليدوي (اختياري)',
                    hintText: 'مثال: الأربعاء الحصة 2 أو حسب الاتفاق',
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'ملاحظات / سبب التبديل:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: p.mutedText,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _reasonController,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: p.strongText,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.print_rounded, size: 18),
                      label: const Text(
                        'اعتماد وفتح النموذج الرسمي',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      backgroundColor: p.cardBgAlt,
                      foregroundColor: p.bodyText,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 12.5, height: 1.45),
        children: <InlineSpan>[
          TextSpan(
            text: '$label ',
            style: TextStyle(fontWeight: FontWeight.w800, color: p.bodyText),
          ),
          TextSpan(
            text: value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: valueColor ?? p.strongText,
            ),
          ),
        ],
      ),
    );
  }
}
