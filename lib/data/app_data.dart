// Single source of truth for hardcoded contacts.
// Both the Contacts page and the Tasks page import from here so they always
// show the same list. When we add a real database, this file goes away.
final List<Map<String, String>> kContacts = [
  {'name': 'Marcus Webb',    'service': 'Lawn Mowing',    'phone': '555-111-2222', 'email': 'marcus@example.com',  'schedule': 'Every Monday',    'price': '\$85',  'status': 'Paid',    'address': '12 Oak Lane',     'notes': 'Gate code is 1234. Dog in backyard — keep closed.'},
  {'name': 'Sandra Torres',  'service': 'Hedge Trimming', 'phone': '555-333-4444', 'email': 'sandra@example.com',  'schedule': 'Every Wednesday', 'price': '\$65',  'status': 'Paid',    'address': '88 Maple Ave',    'notes': 'Prefers contact by text only.'},
  {'name': 'Derek Liu',      'service': 'Lawn + Edging',  'phone': '555-555-6666', 'email': 'derek@example.com',   'schedule': 'Every Friday',    'price': '\$120', 'status': 'Pending', 'address': '5 Birchwood Ct',  'notes': ''},
  {'name': 'Brenda Okafor',  'service': 'Leaf Cleanup',   'phone': '555-777-8888', 'email': 'brenda@example.com',  'schedule': 'Bi-weekly',       'price': '\$55',  'status': 'Pending', 'address': '200 Elm Street',  'notes': 'Invoice sent — waiting on check.'},
  {'name': 'Tom Harrington', 'service': 'Lawn Mowing',    'phone': '555-999-0000', 'email': 'tomh@example.com',    'schedule': 'Every Tuesday',   'price': '\$75',  'status': 'Overdue', 'address': '77 Ridgeline Rd', 'notes': 'Called twice — no response. Try again Friday.'},
  {'name': 'Karen Mills',    'service': 'Cleanup',        'phone': '555-222-3333', 'email': 'karen@example.com',   'schedule': 'Monthly',         'price': '\$90',  'status': 'Overdue', 'address': '31 Sunset Blvd',  'notes': 'Left voicemail. Follow up by end of week.'},
];

