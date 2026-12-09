/// The answer for visitors with a job rather than a project.
const hiringNeed = 'Hire you for my team';
const leadNeeds = ['Mobile app', 'Website', 'Backend or API', 'Admin dashboard', 'Fix bugs in my app', hiringNeed, 'Other'];
const leadBudgets = [r'Under $500', r'$500 – $1,500', r'$1,500 – $5,000', r'$5,000+', 'Not sure yet'];
const leadTimelines = ['ASAP', 'Within a month', '1–3 months', 'Just exploring'];

/// Where a lead added in the dashboard came from. Leads from the site's form have none.
const leadSources = ['WhatsApp', 'Phone call', 'Email', 'Referral', 'LinkedIn', 'Social media', 'In person', 'Other'];

enum LeadStatus {
  // "new" is a reserved word
  fresh('new', 'New'),
  contacted('contacted', 'Contacted'),
  closed('closed', 'Closed');

  final String value;
  final String label;

  const LeadStatus(this.value, this.label);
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

  const Lead({required this.id, required this.request, required this.status, required this.createdAt});

  factory Lead.fromJson(String id, Map<String, dynamic> json, DateTime createdAt) => Lead(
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
    status: LeadStatus.values.firstWhere((status) => status.value == json['status'], orElse: () => LeadStatus.fresh),
    createdAt: createdAt,
  );
}
