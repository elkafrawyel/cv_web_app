/// The answer for visitors with a job rather than a project.
const hiringNeed = 'Hire you for my team';
const leadNeeds = ['Mobile app', 'Website', 'Backend or API', 'Admin dashboard', 'Fix bugs in my app', hiringNeed, 'Other'];
const leadBudgets = [r'Under $500', r'$500 – $1,500', r'$1,500 – $5,000', r'$5,000+', 'Not sure yet'];
const leadTimelines = ['ASAP', 'Within a month', '1–3 months', 'Just exploring'];

/// Where a lead added in the dashboard came from. Leads from the site's form have none.
const leadSources = ['WhatsApp', 'Phone call', 'Email', 'Referral', 'LinkedIn', 'Social media', 'In person', 'Other'];

/// Suggested next steps; any text is allowed.
const leadNextActions = [
  'Send first response',
  'Request requirements',
  'Follow up',
  'Schedule call',
  'Prepare interview',
  'Send proposal',
  'Check proposal',
  'Close or nurture',
];

/// Common reasons a lead was lost; any text is allowed.
const leadLostReasons = ['Budget too low', 'Went with someone else', 'No reply', 'Not a good fit', 'Project cancelled', 'Timing'];

/// The pipeline, in order. The values match firestore.rules.
enum LeadStatus {
  // "new" is a reserved word
  fresh('new', 'New'),
  qualified('qualified', 'Qualified'),
  contacted('contacted', 'Contacted'),
  replied('replied', 'Replied'),
  callBooked('call', 'Call booked'),
  proposal('proposal', 'Proposal / interview'),
  won('won', 'Won'),
  lost('lost', 'Lost'),
  nurture('nurture', 'Nurture'),

  /// From before the pipeline had stages. Shown on old leads, never offered.
  closed('closed', 'Closed');

  final String value;
  final String label;

  const LeadStatus(this.value, this.label);

  static LeadStatus parse(Object? value) => values.firstWhere((status) => status.value == value, orElse: () => fresh);

  /// The stages you can pick.
  static List<LeadStatus> get offered => values.where((status) => status != closed).toList();

  /// Still being worked on, so it needs a next step.
  bool get isActive => index <= proposal.index;

  bool get isFinished => this == won || this == lost || this == closed;

  /// Moving into one of these means you were in touch.
  bool get meansContact => this == contacted || this == replied || this == callBooked || this == proposal;
}

enum LeadPriority {
  high('high', 'High'),
  normal('normal', 'Normal'),
  low('low', 'Low');

  final String value;
  final String label;

  const LeadPriority(this.value, this.label);

  static LeadPriority parse(Object? value) => values.firstWhere((priority) => priority.value == value, orElse: () => normal);
}

/// How you are tracking a lead, kept apart from what the visitor sent.
class LeadFollowUp {
  static const actionLimit = 120;
  static const notesLimit = 4000;
  static const reasonLimit = 120;

  final LeadPriority priority;
  final String? nextAction;

  /// The day the next action is due, at local midnight.
  final DateTime? dueOn;
  final String? notes;
  final String? lostReason;

  const LeadFollowUp({this.priority = LeadPriority.normal, this.nextAction, this.dueOn, this.notes, this.lostReason});

  static DateTime dayOf(DateTime time) => DateTime(time.year, time.month, time.day);
}

/// What a visitor fills in. The limits match firestore.rules.
class LeadDraft {
  static const nameLimit = 100;
  static const emailLimit = 200;
  static const phoneLimit = 30;
  static const companyLimit = 120;
  static const messageMin = 10;
  static const messageLimit = 4000;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final String name;
  final String email;
  final String message;

  /// Optional answers; null when skipped.
  final String? need;
  final String? budget;
  final String? timeline;
  final String? phone;
  final String? company;

  /// The project page the visitor came from.
  final String? projectName;

  /// Set for leads added in the dashboard, e.g. "WhatsApp". See [leadSources].
  final String? source;

  const LeadDraft({
    required this.name,
    required this.email,
    required this.message,
    this.need,
    this.budget,
    this.timeline,
    this.phone,
    this.company,
    this.projectName,
    this.source,
  });

  static bool isValidEmail(String value) => _email.hasMatch(value);

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'message': message,
    if (need != null) 'need': need,
    if (budget != null) 'budget': budget,
    if (timeline != null) 'timeline': timeline,
    if (phone != null) 'phone': phone,
    if (company != null) 'company': company,
    if (projectName != null) 'projectName': projectName,
    if (source != null) 'source': source,
  };

  /// The same request as a WhatsApp message, for when sending fails.
  String toMessage() => [
    'Hi Mahmoud, I found you through your website.',
    '',
    message,
    '',
    if (need != null) 'What I need: $need',
    if (budget != null) 'Budget: $budget',
    if (timeline != null) 'Timeline: $timeline',
    'Name: $name',
    'Email: $email',
    if (phone != null) 'Phone: $phone',
    if (company != null) 'Company: $company',
  ].join('\n');
}

/// A request as the dashboard sees it.
class Lead {
  final String id;
  final LeadDraft request;
  final LeadStatus status;
  final DateTime createdAt;
  final LeadFollowUp followUp;
  final DateTime? lastContactAt;

  const Lead({
    required this.id,
    required this.request,
    required this.status,
    required this.createdAt,
    this.followUp = const LeadFollowUp(),
    this.lastContactAt,
  });

  /// Whether the next step's day has passed while the lead is still open.
  bool isOverdue(DateTime now) => status.isActive && followUp.dueOn != null && followUp.dueOn!.isBefore(LeadFollowUp.dayOf(now));

  bool isDueToday(DateTime now) => status.isActive && followUp.dueOn == LeadFollowUp.dayOf(now);

  /// Open, but with nothing planned.
  bool get needsNextStep => status.isActive && (followUp.nextAction == null || followUp.dueOn == null);

  bool get isFullTime => request.need == hiringNeed;

  /// [readTime] turns stored timestamps into dates, so this file needs no Firestore import.
  factory Lead.fromJson(String id, Map<String, dynamic> json, DateTime createdAt, {DateTime? Function(Object?)? readTime}) => Lead(
    id: id,
    request: LeadDraft(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      message: json['message'] as String? ?? '',
      need: json['need'] as String?,
      budget: json['budget'] as String?,
      timeline: json['timeline'] as String?,
      phone: json['phone'] as String?,
      company: json['company'] as String?,
      projectName: json['projectName'] as String?,
      source: json['source'] as String?,
    ),
    status: LeadStatus.parse(json['status']),
    createdAt: createdAt,
    followUp: LeadFollowUp(
      priority: LeadPriority.parse(json['priority']),
      nextAction: json['nextAction'] as String?,
      dueOn: switch (readTime?.call(json['followUpAt'])) {
        final DateTime time => LeadFollowUp.dayOf(time),
        null => null,
      },
      notes: json['notes'] as String?,
      lostReason: json['lostReason'] as String?,
    ),
    lastContactAt: readTime?.call(json['lastContactAt']),
  );
}