// Builds a 'YYYY-MM-DD' string for a day relative to today.
// Jobs are dated this way instead of with fixed dates so the demo data never
// goes stale — hardcode a real date and every job reads as past due in a month.
//
// Passing the day straight into the DateTime constructor (rather than adding a
// Duration) lets Dart roll the month and year over for us, so day 35 of November
// correctly becomes December 5th.
String _dayFromToday(int daysAhead) {
  final now = DateTime.now();
  final d   = DateTime(now.year, now.month, now.day + daysAhead);
  // padLeft(2, '0') turns 3 into '03' so the string is always the same width
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// Every scheduled job, today and upcoming. The dashboard filters this down to
// today's jobs; the schedule page shows the whole thing grouped by day.
// Same single-source-of-truth idea as kContacts above.
final List<Map<String, String>> kScheduledJobs = [

  // ── Today ─────────────────────────────────────────────────────────────────
  {'name': 'Marcus Webb',    'service': 'Lawn Mowing',         'date': _dayFromToday(0),  'time': '8:00 AM',  'price': '\$85',  'status': 'Paid',    'phone': '555-111-2222', 'email': 'marcus@example.com', 'schedule': 'Every Monday',    'address': '12 Oak Lane',     'notes': 'Gate code is 1234. Dog in backyard — keep closed.'},
  {'name': 'Sandra Torres',  'service': 'Hedge Trimming',      'date': _dayFromToday(0),  'time': '10:30 AM', 'price': '\$65',  'status': 'Paid',    'phone': '555-333-4444', 'email': 'sandra@example.com', 'schedule': 'Every Wednesday', 'address': '88 Maple Ave',    'notes': 'Prefers contact by text only.'},
  {'name': 'Derek Liu',      'service': 'Lawn Mowing + Edging','date': _dayFromToday(0),  'time': '1:00 PM',  'price': '\$120', 'status': 'Pending', 'phone': '555-555-6666', 'email': 'derek@example.com',  'schedule': 'Every Friday',    'address': '5 Birchwood Ct',  'notes': ''},
  {'name': 'Brenda Okafor',  'service': 'Leaf Cleanup',        'date': _dayFromToday(0),  'time': '3:30 PM',  'price': '\$55',  'status': 'Pending', 'phone': '555-777-8888', 'email': 'brenda@example.com', 'schedule': 'Bi-weekly',       'address': '200 Elm Street',  'notes': 'Invoice sent — waiting on check.'},
  {'name': 'Tom Harrington', 'service': 'Lawn Mowing',         'date': _dayFromToday(0),  'time': '5:00 PM',  'price': '\$75',  'status': 'Overdue', 'phone': '555-999-0000', 'email': 'tomh@example.com',   'schedule': 'Every Tuesday',   'address': '77 Ridgeline Rd', 'notes': 'Called twice — no response. Try again Friday.'},

  // ── Tomorrow ──────────────────────────────────────────────────────────────
  {'name': 'Karen Mills',    'service': 'Cleanup',             'date': _dayFromToday(1),  'time': '9:00 AM',  'price': '\$90',  'status': 'Pending', 'phone': '555-222-3333', 'email': 'karen@example.com',  'schedule': 'Monthly',         'address': '31 Sunset Blvd',  'notes': 'Left voicemail. Follow up by end of week.'},
  {'name': 'Marcus Webb',    'service': 'Gutter Clearing',     'date': _dayFromToday(1),  'time': '2:00 PM',  'price': '\$110', 'status': 'Pending', 'phone': '555-111-2222', 'email': 'marcus@example.com', 'schedule': 'One-off',         'address': '12 Oak Lane',     'notes': 'Ladder access through side gate.'},

  // ── Later this week ───────────────────────────────────────────────────────
  {'name': 'Sandra Torres',  'service': 'Hedge Trimming',      'date': _dayFromToday(3),  'time': '10:30 AM', 'price': '\$65',  'status': 'Pending', 'phone': '555-333-4444', 'email': 'sandra@example.com', 'schedule': 'Every Wednesday', 'address': '88 Maple Ave',    'notes': 'Prefers contact by text only.'},
  {'name': 'Derek Liu',      'service': 'Lawn Mowing + Edging','date': _dayFromToday(4),  'time': '1:00 PM',  'price': '\$120', 'status': 'Pending', 'phone': '555-555-6666', 'email': 'derek@example.com',  'schedule': 'Every Friday',    'address': '5 Birchwood Ct',  'notes': ''},
  {'name': 'Tom Harrington', 'service': 'Leaf Cleanup',        'date': _dayFromToday(4),  'time': '4:00 PM',  'price': '\$70',  'status': 'Pending', 'phone': '555-999-0000', 'email': 'tomh@example.com',   'schedule': 'Every Tuesday',   'address': '77 Ridgeline Rd', 'notes': ''},

  // ── Next week ─────────────────────────────────────────────────────────────
  {'name': 'Marcus Webb',    'service': 'Lawn Mowing',         'date': _dayFromToday(7),  'time': '8:00 AM',  'price': '\$85',  'status': 'Pending', 'phone': '555-111-2222', 'email': 'marcus@example.com', 'schedule': 'Every Monday',    'address': '12 Oak Lane',     'notes': 'Gate code is 1234. Dog in backyard — keep closed.'},
  {'name': 'Brenda Okafor',  'service': 'Leaf Cleanup',        'date': _dayFromToday(8),  'time': '11:00 AM', 'price': '\$55',  'status': 'Pending', 'phone': '555-777-8888', 'email': 'brenda@example.com', 'schedule': 'Bi-weekly',       'address': '200 Elm Street',  'notes': ''},
  {'name': 'Sandra Torres',  'service': 'Hedge Trimming',      'date': _dayFromToday(10), 'time': '10:30 AM', 'price': '\$65',  'status': 'Pending', 'phone': '555-333-4444', 'email': 'sandra@example.com', 'schedule': 'Every Wednesday', 'address': '88 Maple Ave',    'notes': 'Prefers contact by text only.'},
  {'name': 'Karen Mills',    'service': 'Pressure Washing',    'date': _dayFromToday(12), 'time': '9:30 AM',  'price': '\$150', 'status': 'Pending', 'phone': '555-222-3333', 'email': 'karen@example.com',  'schedule': 'One-off',         'address': '31 Sunset Blvd',  'notes': 'Quoted over the phone — confirm before starting.'},
];

// ── Dashboard figures ────────────────────────────────────────────────────────
// Everything below is READ-ONLY and derived from the two lists above. The
// dashboard used to hardcode these numbers, which meant it claimed 38 clients
// when there were 6, and had 'April 2026' frozen in the header. Computing them
// here means the dashboard can't drift out of step with the rest of the app,
// and the same figures can be reused anywhere else that needs them.

// '8:00 AM' becomes 480 (8 × 60). Converting to a plain number is what lets
// times be compared and sorted — as strings, '10:30 AM' sorts before '8:00 AM'.
int minutesOfDay(String time) {
  final parts  = time.split(' ');      // ['8:00', 'AM']
  final hm     = parts[0].split(':');  // ['8', '00']
  var   hour   = int.parse(hm[0]);
  final minute = int.parse(hm[1]);

  // 12 is the odd one out on a 12-hour clock: 12 AM is hour 0 and 12 PM is
  // hour 12, so zero it first and let the PM check add the 12 back
  if (hour == 12) hour = 0;
  if (parts[1] == 'PM') hour += 12;

  return hour * 60 + minute;
}

// Prices are stored as display strings like '$85', so strip out everything
// that isn't a digit before trying to add them up.
int _priceValue(String? price) {
  final digits = (price ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  return digits.isEmpty ? 0 : int.parse(digits);
}

// 'November 2026' — replaces the hardcoded month on the Payment Status card.
String get kCurrentMonthLabel {
  const months = [
    'January', 'February', 'March',     'April',   'May',      'June',
    'July',    'August',   'September', 'October', 'November', 'December',
  ];
  final now = DateTime.now();
  return '${months[now.month - 1]} ${now.year}';
}

int get kActiveClientCount => kContacts.length;

// Every job scheduled for today, in clock order.
List<Map<String, String>> get kJobsToday {
  final today = _dayFromToday(0);
  final jobs  = kScheduledJobs.where((j) => j['date'] == today).toList();
  jobs.sort((a, b) => minutesOfDay(a['time']!).compareTo(minutesOfDay(b['time']!)));
  return jobs;
}

// Today's jobs that haven't happened yet — compares each job's start time
// against the clock right now, so this shrinks as the day goes on.
int get kJobsRemainingToday {
  final now        = DateTime.now();
  final minutesNow = now.hour * 60 + now.minute;
  return kJobsToday.where((j) => minutesOfDay(j['time']!) > minutesNow).length;
}

// Total owed across every client marked Overdue.
int get kOverdueTotal => kContacts
    .where((c) => c['status'] == 'Overdue')
    .fold(0, (sum, c) => sum + _priceValue(c['price']));

// How many clients sit at a given payment status — feeds the Paid / Pending /
// Overdue chips on the Payment Status card.
int kClientsWithStatus(String status) =>
    kContacts.where((c) => c['status'] == status).length;
