
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:client_pilot/theme/app_colors.dart';
import 'package:client_pilot/pages/client_detail_page.dart';
import 'package:client_pilot/pages/schedule_page.dart';
import 'package:client_pilot/data/app_data.dart';

class HomeDashboardPage extends StatefulWidget {
  // Called when the tasks line is tapped. HomePage owns which tab is showing,
  // so it hands us a callback rather than us trying to switch tabs from here.
  final VoidCallback? onViewTasks;

  const HomeDashboardPage({super.key, this.onViewTasks});

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {

  final List<Map<String, String>> todayJobs = [
    {'name': 'Marcus Webb',    'service': 'Lawn Mowing',        'time': '8:00 AM',  'price': '\$85',  'status': 'Paid',    'phone': '555-111-2222', 'email': 'marcus@example.com',  'schedule': 'Every Monday',    'address': '12 Oak Lane',       'notes': 'Gate code is 1234. Dog in backyard — keep closed.'},
    {'name': 'Sandra Torres',  'service': 'Hedge Trimming',     'time': '10:30 AM', 'price': '\$65',  'status': 'Paid',    'phone': '555-333-4444', 'email': 'sandra@example.com',  'schedule': 'Every Wednesday', 'address': '88 Maple Ave',      'notes': 'Prefers contact by text only.'},
    {'name': 'Derek Liu',      'service': 'Lawn Mowing + Edging','time': '1:00 PM', 'price': '\$120', 'status': 'Pending', 'phone': '555-555-6666', 'email': 'derek@example.com',   'schedule': 'Every Friday',    'address': '5 Birchwood Ct',    'notes': ''},
    {'name': 'Brenda Okafor',  'service': 'Leaf Cleanup',       'time': '3:30 PM',  'price': '\$55',  'status': 'Pending', 'phone': '555-777-8888', 'email': 'brenda@example.com',  'schedule': 'Bi-weekly',       'address': '200 Elm Street',    'notes': 'Invoice sent — waiting on check.'},
    {'name': 'Tom Harrington', 'service': 'Lawn Mowing',        'time': '5:00 PM',  'price': '\$75',  'status': 'Overdue', 'phone': '555-999-0000', 'email': 'tomh@example.com',    'schedule': 'Every Tuesday',   'address': '77 Ridgeline Rd',   'notes': 'Called twice — no response. Try again Friday.'},
  ];

  final List<Map<String, String>> overdueClients = [
    {'name': 'Tom Harrington', 'days': '14 days overdue', 'amount': '\$75',  'status': 'Overdue', 'phone': '555-999-0000', 'email': 'tomh@example.com',   'service': 'Lawn Mowing', 'schedule': 'Every Tuesday', 'address': '77 Ridgeline Rd',  'notes': 'Called twice — no response. Try again Friday.'},
    {'name': 'Karen Mills',    'days': '9 days overdue',  'amount': '\$90',  'status': 'Overdue', 'phone': '555-222-3333', 'email': 'karen@example.com',  'service': 'Cleanup',     'schedule': 'Monthly',       'address': '31 Sunset Blvd',   'notes': 'Left voicemail. Follow up by end of week.'},
    {'name': 'Phil Gentry',    'days': '30 days no service', 'amount': '\$0','status': 'Overdue', 'phone': '555-444-5555', 'email': 'phil@example.com',   'service': 'Lawn Mowing', 'schedule': 'Inactive',      'address': '9 Clearwater Dr',  'notes': 'Has not booked in 30 days. Reach out to re-engage.'},
  ];

  final List<Map<String, String>> paymentStatus = [
    {'name': 'Marcus Webb',   'service': 'Lawn Mowing',    'amount': '\$85',  'status': 'Paid',    'phone': '555-111-2222', 'email': 'marcus@example.com',  'schedule': 'Every Monday',    'address': '12 Oak Lane',     'notes': 'Gate code is 1234. Dog in backyard — keep closed.'},
    {'name': 'Sandra Torres', 'service': 'Hedge Trimming', 'amount': '\$65',  'status': 'Paid',    'phone': '555-333-4444', 'email': 'sandra@example.com',  'schedule': 'Every Wednesday', 'address': '88 Maple Ave',    'notes': 'Prefers contact by text only.'},
    {'name': 'Derek Liu',     'service': 'Lawn + Edging',  'amount': '\$120', 'status': 'Pending', 'phone': '555-555-6666', 'email': 'derek@example.com',   'schedule': 'Every Friday',    'address': '5 Birchwood Ct',  'notes': ''},
    {'name': 'Brenda Okafor', 'service': 'Leaf Cleanup',   'amount': '\$55',  'status': 'Pending', 'phone': '555-777-8888', 'email': 'brenda@example.com',  'schedule': 'Bi-weekly',       'address': '200 Elm Street',  'notes': 'Invoice sent — waiting on check.'},
    {'name': 'Tom Harrington','service': 'Lawn Mowing',    'amount': '\$75',  'status': 'Overdue', 'phone': '555-999-0000', 'email': 'tomh@example.com',    'schedule': 'Every Tuesday',   'address': '77 Ridgeline Rd', 'notes': 'Called twice — no response. Try again Friday.'},
    {'name': 'Karen Mills',   'service': 'Cleanup',        'amount': '\$90',  'status': 'Overdue', 'phone': '555-222-3333', 'email': 'karen@example.com',   'schedule': 'Monthly',         'address': '31 Sunset Blvd',  'notes': 'Left voicemail. Follow up by end of week.'},
  ];

  Widget _buildPaymentTile(Map<String, String> payment) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6.0),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ClientDetailPage(client: payment),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: payment['status'] == 'Paid'
                  ? AppColors.success.withValues(alpha: 0.12)
                  : payment['status'] == 'Pending'
                    ? AppColors.warning.withValues(alpha: 0.12)
                    : AppColors.danger.withValues(alpha: 0.12),
                child: Text(
                  getInitials(payment['name']!),
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold,
                    color: payment['status'] == 'Paid'
                      ? AppColors.success
                      : payment['status'] == 'Pending'
                        ? AppColors.warning
                        : AppColors.danger,
                  ),
                ),
              ),
              SizedBox(width: 12.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(payment['name']!,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(payment['service']!,
                    style: TextStyle(
                      fontSize: 12.0,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              Spacer(),
              Text(payment['amount']!,
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: payment['status'] == 'Paid'
                    ? AppColors.success
                    : payment['status'] == 'Pending'
                      ? AppColors.warning
                      : AppColors.danger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Gets initials from 'Tom Harrington' → 'TH'
  String getInitials(String name) {
    List<String> parts = name.split(' ');
    return parts[0][0] + parts[1][0];
  }

  // ── Next job card ──────────────────────────────────────────────────────────

  // Hands a tel: URI to the OS, which shows the native call prompt.
  // Same approach the task detail page uses.
  Future<void> _callClient(Map<String, String> job) async {
    final phone = job['phone'] ?? '';
    if (phone.isEmpty) return;
    await launchUrl(Uri(scheme: 'tel', path: phone));
  }

  // Opens the job's address in the phone's maps app. The plain https form works
  // on both platforms — iOS hands it to Apple Maps, Android to Google Maps — so
  // there's no need for a different URL scheme per platform. Uri.https also
  // escapes the address for us, which matters because they contain spaces.
  Future<void> _navigateToJob(Map<String, String> job) async {
    final address = job['address'] ?? '';
    if (address.isEmpty) return;
    await launchUrl(
      Uri.https('maps.google.com', '/maps', {'q': address}),
      mode: LaunchMode.externalApplication,
    );
  }

  // Opens the client's own page. A job only carries a copy of their details,
  // so look the real contact up first — otherwise an edit made from there
  // would write to the copy and leave the actual contact unchanged.
  void _openContact(Map<String, String> job) {
    final contact = kContactByName(job['name']) ?? job;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ClientDetailPage(client: contact)),
    );
  }

  Widget _buildNextJobCard() {
    final job = kNextJob;

    // Say so plainly rather than rendering an empty card
    if (job == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(6.0),
        ),
        child: const Text('No upcoming jobs',
          style: TextStyle(color: AppColors.muted, fontSize: 14.0),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6.0),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8.0, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Label on the left, when it starts on the right
          Row(
            children: [
              const Text('NEXT JOB',
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.bold,
                  color: AppColors.muted,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              Text(kJobWhenLabel(job),
                style: const TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),

          Row(
            children: [
              // Tapping the name opens the client's page. The chevron is there
              // so it reads as tappable — a bold heading alone gives no hint
              Expanded(
                child: GestureDetector(
                  onTap: () => _openContact(job),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Flexible so a long name truncates instead of overflowing
                      Flexible(
                        child: Text(job['name'] ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 18.0, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Icon(Icons.chevron_right,
                          size: 18.0, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
              Text(job['price'] ?? '',
                style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 3.0),

          Text('${job['service'] ?? ''} · ${job['address'] ?? ''}',
            style: const TextStyle(fontSize: 12.0, color: AppColors.muted),
          ),
          const SizedBox(height: 14.0),

          // The two things you actually do with a next job
          Row(
            children: [
              Expanded(
                child: _jobActionButton(
                  icon: Icons.phone_outlined,
                  label: 'Call',
                  onTap: () => _callClient(job),
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: _jobActionButton(
                  icon: Icons.near_me_outlined,
                  label: 'Navigate',
                  onTap: () => _navigateToJob(job),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Outlined button used for Call and Navigate. Both look identical, so they
  // come from one builder rather than being written out twice.
  Widget _jobActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6.0),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.0),
            border: Border.all(color: AppColors.primary),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16.0, color: AppColors.primary),
              const SizedBox(width: 6.0),
              Text(label,
                style: const TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tasks summary line ─────────────────────────────────────────────────────

  Widget _buildTasksSummary() {
    // Only mention the counts that aren't zero, so it reads as
    // 'Tasks · 1 due today · 1 past due' rather than listing three zeroes
    final parts = <String>[
      if (kTasksDueToday > 0) '$kTasksDueToday due today',
      if (kTasksPastDue  > 0) '$kTasksPastDue past due',
      if (kTasksDueSoon  > 0) '$kTasksDueSoon due soon',
    ];

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(6.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(6.0),
        // Calls back up to HomePage, which switches to the Tasks tab
        onTap: widget.onViewTasks,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Row(
            children: [
              const Icon(Icons.check_circle_outline,
                  size: 18.0, color: AppColors.muted),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  parts.isEmpty ? 'No tasks due' : 'Tasks · ${parts.join(' · ')}',
                  style: const TextStyle(fontSize: 13.0),
                ),
              ),
              const Icon(Icons.chevron_right, size: 18.0, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The one thing that matters first thing in the morning:
            // where am I going next, and what do I need to get there
            _buildNextJobCard(),

            const SizedBox(height: 12.0),

            // Tasks as a single line. Three tiles spent a third of the screen
            // showing three single digits
            _buildTasksSummary(),


      // REVENUE THIS MONTH * ACTIVE CLIENTS * JOBS TODAY * OVERDUE PAYMENTS


            Column(
              children: [
                // First row - top 2 cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.all(3.0),
                        padding: EdgeInsets.all(10.0),
                        height: 95,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(6.0),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8.0,
                              offset: Offset(0, 2)
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('\$4,280',
                              style: TextStyle(
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            //SizedBox(height: 1.0),
                            Text('Revenue This Month',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 12.0,
                              ),
                            ),
                            // Green because revenue going up is good news.
                            // Navy is reserved for buttons and links
                            Text('^ +12%',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.all(3.0),
                        padding: EdgeInsets.all(10.0),
                        height: 95,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(6.0),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8.0,
                              offset: Offset(0, 2)
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$kActiveClientCount',
                              style: TextStyle(
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            //SizedBox(height: 8.0),
                            Text('Active Clients',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 12.0,
                              ),
                            ),
                            // Green like the other positive stats — gaining
                            // clients is good news, same as revenue going up
                            Text('^ 3 new',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // Second row - bottom 2 cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.all(3.0),
                        padding: EdgeInsets.all(10.0),
                        height: 95,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(6.0),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8.0,
                              offset: Offset(0, 2)
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${kJobsToday.length}',
                              style: TextStyle(
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            //SizedBox(height: 8.0),
                            Text('Jobs Today',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 12.0,
                              ),
                            ),
                            Text('^ 3 jobs completed',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.all(3.0),
                        padding: EdgeInsets.all(10.0),
                        height: 95,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(6.0),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8.0,
                              offset: Offset(0, 2)
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('\$$kOverdueTotal',
                              style: TextStyle(
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold,
                                //color: AppColors.danger,
                              ),
                            ),
                            //SizedBox(height: 8.0),
                            Text('Overdue Payments',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 12.0,
                              ),
                            ),
                            Text('^ 4 clients pending',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            /*                    SECCTION: TODAY'S SCHEDULE                  */

            Container(
              margin: EdgeInsets.symmetric(vertical: 10.0),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(6.0),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Today\'s Schedule',
                              style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text('${kJobsToday.length} jobs • $kJobsRemainingToday remaining',
                              style: TextStyle(
                                fontSize: 12.0,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                        Spacer(),

                        // Opens the full schedule — today plus everything upcoming.
                        // Material + InkWell gives the tap ripple; the padding
                        // widens the hit area so two small words are easy to hit
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6.0),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SchedulePage()),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8.0, vertical: 6.0),
                              child: Text('View All',
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Divider(
                    color: AppColors.border,
                    thickness: 1.0,
                    height: 1.0,
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Column(
                      children: [

                        // .asMap() converts the list into a map of {index: item}
                        // .entries gives us each {key: index, value: job} pair
                        // this lets us know WHICH position we are at in the loop
                        // which we need so we can skip the divider on the last item
                        ...todayJobs.asMap().entries.map((entry) {
                          final index = entry.key;   // the position number (0, 1, 2...)
                          final job = entry.value;   // the actual job map data
                          
                          // checks if this is the last item in the list
                          // todayJobs.length - 1 is the index of the last item
                          final isLast = index == todayJobs.length - 1;

                          return Column(
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(6.0),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ClientDetailPage(client: job),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12.0),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 52.0, // fixed width so all times line up
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(job['time']!.split(' ')[0], // gets '8:00' from '8:00 AM'
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                              Text(job['time']!.split(' ')[1], // gets 'AM' from '8:00 AM'
                                                style: TextStyle(
                                                  fontSize: 10.0,
                                                  color: AppColors.muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 8.0),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(job['name']!,
                                              style: TextStyle(
                                                fontSize: 14.0,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(height: 3.0),
                                            Text(job['service']!,
                                              style: TextStyle(
                                                fontSize: 12.0,
                                                color: AppColors.muted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Spacer(),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(job['price']!,
                                              style: TextStyle(
                                                fontSize: 14.0,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(height: 4.0),
                                            Container(
                                              padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                                              decoration: BoxDecoration(
                                                color: job['status'] == 'Paid'
                                                  ? AppColors.success.withValues(alpha: 0.12)
                                                  : job['status'] == 'Pending'
                                                    ? AppColors.warning.withValues(alpha: 0.12)
                                                    : AppColors.danger.withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(20.0),
                                              ),
                                              child: Text(job['status']!,
                                                style: TextStyle(
                                                  fontSize: 11.0,
                                                  fontWeight: FontWeight.bold,
                                                  color: job['status'] == 'Paid'
                                                    ? AppColors.success
                                                    : job['status'] == 'Pending'
                                                      ? AppColors.warning
                                                      : AppColors.danger,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              // if (!isLast) is an inline conditional in Flutter
                              // it only renders the Divider widget if this is NOT the last item
                              // this prevents an ugly trailing divider at the bottom of the list
                              if (!isLast)
                                Divider(
                                  color: AppColors.border,
                                  thickness: 1.0,
                                  height: 1.0,
                                ),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.0),
                ],
              ),
            ),

            /**                   SECTION: PAYMENT STATUS                         */

            Container(
              margin: EdgeInsets.symmetric(vertical: 10.0),
              padding: EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(6.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Payment Status',
                              style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(kCurrentMonthLabel,
                              style: TextStyle(
                                fontSize: 12.0,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                        Text('View All',
                          style: TextStyle(
                            fontSize: 12.0,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.0,),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: .0),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Row(
                            children: [
                              // PAID CHIP
                              Container(
                                width: 8.0,
                                height: 8.0,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 6.0),
                              Text('Paid: ${kClientsWithStatus('Paid')}',
                                style: TextStyle(
                                  fontSize: 11.0,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.0),
                    
                        // PENDING CHIP
                    
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8.0,
                                height: 8.0,
                                decoration: BoxDecoration(
                                  color: AppColors.warning,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 6.0),
                              Text('Pending: ${kClientsWithStatus('Pending')}',
                                style: TextStyle(
                                  fontSize: 11.0,
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.0),
                    
                        // OVERDUE CHIP
                    
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8.0,
                                height: 8.0,
                                decoration: BoxDecoration(
                                  color: AppColors.danger,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 6.0),
                              Text('Overdue: ${kClientsWithStatus('Overdue')}',
                                style: TextStyle(
                                  fontSize: 11.0,
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ], 
                    ),
                  ),

                  SizedBox(height: 12.0),
                  Divider(
                    color: AppColors.border,
                    thickness: 1.0,
                    height: 1.0,
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Column(
                      children: [
                       // OVERDUE SECTION
                      Padding(
                        padding: EdgeInsets.only(top: 8.0, bottom: 4.0),
                        child: Text('Overdue',
                          style: TextStyle(
                            fontSize: 11.0,
                            color: AppColors.danger,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      ...paymentStatus.where((p) => p['status'] == 'Overdue').map((payment) {
                        return _buildPaymentTile(payment);
                      }).toList(),

                      Divider(color: AppColors.border, thickness: 1.0, height: 16.0),

                      // PENDING SECTION
                      Padding(
                        padding: EdgeInsets.only(bottom: 4.0),
                        child: Text('Pending',
                          style: TextStyle(
                            fontSize: 11.0,
                            color: AppColors.warning,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      ...paymentStatus.where((p) => p['status'] == 'Pending').map((payment) {
                        return _buildPaymentTile(payment);
                      }).toList(),

                      Divider(color: AppColors.border, thickness: 1.0, height: 16.0),

                      // PAID SECTION
                      Padding(
                        padding: EdgeInsets.only(bottom: 4.0),
                        // Matches the green Paid badges on the tiles below it
                        child: Text('Recently Paid',
                          style: TextStyle(
                            fontSize: 11.0,
                            color: AppColors.success,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      ...paymentStatus.where((p) => p['status'] == 'Paid').map((payment) {
                        return _buildPaymentTile(payment);
                      }).toList(),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /*                    SECTION: NEEDS ATTENTION                  */

            Container(
              margin: EdgeInsets.symmetric(vertical: 10.0),
              padding: EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(6.0),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Needs Attention',
                            style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('Follow up required',
                            style: TextStyle(
                              fontSize: 12.0,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      Text('View All',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  ...overdueClients.map((client) {
                    return Column(
                      children: [
                        Divider(
                          color: AppColors.border,
                          thickness: 1.0,
                          height: 8.0,
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6.0),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ClientDetailPage(client: client),
                                ),
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.danger.withValues(alpha: 0.12),
                                    child: Text(
                                      getInitials(client['name']!),
                                      style: TextStyle(
                                        color: AppColors.danger,
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.0),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(client['name']!,
                                        style: TextStyle(
                                          fontSize: 14.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(client['days']!,
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          color: AppColors.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Spacer(),
                                  Text(client['amount']!,
                                    style: TextStyle(
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
        ),
      )
    );
  }
}