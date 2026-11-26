import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/demo_fixtures.dart';
import '../../core/services/mock_auth_service.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notice.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/headers/admin_header.dart';
import '../../widgets/navigation/admin_bottom_nav.dart';

class CreateNoticeScreen extends StatefulWidget {
  final String? noticeId;
  const CreateNoticeScreen({super.key, this.noticeId});

  @override
  State<CreateNoticeScreen> createState() => _CreateNoticeScreenState();
}

class _CreateNoticeScreenState extends State<CreateNoticeScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  Notice? _original;
  bool _loaded = false;
  String _category = 'General & Gram Sabha';
  NoticePriority _priority = NoticePriority.important;
  String? _village;
  DateTime? _publishOn;
  DateTime? _validThrough;
  bool _appAlert = true;
  bool _smsAlert = false;
  bool _dirty = false;
  bool _saving = false;
  bool _confirming = false;
  bool _validatingDraft = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final data = AppScope.of(context);
    if (_loaded) return;
    _loaded = true;
    if (widget.noticeId == null) return;
    final notice = data.visibleNotice(widget.noticeId!);
    if (notice == null) return;
    _original = notice;
    _title.text = notice.title;
    _body.text = notice.description;
    _category = notice.category;
    _priority = notice.priority;
    _village = notice.villageId;
    final intendedPublication = notice.publishedAt ?? notice.plannedPublication;
    _publishOn = intendedPublication == null
        ? null
        : DateFormatter.dateFromInstant(intendedPublication);
    _validThrough = notice.expiresAt == null
        ? null
        : DateFormatter.dateFromInstant(
            notice.expiresAt!.subtract(const Duration(seconds: 1)),
          );
    _appAlert = notice.appAlert;
    _smsAlert = notice.smsAlert;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _change(VoidCallback action) => setState(() {
    action();
    _dirty = true;
    _error = null;
  });

  Future<bool> _canLeave() async {
    if (_saving || _confirming) return false;
    if (!_dirty) return true;
    return confirmAction(
      context,
      title: 'Discard unsaved changes?',
      message: 'Changes made since your last save will be lost.',
      action: 'Discard changes',
      destructive: true,
    );
  }

  Future<void> _pickDate({required bool isExpiry}) async {
    final today = DateFormatter.dateFromInstant(AppScope.of(context).now);
    final current = (isExpiry ? _validThrough : _publishOn) ?? today;
    final last = DateTime(today.year + 2, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      firstDate: today,
      initialDate: current.isBefore(today) ? today : current,
      lastDate: current.isAfter(last) ? current : last,
      helpText: isExpiry ? 'Choose last valid day' : 'Choose publication date',
    );
    if (picked == null || !mounted) return;
    _change(() {
      if (isExpiry) {
        _validThrough = picked;
      } else {
        _publishOn = picked;
      }
    });
  }

  Future<void> _submit({bool asDraft = false}) async {
    if (_saving || _confirming) return;
    final data = AppScope.of(context);
    final current = widget.noticeId == null
        ? null
        : data.visibleNotice(widget.noticeId!);
    final currentStatus = current?.statusAt(data.now);
    final live = currentStatus == NoticeStatus.active;
    _validatingDraft = asDraft;
    if (!_form.currentState!.validate()) {
      setState(() => _error = 'Review the title and message above.');
      return;
    }
    final time = data.now;
    final today = DateFormatter.dateFromInstant(time);
    if (!asDraft &&
        !live &&
        _publishOn != null &&
        _publishOn!.isBefore(today)) {
      setState(() => _error = 'Choose today or a future publication date.');
      return;
    }
    final scheduled = !asDraft && !live && _publishOn?.isAfter(today) == true;
    final planned = _publishOn == null
        ? null
        : DateFormatter.startOfIndiaDay(_publishOn!);
    final start = live
        ? current!.publishedAt
        : asDraft
        ? null
        : scheduled
        ? planned
        : time;
    final expiry = _validThrough == null
        ? null
        : DateFormatter.expiryAfter(_validThrough!);
    if (expiry != null &&
        (!expiry.isAfter(time) || (start != null && !expiry.isAfter(start)))) {
      setState(
        () => _error = 'Choose a valid-through date on or after today and the publication date.',
      );
      return;
    }
    final requiresAlerts = _priority == NoticePriority.emergency;
    final notice = Notice(
      id: widget.noticeId ?? '',
      title: _title.text,
      description: _body.text,
      category: _category,
      priority: _priority,
      panchayatId: data.community!.id,
      villageId: _village,
      expiresAt: expiry,
      plannedPublication: asDraft ? planned : null,
      appAlert: requiresAlerts || _appAlert,
      smsAlert: requiresAlerts || _smsAlert,
    );
    FocusScope.of(context).unfocus();
    if (!asDraft && !live) {
      final audience = data.community!.villageLabel(_village);
      final counts = data.previewRecipients(notice);
      final action = scheduled ? 'Schedule notice' : 'Publish notice';
      final when = scheduled
          ? 'on ${DateFormatter.formatCalendarDate(_publishOn!)} at midnight IST'
          : 'now';
      final alertSummary = [
        if (notice.appAlert)
          'In-app eligibility now: ${counts.inApp} demo resident(s).',
        if (notice.smsAlert)
          'SMS preference matches: ${counts.sms}. No SMS will be sent.',
      ].join('\n');
      setState(() => _confirming = true);
      final confirmed = await confirmAction(
        context,
        title: scheduled ? 'Schedule this notice?' : 'Ready to publish?',
        message:
            '“${notice.title.trim()}” will appear for $audience $when. Priority: ${_priority.label}.'
            '${alertSummary.isEmpty ? '' : '\n\n$alertSummary'}',
        action: action,
      );
      if (!mounted) return;
      setState(() => _confirming = false);
      if (!confirmed) return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await data.saveNotice(
        notice,
        publication: !live && !asDraft && !scheduled ? data.now : start,
        expectedStatus: currentStatus,
      );
      if (!mounted) return;
      _dirty = false;
      if (asDraft ||
          (scheduled && current?.statusAt(time) == NoticeStatus.scheduled) ||
          live) {
        AppRoutes.openTab(
          context,
          AppRoutes.manageNotices,
          arguments: saved.statusAt(data.now),
        );
        showMessage(context, asDraft ? 'Draft saved.' : 'Notice updated.');
      } else {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.noticePublishedConfirmation,
          arguments: saved.id,
        );
      }
    } on DemoException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final community = data.community!;
    final current = widget.noticeId == null
        ? null
        : data.visibleNotice(widget.noticeId!);
    final status = current?.statusAt(data.now);
    if (widget.noticeId != null &&
        (_original == null ||
            current == null ||
            status == NoticeStatus.expired)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit notice')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: ScreenMessage('This notice is unavailable for editing.'),
        ),
      );
    }
    final live = status == NoticeStatus.active;
    final scheduled = status == NoticeStatus.scheduled;
    final requiresAlerts = _priority == NoticePriority.emergency;
    final dateLabel = _publishOn == null
        ? 'Publish today'
        : DateFormatter.formatCalendarDate(_publishOn!);
    final isFuture =
        _publishOn?.isAfter(DateFormatter.dateFromInstant(data.now)) == true;
    return PopScope(
      canPop: !_dirty && !_saving && !_confirming,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && await _canLeave() && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: widget.noticeId == null
            ? AdminHeader(beforeNavigate: _canLeave)
            : AppBar(title: const Text('Edit notice')),
        bottomNavigationBar: AdminBottomNav(
          currentTab: AdminTab.create,
          beforeNavigate: _canLeave,
        ),
        body: SafeArea(
          top: false,
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.noticeId == null
                        ? 'Create official notice'
                        : 'Edit notice',
                    style: AppTypography.headlineLg(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Write a clear update for residents in ${community.name}.',
                    style: AppTypography.bodyMd(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('notice-title'),
                    controller: _title,
                    enabled: !_saving,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Notice title',
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => _change(() {}),
                    validator: (text) => text == null || text.trim().isEmpty
                        ? 'Enter a short title.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey('notice-message'),
                    controller: _body,
                    enabled: !_saving,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'Notice message',
                      alignLabelWithHint: true,
                    ),
                    minLines: 4,
                    maxLines: 8,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => _change(() {}),
                    validator: (text) =>
                        !_validatingDraft &&
                            (text == null || text.trim().isEmpty)
                        ? 'Enter a message before publishing.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final category in DemoFixtures.categories)
                        DropdownMenuItem(
                          value: category.title,
                          child: Text(
                            category.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) => _change(() => _category = value!),
                  ),
                  const SizedBox(height: 16),
                  Text('Priority', style: AppTypography.titleMd()),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final priority in NoticePriority.values)
                        ChoiceChip(
                          selected: _priority == priority,
                          showCheckmark: false,
                          label: StatusBadge.priority(priority),
                          onSelected: live || _saving
                              ? null
                              : (_) => _change(() => _priority = priority),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _village ?? '',
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Target village',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('All villages'),
                      ),
                      for (final village in community.villages.entries)
                        DropdownMenuItem(
                          value: village.key,
                          child: Text(
                            village.value,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: live || _saving
                        ? null
                        : (value) => _change(
                            () => _village = value == '' ? null : value,
                          ),
                  ),
                  const SizedBox(height: 14),
                  _dateControl(
                    live ? 'Published on' : 'Publication date',
                    dateLabel,
                    live || _saving ? null : () => _pickDate(isExpiry: false),
                    _publishOn == null || live || _saving
                        ? null
                        : () => _change(() => _publishOn = null),
                  ),
                  _dateControl(
                    'Valid through',
                    _validThrough == null
                        ? 'No expiry date'
                        : DateFormatter.formatCalendarDate(_validThrough!),
                    _saving ? null : () => _pickDate(isExpiry: true),
                    _validThrough == null || _saving
                        ? null
                        : () => _change(() => _validThrough = null),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(
                            'Optional alerts',
                            style: AppTypography.titleMd(),
                          ),
                        ),
                        SwitchListTile(
                          title: const Text('In-app alert'),
                          value: requiresAlerts || _appAlert,
                          onChanged: live || requiresAlerts || _saving
                              ? null
                              : (value) => _change(() => _appAlert = value),
                        ),
                        SwitchListTile(
                          title: const Text('Request SMS alert'),
                          subtitle: const Text('Demo only. No SMS is sent.'),
                          value: requiresAlerts || _smsAlert,
                          onChanged: live || requiresAlerts || _saving
                              ? null
                              : (value) => _change(() => _smsAlert = value),
                        ),
                        if (live)
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                            child: Text(
                              'Updates keep the original priority, audience and alert options.',
                            ),
                          ),
                        if (requiresAlerts && !live)
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                            child: Text(
                              'Emergency notices always use both alert options in the demo.',
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (isFuture && !live)
                    const Text(
                      'Future notices appear at midnight India time on the selected date.',
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: AppTypography.bodyMd(color: AppColors.error),
                        ),
                      ),
                    ),
                  CustomButton(
                    label: _saving
                        ? 'Saving…'
                        : live
                        ? 'Save changes'
                        : isFuture
                        ? 'Review schedule'
                        : 'Review and publish',
                    onPressed: _saving || _confirming ? null : () => _submit(),
                  ),
                  if (!live && !scheduled) ...[
                    const SizedBox(height: 8),
                    CustomButton(
                      label: 'Save draft',
                      variant: ButtonVariant.outline,
                      onPressed: _saving || _confirming
                          ? null
                          : () => _submit(asDraft: true),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateControl(
    String label,
    String value,
    VoidCallback? select,
    VoidCallback? clear,
  ) => Row(
    children: [
      Expanded(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_today_outlined),
          title: Text(label),
          subtitle: Text(value),
          onTap: select,
        ),
      ),
      if (clear != null)
        IconButton(
          tooltip: 'Clear ${label.toLowerCase()}',
          onPressed: clear,
          icon: const Icon(Icons.close),
        ),
    ],
  );
}
