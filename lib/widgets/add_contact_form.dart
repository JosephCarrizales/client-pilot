import 'package:flutter/material.dart';
import 'package:client_pilot/theme/app_colors.dart';
import 'package:flutter/services.dart';

class AddContactForm extends StatefulWidget {
  // When a contact is passed in we're editing it and every field starts
  // pre-filled. When null we're creating a brand new one.
  // Same approach AddTask uses for its edit mode.
  final Map<String, String>? contact;

  const AddContactForm({super.key, this.contact});

  @override
  State<AddContactForm> createState() => _AddContactFormState();
}

class _AddContactFormState extends State<AddContactForm> {

  // ── Basic info ──────────────────────────────────────────────────────────────
  final _nameController    = TextEditingController();
  final _phoneController   = TextEditingController();
  final _emailController   = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController   = TextEditingController();
  final _notesController   = TextEditingController();

  bool _nameTouched  = false;
  bool _phoneTouched = false;
  // Counts digits rather than total length. Measuring the whole string only
  // worked for '(123) 456-7890' straight out of PhoneInputFormatter — a stored
  // number like '555-111-2222' is 12 chars and got rejected as incomplete,
  // which blocked saving any edit to an existing contact.
  bool get _isPhoneComplete =>
      _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '').length == 10;
  bool get _isNameValid     => _nameController.text.trim().isNotEmpty;

  // ── Service type ────────────────────────────────────────────────────────────
  // Stored in state for now; will move to a database later.
  // We mutate this list when the user creates a custom service so it persists
  // across multiple contacts added in the same session.
  final List<String> _masterServices = [
    'Lawn Mowing', 'Hedge Trimming', 'Leaf Cleanup',
    'Pressure Washing', 'Irrigation Check', 'Snow Removal',
  ];
  final List<String> _selectedServices = [];
  final _serviceSearchController = TextEditingController();
  final _serviceFocusNode        = FocusNode();
  bool _showServiceDropdown      = false;

  // Excludes already-selected services and filters by whatever is typed.
  List<String> get _filteredServices {
    final query = _serviceSearchController.text.toLowerCase();
    return _masterServices
        .where((s) => !_selectedServices.contains(s))
        .where((s) => query.isEmpty || s.toLowerCase().contains(query))
        .toList();
  }

  // When this is true the "Add as new service" option is hidden.
  bool get _typedServiceAlreadyExists {
    final query = _serviceSearchController.text.trim().toLowerCase();
    if (query.isEmpty) return true;
    return _masterServices.any((s) => s.toLowerCase() == query);
  }

  void _selectService(String service) {
    setState(() {
      _selectedServices.add(service);
      _serviceSearchController.clear();
      _showServiceDropdown = false;
    });
    _serviceFocusNode.unfocus();
  }

  void _addTypedService() {
    final name = _serviceSearchController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _masterServices.add(name);    // add to master list so it appears for future contacts
      _selectedServices.add(name);
      _serviceSearchController.clear();
      _showServiceDropdown = false;
    });
    _serviceFocusNode.unfocus();
  }

  void _removeService(String service) =>
      setState(() => _selectedServices.remove(service));

  // ── Schedule ────────────────────────────────────────────────────────────────
  static const _schedulePresets = ['Weekly', 'Bi-weekly', 'Monthly', 'One-time', 'Custom'];
  String?  _selectedSchedule;
  DateTime? _startDate;
  final _customScheduleController = TextEditingController();

  String get _scheduleDisplayText {
    if (_selectedSchedule == null) return '';
    final label = (_selectedSchedule == 'Custom' &&
            _customScheduleController.text.trim().isNotEmpty)
        ? _customScheduleController.text.trim()
        : _selectedSchedule!;
    if (_startDate == null) return label;
    return '$label starting ${_formatDate(_startDate!)}';
  }

  // Not using the intl package to avoid adding a dependency just for date formatting.
  String _formatDate(DateTime d) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      // theme the date picker to match the app's dark surface colors
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary:   AppColors.primary,
            onPrimary: AppColors.background,
            surface:   AppColors.card,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _startDate = picked);
    }
  }

  // Sets the selected schedule first so the UI updates immediately,
  // then opens the date picker — they feel like one action to the user.
  Future<void> _selectSchedule(String schedule) async {
    setState(() => _selectedSchedule = schedule);
    await _pickDate();
  }

  // ── Lifecycle ───────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _serviceFocusNode.addListener(() {
      if (_serviceFocusNode.hasFocus) {
        setState(() => _showServiceDropdown = true);
      } else {
        // The 150ms delay gives a dropdown item's onTap time to fire before
        // the dropdown disappears — without it the dropdown hides on finger-down
        // and the tap never registers.
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) setState(() => _showServiceDropdown = false);
        });
      }
    });

    // Everything below only runs when editing — skip it for a new contact
    if (widget.contact == null) return;
    final c = widget.contact!;

    _nameController.text    = c['name']    ?? '';
    _phoneController.text   = _formatPhone(c['phone'] ?? '');
    _emailController.text   = c['email']   ?? '';
    _addressController.text = c['address'] ?? '';
    _priceController.text   = c['price']   ?? '';
    _notesController.text   = c['notes']   ?? '';

    // Services are stored joined as 'Lawn Mowing, Hedge Trimming', so split
    // them back apart. A contact may have a service that isn't in the master
    // list (someone typed a custom one), so add those in too or they wouldn't
    // show up as options.
    final services = (c['service'] ?? '').split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty);
    for (final s in services) {
      if (!_masterServices.contains(s)) _masterServices.add(s);
      _selectedServices.add(s);
    }

    // Schedule is stored as the display string — either 'Weekly' or
    // 'Weekly starting Jul 21, 2026'. Split the label off the date and restore
    // both. A label that isn't one of the presets (like 'Every Monday') came
    // from the custom field, so put it back there.
    final schedule = c['schedule'] ?? '';
    if (schedule.isNotEmpty) {
      final parts = schedule.split(' starting ');
      final label = parts[0].trim();

      if (_schedulePresets.contains(label)) {
        _selectedSchedule = label;
      } else {
        _selectedSchedule = 'Custom';
        _customScheduleController.text = label;
      }

      if (parts.length > 1) _startDate = _parseDate(parts[1].trim());
    }
  }

  // Stored contacts keep phones as '555-111-2222', but PhoneInputFormatter
  // writes '(555) 111-2222'. Reformat on load so an edited contact matches the
  // style of a freshly typed one. Anything that isn't 10 digits is left as-is
  // rather than mangled.
  String _formatPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 10) return raw;
    return '(${digits.substring(0, 3)}) ${digits.substring(3, 6)}-${digits.substring(6)}';
  }

  // Reverses _formatDate — turns 'Jul 21, 2026' back into a DateTime so the
  // start date survives an edit instead of being silently dropped.
  // Returns null on anything malformed rather than crashing on bad data.
  DateTime? _parseDate(String s) {
    try {
      const months = ['Jan','Feb','Mar','Apr','May','Jun',
                      'Jul','Aug','Sep','Oct','Nov','Dec'];
      // Drop the comma, then split: 'Jul 21, 2026' -> ['Jul', '21', '2026']
      final parts = s.replaceAll(',', '').split(' ');
      final month = months.indexOf(parts[0]) + 1;
      if (month == 0) return null; // indexOf returned -1, not a real month
      return DateTime(int.parse(parts[2]), month, int.parse(parts[1]));
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    _serviceSearchController.dispose();
    _serviceFocusNode.dispose();
    _customScheduleController.dispose();
    super.dispose();
  }

  // ── Save ────────────────────────────────────────────────────────────────────
  void _saveContact() {
    setState(() {
      _nameTouched  = true;
      _phoneTouched = true;
    });
    if (!_isNameValid || !_isPhoneComplete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    final newClient = {
      'name':     _nameController.text.trim(),
      'phone':    _phoneController.text,
      'email':    _emailController.text.trim(),
      'address':  _addressController.text.trim(),
      'service':  _selectedServices.join(', '),
      'schedule': _scheduleDisplayText,
      'price':    _priceController.text.trim(),
      'notes':    _notesController.text.trim(),
      // Keep whatever payment status the contact already had. This form has no
      // status field, so hardcoding 'Pending' would quietly reset a client from
      // Paid back to Pending just for editing their phone number.
      'status':   widget.contact?['status'] ?? 'Pending',
    };
    Navigator.pop(context, newClient);
  }

  // ── Build ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        // Title reflects which mode we're in, same as AddTask does
        title: Text(widget.contact != null ? 'Edit Contact' : 'New Contact',
          style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _saveContact,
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
            _buildBasicInfoSection(),
            const SizedBox(height: 24.0),
            _buildServiceSection(),
            const SizedBox(height: 24.0),
            _buildScheduleAndPriceSection(),
            const SizedBox(height: 24.0),
            _buildNotesSection(),
            const SizedBox(height: 32.0),
            _buildSaveButton(),
            const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
  }

  // ── Section: Basic Information ──────────────────────────────────────────────
  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Basic Information'),
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(6.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNameField(),
              if (_nameTouched && !_isNameValid) _buildFieldError('Full name is required'),
              _buildDivider(),
              _buildPhoneField(),
              if (_phoneTouched && !_isPhoneComplete)
                _buildFieldError('Please enter a complete phone number'),
              _buildDivider(),
              _buildTextField(
                controller: _emailController,
                label: 'Email Address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              _buildDivider(),
              _buildTextField(
                controller: _addressController,
                label: 'Address',
                icon: Icons.location_on_outlined,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return TextField(
      controller: _nameController,
      onChanged: (_) => setState(() => _nameTouched = true),
      decoration: InputDecoration(
        label: _requiredLabel('Full Name'),
        prefixIcon: Icon(
          Icons.person_outline,
          color: _nameTouched && !_isNameValid
              ? AppColors.danger
              : AppColors.muted,
          size: 20.0,
        ),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      ),
    );
  }

  Widget _buildPhoneField() {
    return TextField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      inputFormatters: [PhoneInputFormatter()],
      onChanged: (_) => setState(() => _phoneTouched = true),
      decoration: InputDecoration(
        label: _requiredLabel('Phone Number'),
        prefixIcon: Icon(
          Icons.phone_outlined,
          color: _phoneTouched && !_isPhoneComplete
              ? AppColors.danger
              : AppColors.muted,
          size: 20.0,
        ),
        hintText: '(123) 456-7890',
        hintStyle: TextStyle(
          color: AppColors.muted.withValues(alpha: 0.5),
          fontSize: 14.0,
        ),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      ),
    );
  }

  // RichText lets us mix the grey label with the red asterisk in one widget.
  Widget _requiredLabel(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: AppColors.muted, fontSize: 14.0),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.danger, fontSize: 14.0),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldError(String message) {
    return Padding(
      padding: const EdgeInsets.only(left: 52.0, bottom: 8.0),
      child: Text(message,
        style: const TextStyle(color: AppColors.danger, fontSize: 11.0),
      ),
    );
  }

  // ── Section: Service Type ───────────────────────────────────────────────────
  Widget _buildServiceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Service Type'),
        // Selected tags + search field live in the same surface container.
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(6.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_selectedServices.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 4.0),
                  child: Wrap(
                    spacing: 6.0,
                    runSpacing: 6.0,
                    children: _selectedServices.map(_buildServiceTag).toList(),
                  ),
                ),
              TextField(
                controller: _serviceSearchController,
                focusNode: _serviceFocusNode,
                onChanged: (_) => setState(() {}), // refilter dropdown on each keystroke
                decoration: InputDecoration(
                  labelText: _selectedServices.isEmpty
                      ? 'Search or add services...'
                      : 'Add another service...',
                  labelStyle: const TextStyle(color: AppColors.muted, fontSize: 14.0),
                  prefixIcon: const Icon(Icons.search, color: AppColors.muted, size: 20.0),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                ),
              ),
            ],
          ),
        ),
        // Dropdown renders outside the container so it isn't clipped.
        if (_showServiceDropdown) _buildServiceDropdown(),
      ],
    );
  }

  Widget _buildServiceTag(String service) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(service,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4.0),
          GestureDetector(
            onTap: () => _removeService(service),
            child: const Icon(Icons.close, size: 14.0, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceDropdown() {
    final options  = _filteredServices;
    final query    = _serviceSearchController.text.trim();
    final showAdd  = !_typedServiceAlreadyExists && query.isNotEmpty;

    if (options.isEmpty && !showAdd) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 4.0),
      decoration: BoxDecoration(
        color: AppColors.cardAlt,
        borderRadius: BorderRadius.circular(6.0),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ...options.asMap().entries.map((entry) {
            final isLast = entry.key == options.length - 1 && !showAdd;
            return Column(
              children: [
                _buildDropdownRow(
                  label: entry.value,
                  icon: Icons.check_circle_outline,
                  onTap: () => _selectService(entry.value),
                ),
                if (!isLast) _buildDivider(),
              ],
            );
          }),
          if (showAdd) ...[
            if (options.isNotEmpty) _buildDivider(),
            _buildDropdownRow(
              label: 'Add "$query" as new service',
              icon: Icons.add_circle_outline,
              iconColor: AppColors.primary,
              textColor: AppColors.primary,
              onTap: _addTypedService,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDropdownRow({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6.0),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              Icon(icon, size: 18.0, color: iconColor ?? AppColors.muted),
              const SizedBox(width: 12.0),
              Expanded(
                child: Text(label,
                  style: TextStyle(fontSize: 14.0, color: textColor ?? AppColors.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section: Schedule & Price ───────────────────────────────────────────────
  Widget _buildScheduleAndPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Schedule & Price'),
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(6.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Frequency',
                      style: TextStyle(color: AppColors.muted, fontSize: 12.0),
                    ),
                    const SizedBox(height: 10.0),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: _schedulePresets.map(_buildSchedulePresetTag).toList(),
                    ),
                    // Only appears when the user picks "Custom".
                    if (_selectedSchedule == 'Custom') ...[
                      const SizedBox(height: 12.0),
                      _buildCustomScheduleInput(),
                    ],
                    // Shows the final composed label once a preset + date are chosen.
                    if (_scheduleDisplayText.isNotEmpty) ...[
                      const SizedBox(height: 12.0),
                      _buildScheduleResult(),
                    ],
                  ],
                ),
              ),
              _buildDivider(),
              _buildTextField(
                controller: _priceController,
                label: 'Price',
                icon: Icons.attach_money_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [PriceInputFormatter()],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSchedulePresetTag(String label) {
    final isSelected = _selectedSchedule == label;
    return GestureDetector(
      onTap: () => _selectSchedule(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 7.0),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.border,
          borderRadius: BorderRadius.circular(20.0),
          // border only appears when selected to signal the active state
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
          ),
        ),
        child: Text(label,
          style: TextStyle(
            fontSize: 13.0,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomScheduleInput() {
    return TextField(
      controller: _customScheduleController,
      onChanged: (_) => setState(() {}), // update _scheduleDisplayText as user types
      decoration: InputDecoration(
        hintText: 'e.g. Every 3 weeks, Twice a month...',
        hintStyle: TextStyle(
          color: AppColors.muted.withValues(alpha: 0.7),
          fontSize: 13.0,
        ),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6.0),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6.0),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6.0),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      ),
    );
  }

  Widget _buildScheduleResult() {
    return Row(
      children: [
        const Icon(Icons.event_available_outlined,
          size: 16.0, color: AppColors.primary),
        const SizedBox(width: 6.0),
        Expanded(
          child: Text(_scheduleDisplayText,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13.0,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        // Lets the user correct the date without re-tapping the schedule preset.
        GestureDetector(
          onTap: _pickDate,
          child: Text(
            _startDate != null ? 'Change date' : 'Pick start date',
            style: const TextStyle(color: AppColors.muted, fontSize: 12.0),
          ),
        ),
      ],
    );
  }

  // ── Section: Notes ──────────────────────────────────────────────────────────
  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Notes'),
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(6.0),
          ),
          child: _buildTextField(
            controller: _notesController,
            label: 'Add notes about this client...',
            icon: Icons.note_outlined,
            maxLines: 4,
          ),
        ),
      ],
    );
  }

  // ── Shared helpers ──────────────────────────────────────────────────────────
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50.0,
      child: ElevatedButton(
        onPressed: _saveContact,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.0)),
        ),
        child: Text(widget.contact != null ? 'Update Contact' : 'Save Contact',
          style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(label.toUpperCase(),
        style: const TextStyle(
          fontSize: 12.0,
          fontWeight: FontWeight.bold,
          color: AppColors.muted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.muted, fontSize: 14.0),
        prefixIcon: Icon(icon, color: AppColors.muted, size: 20.0),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      color: AppColors.border,
      thickness: 1.0,
      height: 1.0,
      indent: 16.0,
    );
  }
}

// Intercepts keypresses and reformats digits into (123) 456-7890 as the user types.
class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) return oldValue;

    String formatted = '';
    if (digits.isNotEmpty) {
      formatted = '(${digits.substring(0, digits.length >= 3 ? 3 : digits.length)}';
    }
    if (digits.length >= 3) {
      formatted += ') ${digits.substring(3, digits.length >= 6 ? 6 : digits.length)}';
    }
    if (digits.length >= 6) {
      formatted += '-${digits.substring(6)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// Prepends $ automatically and strips any non-digit characters.
// Clears completely when the user deletes back to nothing — no orphaned $.
class PriceInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final formatted = '\$$digits';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
