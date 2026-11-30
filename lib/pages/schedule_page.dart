import 'package:flutter/material.dart';
import 'package:client_pilot/theme/app_colors.dart';
import 'package:client_pilot/data/app_data.dart';
import 'package:client_pilot/pages/client_detail_page.dart';
import 'package:client_pilot/pages/add_job.dart';

// The full job schedule — today plus everything upcoming, grouped by day.
// Pushed from the 'View All' link on the dashboard's Today's Schedule card.
//
// StatefulWidget because adding a job has to redraw the list.
//
// It has its own Scaffold (unlike the bottom nav tab pages) because it sits on
// top of the navigation stack, which is also what gives us the back arrow.
class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {

  // Opens the new job form and waits for it to close. AddJob pops with the
  // finished job map, or with null if the user backed out without saving.
  Future<void> _addJob() async {
    final newJob = await Navigator.push<Map<String, String>>(
      context,
      // kContacts is the client list the form's picker searches through
      MaterialPageRoute(builder: (_) => AddJob(contacts: kContacts)),
    );

    // Added to the shared list rather than a local copy, so the dashboard
    // picks the job up too. setState redraws with the new job in place —
    // _groupByDay re-runs and drops it into the right day automatically.
    if (newJob != null) {
      setState(() => kScheduledJobs.add(newJob));
    }
  }

  // ── Grouping ──────────────────────────────────────────────────────────────
  // Turns the flat job list into {day label: [jobs for that day]}, earliest
  // first. Dart preserves the order keys were inserted in, so building this
  // from a sorted list is what keeps the sections in chronological order.
  Map<String, List<Map<String, String>>> _groupByDay(
      List<Map<String, String>> jobs) {

    // Copy before sorting — sort() rearranges in place, and we don't want to
    // reorder the shared kScheduledJobs list that other pages read from
    final sorted = [...jobs]..sort((a, b) {
      // Dates are 'YYYY-MM-DD', so comparing them as plain strings already
      // sorts them correctly — no need to parse into DateTime just to order
      final byDate = a['date']!.compareTo(b['date']!);
      if (byDate != 0) return byDate;

      // Same day, so fall back to clock order. This can't be a string compare:
      // '10:30 AM' sorts before '8:00 AM' alphabetically, which is wrong
      return _minutesOfDay(a['time']!).compareTo(_minutesOfDay(b['time']!));
    });

    final grouped = <String, List<Map<String, String>>>{};
    for (final job in sorted) {
      // putIfAbsent starts a new list the first time we see a day, then
      // every later job on that day gets added to the same one
      grouped.putIfAbsent(_dayLabel(job['date']!), () => []).add(job);
    }
    return grouped;
  }

  // '8:00 AM' becomes 480 (8 × 60). Converting to a plain number is what lets
  // the sort above put 8:00 AM before 10:30 AM.
  int _minutesOfDay(String time) {
    final parts  = time.split(' ');      // ['8:00', 'AM']
    final hm     = parts[0].split(':');  // ['8', '00']
    var   hour   = int.parse(hm[0]);
    final minute = int.parse(hm[1]);

    // 12 is the odd one out on a 12-hour clock: 12 AM is hour 0 and 12 PM is
    // hour 12, so zero it first and let the PM check below add the 12 back
    if (hour == 12) hour = 0;
    if (parts[1] == 'PM') hour += 12;

    return hour * 60 + minute;
  }

  // ── Date labels ───────────────────────────────────────────────────────────
  // 'Today', 'Tomorrow', or 'Wednesday, December 3'
  String _dayLabel(String dateStr) {
    final date    = DateTime.parse(dateStr);
    final now     = DateTime.now();

    // Strip the time off both sides before comparing. Without this, a job at
    // 8am "today" would be a negative difference and never match
    final today   = DateTime(now.year, now.month, now.day);
    final thatDay = DateTime(date.year, date.month, date.day);

    final daysAway = thatDay.difference(today).inDays;
    if (daysAway == 0) return 'Today';
    if (daysAway == 1) return 'Tomorrow';

    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
    ];
    const months = [
      'January', 'February', 'March',     'April',   'May',      'June',
      'July',    'August',   'September', 'October', 'November', 'December',
    ];

    // DateTime.weekday counts 1-7 starting at Monday, and month counts 1-12,
    // so both need a -1 to line up with these zero-indexed lists
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  // Maps a payment status to its color. The dashboard writes this as a nested
  // ternary in four places; a helper keeps it in one spot so the colors can't
  // drift apart.
  Color _statusColor(String? status) {
    switch (status) {
      case 'Paid':    return AppColors.success;
      case 'Pending': return AppColors.warning;
      default:        return AppColors.danger; // Overdue / anything else
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final grouped = _groupByDay(kScheduledJobs);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          // Adding a job lives on the page that lists jobs, same as the '+'
          // on the Tasks and Contacts pages
          IconButton(
            icon: const Icon(Icons.add),
            color: AppColors.primary,
            tooltip: 'Add job',
            onPressed: _addJob,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Spread one header + one card per day into the list
          for (final entry in grouped.entries) ...[
            _buildDayHeader(entry.key, entry.value.length),
            _buildDayCard(context, entry.value),
            const SizedBox(height: 20.0),
          ],
        ],
      ),
    );
  }

  // Section header above each day's card — 'TODAY · 5 JOBS'
  Widget _buildDayHeader(String label, int jobCount) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        // Only add the 's' when there's more than one, so it doesn't read '1 jobs'
        '${label.toUpperCase()} · $jobCount ${jobCount == 1 ? 'JOB' : 'JOBS'}',
        style: const TextStyle(
          fontSize: 11.0,
          fontWeight: FontWeight.bold,
          color: AppColors.muted,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // One white card holding all of a day's jobs, divided into rows
  Widget _buildDayCard(BuildContext context, List<Map<String, String>> jobs) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(6.0),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Column(
        children: [
          for (int i = 0; i < jobs.length; i++) ...[
            _buildJobRow(context, jobs[i]),
            // Skip the divider after the last row so the card doesn't end on
            // a dangling line
            if (i != jobs.length - 1)
              const Divider(color: AppColors.border, thickness: 1.0, height: 1.0),
          ],
        ],
      ),
    );
  }

  // A single job — same layout as the rows on the dashboard so the two screens
  // feel like the same app
  Widget _buildJobRow(BuildContext context, Map<String, String> job) {
    final statusColor = _statusColor(job['status']);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6.0),
        // Same destination as tapping a job on the dashboard
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ClientDetailPage(client: job)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            children: [

              // Fixed width so every row's time lines up in a column
              SizedBox(
                width: 52.0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job['time']!.split(' ')[0], // '8:00' out of '8:00 AM'
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(job['time']!.split(' ')[1], // 'AM' out of '8:00 AM'
                      style: const TextStyle(fontSize: 10.0, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),

              // Client and service. Expanded lets long service names wrap
              // instead of overflowing off the edge of the card
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job['name']!,
                      style: const TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3.0),
                    Text(job['service']!,
                      style: const TextStyle(fontSize: 12.0, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),

              // Price and payment status pill
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(job['price']!,
                    style: const TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 3.0),
                    decoration: BoxDecoration(
                      // Same color at 12% opacity makes a soft tinted pill
                      // instead of a solid block of color
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: Text(job['status']!,
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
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
