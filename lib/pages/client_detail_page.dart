import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:client_pilot/theme/app_colors.dart';
import 'package:client_pilot/data/app_data.dart';
import 'package:client_pilot/widgets/add_contact_form.dart';

// ClientDetailPage receives a Map<String, String> of client data.
// Any field that is absent from the map simply won't render — no crashes.
//
// StatefulWidget because editing the contact has to redraw this page.
class ClientDetailPage extends StatefulWidget {
  final Map<String, String> client;

  const ClientDetailPage({super.key, required this.client});

  @override
  State<ClientDetailPage> createState() => _ClientDetailPageState();
}

class _ClientDetailPageState extends State<ClientDetailPage> {

  // Shorthand so the rest of this class keeps reading 'client' rather than
  // 'widget.client' — the page body was written before it became stateful.
  Map<String, String> get client => widget.client;

  // Opens the contact form pre-filled, then writes any changes back.
  Future<void> _editContact() async {
    final updated = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => AddContactForm(contact: client)),
    );
    if (updated == null || !mounted) return;

    // This page gets opened from nine different places, and a few of them hand
    // it a job or payment row that copied the contact's details rather than the
    // contact record itself. Look the real contact up by name — using the OLD
    // name, before the update is applied — so the edit lands on the source
    // record and not a copy of it.
    final source = kContactByName(client['name']) ?? client;

    setState(() {
      // Updating the map in place rather than popping a result back. Every page
      // shares these same map objects, so one write updates all of them and the
      // nine call sites don't each need their own result handling.
      source.addAll(updated);

      // When we arrived through a job row, 'source' and 'client' are different
      // maps — update this one too so the page redraws with the new details
      client.addAll(updated);
    });
  }

  // Derives color from payment status string — used in avatar, pill, and section accents.
  Color _statusColor(String? status) {
    switch (status) {
      case 'Paid':    return AppColors.success;
      case 'Pending': return AppColors.warning;
      case 'Overdue': return AppColors.danger;
      default:        return AppColors.muted;
    }
  }

  // Returns first letter of first and last name. 'Tom Harrington' → 'TH'
  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }

  // Renders a section header label in the muted slate color used across the app.
  Widget _sectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11.0,
          fontWeight: FontWeight.bold,
          color: AppColors.muted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // Renders a single label + value row inside a section container.
  // Returns null if value is null or empty so callers can skip rendering.
  Widget? _infoRow(String label, String? value) {
    if (value == null || value.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90.0, // fixed width keeps all values left-aligned
            child: Text(label,
              style: const TextStyle(
                fontSize: 13.0,
                color: AppColors.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(value,
              style: const TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Wraps a list of info rows in the standard dark surface container.
  // Filters out null rows so missing fields leave no gap or empty space.
  Widget _sectionCard(String header, List<Widget?> rows) {
    // remove null entries (fields that weren't provided in the data map)
    final visibleRows = rows.whereType<Widget>().toList();
    if (visibleRows.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(header),
          // insert a thin divider between rows, but not after the last one
          ...visibleRows.asMap().entries.map((entry) {
            final isLast = entry.key == visibleRows.length - 1;
            return Column(
              children: [
                entry.value,
                if (!isLast)
                  const Divider(color: AppColors.border, thickness: 1.0, height: 1.0),
              ],
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = client['status'];
    final statusColor = _statusColor(status);
    final name = client['name'] ?? 'Unknown Client';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        // leading replaces the default back button with a styled circular icon
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18.0),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Client Details',
          style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Edit works from wherever this page was opened — contacts, the
          // dashboard, a task, a schedule row
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20.0),
            color: AppColors.primary,
            tooltip: 'Edit contact',
            onPressed: _editContact,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /*  ── HERO HEADER: avatar + name + status pill ──────────────────  */

            Center(
              child: Column(
                children: [
                  // Large initials avatar — tinted with the status color
                  CircleAvatar(
                    radius: 36.0,
                    backgroundColor: statusColor.withValues(alpha: 0.15),
                    child: Text(
                      _initials(name),
                      style: TextStyle(
                        fontSize: 26.0,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  Text(name,
                    style: const TextStyle(
                      fontSize: 22.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8.0),

                  // Payment status pill — same pill style used on list tiles
                  if (status != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 5.0),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      child: Text(status,
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24.0),

            /*  ── ACTION BUTTONS: Call / Text / Email ───────────────────────  */

            Container(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(6.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _actionButton(
                    icon: Icons.phone_outlined,
                    label: 'Call',
                    enabled: (client['phone'] ?? '').isNotEmpty,
                    onTap: () => _launch('tel', client['phone']),
                  ),
                  _verticalDivider(),
                  _actionButton(
                    icon: Icons.chat_bubble_outline,
                    label: 'Text',
                    enabled: (client['phone'] ?? '').isNotEmpty,
                    onTap: () => _launch('sms', client['phone']),
                  ),
                  _verticalDivider(),
                  _actionButton(
                    icon: Icons.mail_outline,
                    label: 'Email',
                    enabled: (client['email'] ?? '').isNotEmpty,
                    onTap: () => _launch('mailto', client['email']),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12.0),

            /*  ── CONTACT INFO SECTION ──────────────────────────────────────  */

            _sectionCard('Contact Info', [
              _infoRow('Phone',   client['phone']),
              _infoRow('Email',   client['email']),
              _infoRow('Address', client['address']),
            ]),

            /*  ── SERVICE DETAILS SECTION ───────────────────────────────────  */

            _sectionCard('Service Details', [
              _infoRow('Service',  client['service']),
              _infoRow('Schedule', client['schedule']),
              _infoRow('Price',    client['price'] ?? client['amount']),
              _infoRow('Last Job', client['time']),
            ]),

            /*  ── NOTES SECTION ─────────────────────────────────────────────  */

            if (client['notes'] != null && client['notes']!.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12.0),
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader('Notes'),
                    Text(client['notes']!,
                      style: const TextStyle(
                        fontSize: 13.0,
                        color: AppColors.textSecondary,
                        height: 1.5, // line-height for readability on multi-line notes
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
  }

  // Hands a URI to the OS and lets it pick the app: tel: opens the dialer,
  // sms: the messages app, mailto: the mail app.
  //
  // Worth knowing: tel: does nothing on the iOS Simulator, because there's no
  // Phone app installed there. It only actually rings on a real device.
  Future<void> _launch(String scheme, String? value) async {
    if (value == null || value.isEmpty) return;
    await launchUrl(Uri(scheme: scheme, path: value));
  }

  // Builds one of the three circular action buttons (Call / Text / Email).
  // 'enabled' is false when the contact has no number or email — the button
  // greys out instead of sitting there looking tappable and doing nothing.
  Widget _actionButton({
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final color = enabled ? AppColors.primary : AppColors.disabled;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6.0),
        // A null onTap is what makes InkWell skip its ripple, so a disabled
        // button gives no feedback rather than pretending to work
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Column(
            children: [
              Container(
                width: 48.0,
                height: 48.0,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22.0),
              ),
              const SizedBox(height: 6.0),
              Text(label,
                style: TextStyle(
                  fontSize: 12.0,
                  color: enabled ? AppColors.muted : AppColors.disabled,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Thin vertical line between action buttons — pure visual separator.
  Widget _verticalDivider() {
    return Container(
      width: 1.0,
      height: 40.0,
      color: AppColors.border,
    );
  }
}
