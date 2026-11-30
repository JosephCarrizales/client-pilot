import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:client_pilot/theme/app_colors.dart';

// Form for adding a job to the schedule. Built the same way as AddTask —
// same section labels, same field boxes, same Save button in the AppBar —
// so the two forms feel like the same app.
class AddJob extends StatefulWidget {
  // The contacts list comes from the caller so the user can pick a client.
  final List<Map<String, String>> contacts;

  const AddJob({super.key, required this.contacts});

  @override
  State<AddJob> createState() => _AddJobState();
}

class _AddJobState extends State<AddJob> {

  // Controllers hold the text field values and survive rebuilds.
  // Disposed at the bottom of this class so the page doesn't leak.
  final _serviceController = TextEditingController();
  final _priceController   = TextEditingController();
  final _notesController   = TextEditingController();

  // Tracks whether the user has tried to save yet. Validation errors only
  // show after the first attempt, so the form isn't red before they start.
  bool _touched = false;

  // Form state — plain instance variables, updated with setState.
  Map<String, String>? _client;  // null until they pick someone
  String               _status = 'Pending';

  // Date and time start filled in rather than empty. Two reasons: a job
  // almost always needs both, and the schedule page splits the time string
  // on a space to show '8:00' above 'AM' — an empty value would crash it.
  DateTime  _date = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);

  static const _statusOptions = ['Pending', 'Paid', 'Overdue'];

  // Same mapping used on the schedule page and the dashboard.
  Color _statusColor(String s) {
    switch (s) {
      case 'Paid':    return AppColors.success;
      case 'Overdue': return AppColors.danger;
      default:        return AppColors.warning; // Pending
    }
  }

  // 'Jul 21, 2026' — avoids importing intl just for date formatting.
  String _formatDate(DateTime d) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  // '2:30 PM' — same helper as AddTask so both forms store times identically.
  String _formatTime(TimeOfDay t) {
    final hour   = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  // The iOS spinning wheel in a bottom sheet, same as AddTask.
  // CupertinoDatePicker fires on every scroll tick, so the value is held in a
  // local and only committed to form state when the user taps Done.
  void _pickTime() {
    final initial = DateTime.now().copyWith(
      hour: _time.hour,
      minute: _time.minute,
    );

    // Follows the wheel as the user spins it
    DateTime selected = initial;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      builder: (ctx) => SizedBox(
        height: 300.0,
        child: Column(
          children: [
            // Done button row at the top of the sheet
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() => _time = TimeOfDay.fromDateTime(selected));
                      Navigator.pop(ctx);
                    },
                    child: const Text('Done',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                initialDateTime: initial,
                onDateTimeChanged: (dt) => selected = dt,
                backgroundColor: AppColors.card,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Searchable contact picker. StatefulBuilder lets the search box rebuild
  // just the dialog instead of the whole form behind it.
  void _showClientPicker() {
    showDialog(
      context: context,
      builder: (ctx) {
        String search = '';
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final filtered = widget.contacts
                .where((c) => c['name']!.toLowerCase().contains(search.toLowerCase()))
                .toList();

            return Dialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Select Client',
                      style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12.0),

                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(6.0),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        autofocus: true,
                        onChanged: (val) => setDialogState(() => search = val),
                        decoration: const InputDecoration(
                          hintText: 'Search...',
                          hintStyle: TextStyle(color: AppColors.muted, fontSize: 14.0),
                          prefixIcon: Icon(Icons.search, color: AppColors.muted, size: 18.0),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),

                    // Caps the list height so the dialog can't grow past the screen
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280.0),
                      child: filtered.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.0),
                              child: Text('No contacts found',
                                style: TextStyle(color: AppColors.muted),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) => const Divider(
                                color: AppColors.border,
                                height: 1.0,
                                thickness: 1.0,
                              ),
                              itemBuilder: (_, i) {
                                final c = filtered[i];
                                return Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(6.0),
                                    onTap: () {
                                      setState(() {
                                        _client = c;
                                        // Pre-fill service and price from what this
                                        // client usually books, since most jobs are
                                        // the same service at the same rate
                                        if (_serviceController.text.trim().isEmpty) {
                                          _serviceController.text = c['service'] ?? '';
                                        }
                                        if (_priceController.text.trim().isEmpty) {
                                          // Stored as '$85', but the field is just the number
                                          _priceController.text =
                                              (c['price'] ?? '').replaceAll('\$', '');
                                        }
                                      });
                                      Navigator.pop(ctx);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0, vertical: 12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(c['name'] ?? '',
                                            style: const TextStyle(
                                              fontSize: 14.0,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          if ((c['service'] ?? '').isNotEmpty)
                                            Text(c['service']!,
                                              style: const TextStyle(
                                                fontSize: 12.0,
                                                color: AppColors.muted,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 8.0),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: TextButton.styleFrom(foregroundColor: AppColors.muted),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _saveJob() {
    // Turns on the red borders if anything required is still blank
    setState(() => _touched = true);

    if (_client == null) {
      _showError('Please pick a client for this job');
      return;
    }
    if (_serviceController.text.trim().isEmpty) {
      _showError('Service is required');
      return;
    }

    // Stored as 'YYYY-MM-DD' to match the dates in kScheduledJobs, which is
    // what lets the schedule page sort and group them as plain strings
    final month = _date.month.toString().padLeft(2, '0');
    final day   = _date.day.toString().padLeft(2, '0');

    // The user types just the number, so strip a '$' if they typed one anyway
    final price = _priceController.text.trim().replaceAll('\$', '');

    final newJob = {
      'name':    _client!['name'] ?? '',
      'service': _serviceController.text.trim(),
      'date':    '${_date.year}-$month-$day',
      'time':    _formatTime(_time),
      'price':   price.isEmpty ? '\$0' : '\$$price',
      'status':  _status,
      'notes':   _notesController.text.trim(),

      // Carried over from the contact so tapping this job opens a complete
      // client page — it reads these same keys
      'phone':    _client!['phone']    ?? '',
      'email':    _client!['email']    ?? '',
      'address':  _client!['address']  ?? '',
      'schedule': _client!['schedule'] ?? '',
    };

    // Hand the job back to the schedule page, same as AddTask does
    Navigator.pop(context, newJob);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.danger),
    );
  }

  @override
  void dispose() {
    _serviceController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // Uppercase muted label above each field. Same style as every other
  // section header in the app.
  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11.0,
          fontWeight: FontWeight.bold,
          color: AppColors.muted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // The white rounded box every field sits in. Pulled into a helper because
  // eight fields were repeating the same decoration.
  BoxDecoration _fieldBox({bool showError = false}) {
    return BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(6.0),
      border: Border.all(
        color: showError ? AppColors.danger : AppColors.border,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18.0),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('New Job',
          style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _saveJob,
            child: const Text('Save',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── CLIENT ────────────────────────────────────────────────────────
            _sectionLabel('Client'),
            GestureDetector(
              onTap: _showClientPicker,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                decoration: _fieldBox(showError: _touched && _client == null),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _client?['name'] ?? 'Select a client',
                        style: TextStyle(
                          fontSize: 14.0,
                          color: _client == null ? AppColors.muted : AppColors.text,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18.0, color: AppColors.muted),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20.0),

            // ── SERVICE ───────────────────────────────────────────────────────
            _sectionLabel('Service'),
            Container(
              decoration: _fieldBox(
                showError: _touched && _serviceController.text.trim().isEmpty,
              ),
              child: TextField(
                controller: _serviceController,
                // Rebuilds so the red border clears as soon as they type
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'Lawn Mowing, Hedge Trimming...',
                  hintStyle: TextStyle(color: AppColors.muted, fontSize: 14.0),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                ),
              ),
            ),

            const SizedBox(height: 20.0),

            // ── DATE & TIME ───────────────────────────────────────────────────
            _sectionLabel('Date & Time'),
            Row(
              children: [
                // Date — left half
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14.0, vertical: 14.0),
                      decoration: _fieldBox(),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined,
                              size: 16.0, color: AppColors.muted),
                          const SizedBox(width: 8.0),
                          Text(_formatDate(_date),
                            style: const TextStyle(
                              fontSize: 13.0,
                              color: AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10.0),
                // Time — right half
                Expanded(
                  child: GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14.0, vertical: 14.0),
                      decoration: _fieldBox(),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_outlined,
                              size: 16.0, color: AppColors.muted),
                          const SizedBox(width: 8.0),
                          Text(_formatTime(_time),
                            style: const TextStyle(
                              fontSize: 13.0,
                              color: AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20.0),

            // ── PRICE ─────────────────────────────────────────────────────────
            _sectionLabel('Price'),
            Container(
              decoration: _fieldBox(),
              child: TextField(
                controller: _priceController,
                // Brings up the number pad instead of the full keyboard
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  // The '$' goes in the hint rather than a prefixText, because
                  // Flutter hides prefixText until the field is focused — which
                  // left the empty field showing a bare '0'. The user types just
                  // the number and _saveJob adds the '$' back on.
                  hintText: '\$0',
                  hintStyle: TextStyle(color: AppColors.muted, fontSize: 14.0),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                ),
              ),
            ),

            const SizedBox(height: 20.0),

            // ── PAYMENT STATUS ────────────────────────────────────────────────
            _sectionLabel('Payment Status'),
            Row(
              children: _statusOptions.map((option) {
                final isSelected = _status == option;
                final color      = _statusColor(option);

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () => setState(() => _status = option),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14.0, vertical: 7.0),
                      decoration: BoxDecoration(
                        // Selected chips tint in their own status color so the
                        // choice reads the same as the pills on the schedule
                        color: isSelected
                            ? color.withValues(alpha: 0.15)
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(
                          color: isSelected ? color : Colors.transparent,
                        ),
                      ),
                      child: Text(option,
                        style: TextStyle(
                          fontSize: 13.0,
                          color: isSelected ? color : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20.0),

            // ── NOTES ─────────────────────────────────────────────────────────
            _sectionLabel('Notes'),
            Container(
              decoration: _fieldBox(),
              child: TextField(
                controller: _notesController,
                // Grows to 4 lines for things like gate codes and access info
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Gate codes, access notes, anything to remember...',
                  hintStyle: TextStyle(color: AppColors.muted, fontSize: 14.0),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                ),
              ),
            ),

            const SizedBox(height: 32.0),
          ],
        ),
      ),
    );
  }
}
