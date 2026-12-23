import 'dart:async';
import 'dart:io';

import 'package:get/get.dart';

import '../config/material.dart';
import '../config/app_colors.dart';
import '../config/app_routes.dart';
import '../config/utils.dart';
import '../mvvm/model/models.dart';
import '../mvvm/model/pro_models.dart';
import '../services/api_client.dart';
import '../services/device_service.dart';
import '../services/live_service.dart';
import 'session_repository.dart';

/// Data of the signed-in professional, loaded from the FastAPI backend
/// (`/pro/...` routes). Screens read the .obs fields, the methods call the
/// API and refill them. Live events refresh what changed.
class ProRepository {
  ProRepository() {
    if (Get.isRegistered<LiveService>()) {
      Get.find<LiveService>().events.listen(_onLive);
    }
  }

  ApiClient get _api => Get.find<ApiClient>();

  // Profile and application (P-02 to P-08, P-22)
  final name = ''.obs;
  final phone = ''.obs;
  final trade = ''.obs;
  final city = 'Sahiwal'.obs;
  final years = 0.obs;
  final bio = ''.obs;
  final categories = <String>{}.obs;
  final skills = <String>{}.obs; // sub skills, e.g. "Ceiling fan"
  final equipment = <String>{}.obs;
  final portfolio = <String>[].obs;
  final portfolioItems = <PortfolioPhoto>[];
  final policeClearanceUploaded = false.obs;
  final tradeCertificateUploaded = false.obs;
  final cnicUploaded = false.obs;
  final selfieUploaded = false.obs;
  final applicationSubmitted = false.obs;
  final approved = false.obs;

  // Verification (P-08 / P-40)
  final verification = 'DRAFT'.obs;
  final reviewReason = RxnString();
  final submittedAt = RxnString();
  final missingDocs = <String>[].obs;

  // Work settings (P-05, P-06, P-20, P-41)
  final online = false.obs;
  final acceptingJobs = false.obs;
  final radiusKm = 10.0.obs;
  final areas = <String>{}.obs;
  final travelMode = 'Bike'.obs;
  final weekdays = true.obs;
  final weekdayHours = '9:00 AM - 6:00 PM'.obs;
  final saturday = true.obs;
  final weekend = false.obs;
  final visitFee = 500.obs;
  final hourlyRate = 800.obs;
  String cnic = '';
  DateTime? birthDate;
  final timeOff = <TimeOff>[].obs;

  // Payout (P-07, P-33, P-34)
  final payoutMethod = 'Bank account'.obs;
  final accountTitle = ''.obs;
  final iban = ''.obs;
  final balance = 0.obs;
  final payoutPending = false.obs;
  final minPayout = 1000.obs;
  final lastPayout = Rxn<Map<String, dynamic>>();

  // Notification and security settings (P-37, P-38)
  final paymentAlerts = true.obs;
  final tipsAlerts = false.obs;

  final trustScore = 0.obs;
  final rating = 0.0.obs;
  final ratingCount = 0.obs;

  /// Raw GET /pro/me and GET /pro/dashboard, for the few numbers that have no field above.
  final me = Rxn<Map<String, dynamic>>();
  final dash = Rxn<Map<String, dynamic>>();

  /// Catalogue and Sahiwal areas, used by the skills and area pickers.
  final catalogue = <Map<String, dynamic>>[].obs;
  final zones = <Map<String, dynamic>>[].obs;

  final requests = <JobRequest>[].obs;
  final leadInfo = <String, LeadInfo>{};
  final jobs = <ProJob>[].obs;
  final txns = <EarningTxn>[].obs;
  final reviews = <ProReview>[].obs;
  final notices = <AppNotice>[].obs;
  final noticeData = <AppNotice, Map<String, dynamic>>{};
  final threads = <ChatThread>[].obs;
  final quoteVersions = <QuoteVersion>[].obs;
  final loading = false.obs;

  /// Chat screen still reads this list (chat itself is wired by the chat screen).
  final chat = <ChatMessage>[].obs;

  // Current job (P-12 to P-16)
  final activeRequestId = ''.obs;
  final current = Rxn<Map<String, dynamic>>();
  final stage = ProStage.enRoute.obs;
  final quoteLines = <ProQuoteItem>[].obs;
  final evidence = <String>[].obs;
  final diagnosisPhotos = <String>[].obs;
  final changeOrderSent = false.obs;
  String diagnosis = '';
  String workNote = '';

  Timer? _locationTimer;

  bool get _isPro => Get.isRegistered<SessionRepository>() && Get.find<SessionRepository>().role == AppRole.professional;

  // ---------- helpers ----------

  static DateTime? date(dynamic value) => value == null ? null : DateTime.tryParse(value as String)?.toLocal();

  static String when(dynamic value) {
    final d = date(value);
    if (d == null) return 'Flexible';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = day.difference(today).inDays;
    final label = diff == 0 ? 'Today' : (diff == 1 ? 'Tomorrow' : (diff == -1 ? 'Yesterday' : Fmt.shortDate(d)));
    return '$label, ${Fmt.time(d)}';
  }

  static (IconData, Tone) iconFor(String category) {
    final c = category.toLowerCase();
    if (c.contains('electric') || c.contains('solar') || c.contains('generator')) return (Icons.bolt_outlined, Tone.orange);
    if (c.contains('plumb') || c.contains('pump') || c.contains('geyser') || c.contains('seepage')) {
      return (Icons.water_drop_outlined, Tone.blue);
    }
    if (c.contains('clean') || c.contains('sofa') || c.contains('pest')) return (Icons.cleaning_services_outlined, Tone.teal);
    if (c.contains('ac') || c.contains('cool')) return (Icons.ac_unit_rounded, Tone.blue);
    return (Icons.build_outlined, Tone.blue);
  }

  String get currentJobId => (current.value?['id'] ?? '') as String;
  Map<String, dynamic>? get booking => current.value?['booking'] as Map<String, dynamic>?;
  Map<String, dynamic>? get payment => current.value?['payment'] as Map<String, dynamic>?;
  String get currentStatus => (current.value?['status'] ?? '') as String;
  List<String> get actions => List<String>.from(current.value?['allowed_actions'] as List? ?? const []);

  /// Quotes of the current job, newest first, without the visit-fee-only v1.
  List<Map<String, dynamic>> get workQuotes {
    final list = List<Map<String, dynamic>>.from(current.value?['quotes'] as List? ?? const []);
    list.removeWhere((q) => (q['labour_amount'] ?? 0) == 0 && (q['parts_amount'] ?? 0) == 0);
    list.sort((a, b) => (b['version'] as int).compareTo(a['version'] as int));
    return list;
  }

  Map<String, dynamic>? get approvedQuote => workQuotes.firstWhereOrNull((q) => q['status'] == 'ACCEPTED');

  int get quoteTotal => (approvedQuote?['total'] ?? workQuotes.firstOrNull?['total'] ?? 0) as int;
  int get draftTotal => currentVisitFee + quoteLines.fold(0, (sum, l) => sum + l.amount);
  int get currentVisitFee => (current.value?['visit_fee'] ?? 0) as int;

  JobRequest? get activeRequest => null;

  JobRequest request(String? id) => requests.firstWhere((r) => r.id == id, orElse: () => requests.first);

  ProJob? get activeJob => jobs.firstWhereOrNull((j) => j.status == ProJobStatus.active);

  int get todayEarnings => (dash.value?['today_earnings'] ?? 0) as int;
  int get weekEarnings => (dash.value?['week_earnings'] ?? 0) as int;
  int? get weekChange => dash.value?['week_change_percent'] as int?;
  List<int> get daily => List<int>.from(dash.value?['daily_earnings'] as List? ?? List.filled(7, 0));

  // ---------- loading ----------

  /// Everything the pro tabs show. Called when the pro shell opens.
  Future<void> loadAll() async {
    loading.value = true;
    try {
      await Future.wait([loadMe(), loadDashboard(), loadJobs(), loadEarnings(), loadNotices()]);
    } finally {
      loading.value = false;
    }
    if (online.value) _startLocation();
  }

  Future<void> loadCatalogue() async {
    if (catalogue.isNotEmpty && zones.isNotEmpty) return;
    final cats = await _api.get('/categories') as Map;
    catalogue.assignAll(List<Map<String, dynamic>>.from(cats['items'] as List));
    final z = await _api.get('/zones') as Map;
    zones.assignAll(List<Map<String, dynamic>>.from(z['items'] as List));
  }

  Future<void> loadMe() async {
    final data = await _api.get('/pro/me') as Map<String, dynamic>;
    _applyMe(data);
  }

  void _applyMe(Map<String, dynamic> data) {
    me.value = data;
    name.value = (data['name'] ?? '') as String;
    phone.value = (data['phone'] ?? '') as String;
    city.value = (data['city'] ?? 'Sahiwal') as String;
    years.value = (data['experience_years'] ?? 0) as int;
    bio.value = (data['bio'] ?? '') as String;
    online.value = data['is_online'] == true;
    acceptingJobs.value = online.value;
    trustScore.value = (data['trust_score'] ?? 0) as int;
    rating.value = ((data['rating'] ?? 0) as num).toDouble();
    ratingCount.value = (data['rating_count'] ?? 0) as int;
    _applyStatus(data['verification_status'] as String?, data['review_reason'] as String?);
    if (data['submitted_at'] != null) submittedAt.value = data['submitted_at'] as String;

    final skillList = List<Map>.from(data['skills'] as List? ?? const []);
    categories
      ..clear()
      ..addAll(skillList.map((s) => (s['category'] ?? '') as String).where((s) => s.isNotEmpty));
    trade.value = categories.isEmpty ? 'Professional' : categories.first;

    // empty means nothing saved yet, keep what the pro is picking right now
    final subSkills = List<String>.from(data['sub_skills'] as List? ?? const []);
    if (subSkills.isNotEmpty) skills.assignAll(subSkills);
    final tools = List<String>.from(data['equipment'] as List? ?? const []);
    if (tools.isNotEmpty) equipment.assignAll(tools);

    visitFee.value = (data['asked_visit_fee'] as int?) ?? visitFee.value;
    hourlyRate.value = (data['hourly_rate'] as int?) ?? hourlyRate.value;
    cnic = (data['cnic_number'] as String?) ?? cnic;
    birthDate = DateTime.tryParse('${data['date_of_birth']}') ?? birthDate;

    final areaList = List<Map>.from(data['areas'] as List? ?? const []);
    if (areaList.isNotEmpty) {
      areas
        ..clear()
        ..addAll(areaList.map((a) => a['area_name'] as String));
      radiusKm.value = ((areaList.first['radius_km'] ?? 10) as num).toDouble();
    }

    final docs = List<Map>.from(data['documents'] as List? ?? const []);
    final types = docs.map((d) => d['document_type']).toSet();
    cnicUploaded.value = types.contains('CNIC_FRONT') && types.contains('CNIC_BACK');
    selfieUploaded.value = types.contains('SELFIE');
    tradeCertificateUploaded.value = types.contains('CERTIFICATE');
    policeClearanceUploaded.value = types.contains('POLICE_CERTIFICATE');

    if (data['portfolio'] is List) {
      portfolioItems
        ..clear()
        ..addAll((data['portfolio'] as List).map((p) => PortfolioPhoto(p['id'] as String, (p['url'] ?? '') as String)));
      portfolio.assignAll(portfolioItems.map((p) => p.url));
    }

    final payout = data['payout_method'];
    if (payout is Map) {
      payoutMethod.value = (payout['method'] ?? 'Bank account') as String;
      accountTitle.value = (payout['title'] ?? '') as String;
      iban.value = (payout['account'] ?? '') as String;
    }

    final hours = data['working_hours'];
    if (hours is Map) {
      weekdays.value = hours['weekdays'] != false;
      weekdayHours.value = (hours['weekday_hours'] ?? weekdayHours.value) as String;
      saturday.value = hours['saturday'] != false;
      weekend.value = hours['sunday'] == true;
      travelMode.value = (hours['travel_mode'] ?? travelMode.value) as String;
      timeOff.assignAll([
        for (final t in (hours['time_off'] as List? ?? const [])) TimeOff(title: t['title'] as String, dates: t['dates'] as String),
      ]);
    }
  }

  void _applyStatus(String? status, String? reason) {
    verification.value = status ?? 'DRAFT';
    reviewReason.value = reason;
    approved.value = status == 'APPROVED';
    applicationSubmitted.value = status != null && status != 'DRAFT';
  }

  /// GET /pro/me/status for P-08.
  Future<void> loadStatus() async {
    final data = await _api.get('/pro/me/status') as Map<String, dynamic>;
    _applyStatus(data['verification_status'] as String?, data['review_reason'] as String?);
    submittedAt.value = data['submitted_at'] as String?;
    missingDocs.assignAll(List<String>.from(data['missing_documents'] as List? ?? const []));
  }

  Future<void> loadDashboard() async {
    final data = await _api.get('/pro/dashboard') as Map<String, dynamic>;
    dash.value = data;
    online.value = data['is_online'] == true;
    acceptingJobs.value = online.value;
    trustScore.value = (data['trust_score'] ?? 0) as int;
    name.value = (data['name'] ?? name.value) as String;
    await loadLeads();
  }

  Future<void> loadLeads() async {
    final data = await _api.get('/pro/leads', query: {'state': 'open'}) as Map;
    leadInfo.clear();
    requests.assignAll([for (final l in data['items'] as List) _toRequest(l as Map<String, dynamic>)]);
  }

  JobRequest _toRequest(Map<String, dynamic> lead) {
    final job = lead['job'] as Map<String, dynamic>;
    final category = (job['category']?['name'] ?? '') as String;
    final (icon, tone) = iconFor(category);
    final info = LeadInfo(
      jobId: job['id'] as String,
      expiresAt: date(lead['expires_at']),
      code: (job['code'] ?? '') as String,
      photos: [for (final m in (job['media'] as List? ?? const [])) if (m['media_type'] == 'photo') m['url'] as String],
    );
    leadInfo[lead['id'] as String] = info;
    final urgent = job['urgency'] != null && job['urgency'] != 'NORMAL';
    return JobRequest(
      id: lead['id'] as String,
      title: (job['title'] ?? category) as String,
      area: (job['area'] ?? job['address']?['area'] ?? 'Sahiwal') as String,
      km: ((lead['distance_km'] ?? 0) as num).toDouble(),
      minutesLeft: (info.secondsLeft / 60).ceil(),
      payout: (job['visit_fee'] ?? 0) as int,
      visitFee: (job['visit_fee'] ?? 0) as int,
      category: category,
      icon: urgent ? Icons.warning_amber_rounded : icon,
      tone: urgent ? Tone.red : tone,
      urgent: urgent,
      time: job['preferred_from'] == null ? (urgent ? 'Today, as soon as possible' : 'Flexible') : when(job['preferred_from']),
      description: (job['description'] ?? '') as String,
    );
  }

  /// GET /pro/leads/{id}, marks it viewed and returns the fresh request.
  Future<JobRequest> loadLead(String id) async {
    // here 'job' is the full job detail, so it also has the customer photos
    final data = await _api.get('/pro/leads/$id') as Map<String, dynamic>;
    final r = _toRequest(data);
    final i = requests.indexWhere((x) => x.id == id);
    if (i >= 0) requests[i] = r;
    return r;
  }

  Future<void> loadJobs() async {
    final data = await _api.get('/pro/jobs') as Map;
    final items = List<Map<String, dynamic>>.from(data['items'] as List);
    // The one being worked on is "active", other booked visits are "upcoming".
    final busy = items.firstWhereOrNull((j) => const ['IN_PROGRESS', 'COMPLETION_REQUESTED'].contains(j['status'])) ??
        items.firstWhereOrNull((j) => j['id'] == currentJobId && j['status'] == 'BOOKED') ??
        items.firstWhereOrNull((j) => j['status'] == 'BOOKED');
    jobs.assignAll([for (final j in items) _toJob(j, j == busy)]);
    activeRequestId.value = busy?['id'] as String? ?? '';
    threads.assignAll([
      for (final j in items.where((j) => const ['BOOKED', 'IN_PROGRESS', 'COMPLETION_REQUESTED', 'DISPUTED'].contains(j['status'])))
        ChatThread(name: j['title'] as String, last: '${j['area'] ?? 'Sahiwal'} · ${_statusText(j['status'] as String)}', time: when(j['updated_at']), jobId: j['id'] as String),
    ]);
  }

  static String _statusText(String s) => switch (s) {
        'BOOKED' => 'Visit booked',
        'IN_PROGRESS' => 'Work in progress',
        'COMPLETION_REQUESTED' => 'Waiting for customer',
        'DISPUTED' => 'Dispute open',
        'COMPLETED' => 'Completed',
        'CLOSED' => 'Closed',
        _ => s.toLowerCase(),
      };

  ProJob _toJob(Map<String, dynamic> j, bool isActive) {
    final s = j['status'] as String;
    final pay = j['payment'] as Map?;
    final category = (j['category']?['name'] ?? '') as String;
    final (icon, tone) = iconFor(category);
    final ProJobStatus status;
    String label;
    if (s == 'COMPLETED' || s == 'CLOSED') {
      status = ProJobStatus.completed;
      label = pay?['status'] == 'CASH_DUE' ? 'Cash to confirm' : 'Completed ${when(j['updated_at']).split(',').first.toLowerCase()}';
    } else if (s == 'CANCELLED' || s == 'EXPIRED') {
      status = ProJobStatus.cancelled;
      label = 'Cancelled ${when(j['updated_at']).split(',').first.toLowerCase()}';
    } else if (isActive || s == 'DISPUTED') {
      status = ProJobStatus.active;
      label = _statusText(s);
    } else {
      status = ProJobStatus.upcoming;
      label = when(j['preferred_from']);
    }
    return ProJob(
      id: j['id'] as String,
      title: (j['title'] ?? category) as String,
      area: (j['area'] ?? 'Sahiwal') as String,
      status: status,
      when: label,
      amount: (pay?['pro_earning'] ?? 0) as int,
      icon: icon,
      tone: tone,
      backendStatus: s,
      paymentId: pay?['id'] as String?,
      paymentStatus: pay?['status'] as String?,
    );
  }

  /// GET /pro/jobs/{id}; makes it the current job and works out the stage.
  Future<void> loadJob(String id) async {
    final data = await _api.get('/pro/jobs/$id') as Map<String, dynamic>;
    _setCurrent(data);
  }

  void _setCurrent(Map<String, dynamic> data) {
    final changedJob = data['id'] != currentJobId;
    current.value = data;
    stage.value = _stageOf(data);
    if (changedJob) {
      quoteLines.clear();
      evidence.clear();
      diagnosisPhotos.clear();
      diagnosis = '';
      workNote = '';
      changeOrderSent.value = false;
    }
    quoteVersions.assignAll([
      // numbered from 1, the visit fee quote the server starts with is not shown
      for (final (i, q) in workQuotes.indexed)
        QuoteVersion(
          version: workQuotes.length - i,
          amount: q['total'] as int,
          note: 'Sent ${when(q['created_at'])}',
          status: switch (q['status']) {
            'ACCEPTED' => 'Approved',
            'REVISED' => 'Revised',
            'DECLINED' => 'Declined',
            'EXPIRED' => 'Expired',
            _ => 'Sent',
          },
        ),
    ]);
  }

  /// Backend status + booking times -> the stage the pro screens use.
  ProStage _stageOf(Map<String, dynamic> job) {
    final s = job['status'];
    final b = job['booking'] as Map?;
    if (s == 'IN_PROGRESS') return ProStage.working;
    if (s == 'COMPLETION_REQUESTED' || s == 'COMPLETED' || s == 'CLOSED') return ProStage.completed;
    if (b == null || b['arrived_at'] == null) return ProStage.enRoute;
    return workQuotes.isEmpty ? ProStage.arrived : ProStage.quoteSent;
  }

  Future<void> refreshCurrent() async {
    if (currentJobId.isNotEmpty) await loadJob(currentJobId);
  }

  /// Opens the active job if there is one; returns false when none.
  Future<bool> loadActive() async {
    if (activeRequestId.value.isEmpty) await loadJobs();
    if (activeRequestId.value.isEmpty) return false;
    await loadJob(activeRequestId.value);
    return true;
  }

  Future<void> loadEarnings() async {
    final data = await _api.get('/pro/earnings') as Map<String, dynamic>;
    balance.value = (data['available_balance'] ?? 0) as int;
    minPayout.value = (data['min_payout_amount'] ?? 1000) as int;
    final payouts = List<Map<String, dynamic>>.from(data['payouts'] as List? ?? const []);
    lastPayout.value = payouts.firstOrNull;
    payoutPending.value = payouts.any((p) => p['status'] == 'REQUESTED');
    txns.assignAll([for (final p in data['transactions'] as List) toTxn(p as Map<String, dynamic>)]);
  }

  static EarningTxn toTxn(Map<String, dynamic> p) {
    final status = switch (p['status']) {
      'CASH_CONFIRMED' || 'PAID' => 'Settled',
      'CASH_DUE' => 'Cash due',
      'INITIATED' => 'Paying online',
      'REFUNDED' || 'PARTIALLY_REFUNDED' => 'Refunded',
      _ => 'Pending',
    };
    return EarningTxn(
      id: p['id'] as String,
      jobId: (p['job_id'] ?? '') as String,
      code: (p['code'] ?? '') as String,
      jobTitle: (p['job_title'] ?? 'Job') as String,
      when: when(p['created_at']).split(',').first,
      method: p['method'] == 'CASH' ? 'Cash' : 'Online',
      customerPaid: (p['amount'] ?? 0) as int,
      fee: (p['platform_fee'] ?? 0) as int,
      status: status,
    );
  }

  Future<EarningTxn> loadTxn(String id) async {
    final data = await _api.get('/pro/transactions/$id') as Map<String, dynamic>;
    return toTxn(data);
  }

  Future<void> loadReviews() async {
    final data = await _api.get('/pro/reviews') as Map<String, dynamic>;
    rating.value = ((data['rating'] ?? 0) as num).toDouble();
    ratingCount.value = (data['count'] ?? 0) as int;
    reviews.assignAll([for (final r in data['items'] as List) _toReview(r as Map<String, dynamic>)]);
  }

  ProReview _toReview(Map<String, dynamic> r) => ProReview(
        id: r['id'] as String,
        name: (r['customer_name'] ?? 'Customer') as String,
        stars: (r['rating'] ?? 0) as int,
        text: ((r['text'] ?? '') as String).isEmpty ? (r['job_title'] ?? '') as String : r['text'] as String,
        reply: r['reply_text'] as String?,
        jobTitle: (r['job_title'] ?? '') as String,
      );

  Future<void> loadNotices() async {
    final data = await _api.get('/notifications') as Map;
    noticeData.clear();
    notices.assignAll([
      for (final n in data['items'] as List) _toNotice(n as Map<String, dynamic>),
    ]);
  }

  AppNotice _toNotice(Map<String, dynamic> n) {
    final kind = (n['kind'] ?? 'system') as String;
    final group = switch (kind) {
      'payment' || 'payout' => 'payments',
      'job' || 'quote' || 'lead' || 'review' || 'dispute' || 'chat' => 'jobs',
      _ => 'system',
    };
    final (IconData icon, Tone tone) = switch (kind) {
      'payment' || 'payout' => (Icons.account_balance_wallet_outlined, Tone.green),
      'dispute' => (Icons.gavel_rounded, Tone.red),
      'review' => (Icons.star_border_rounded, Tone.orange),
      'verification' => (Icons.verified_user_outlined, Tone.teal),
      _ => (Icons.notifications_none_rounded, Tone.blue),
    };
    final notice = AppNotice(
      title: (n['title'] ?? '') as String,
      body: (n['body'] ?? '') as String,
      time: when(n['created_at']),
      icon: icon,
      tone: tone,
      unread: n['read'] != true,
      kind: group,
      route: kind == 'dispute' ? AppRoutes.pDispute : null,
    );
    noticeData[notice] = n;
    return notice;
  }

  Future<void> readNotice(AppNotice n) async {
    final id = noticeData[n]?['id'];
    n.unread = false;
    notices.refresh();
    if (id != null) await _api.post('/notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await _api.post('/notifications/all/read');
    for (final n in notices) {
      n.unread = false;
    }
    notices.refresh();
  }

  // ---------- live updates ----------

  void _onLive(Map<String, dynamic> e) {
    if (!_isPro || !_api.hasToken) return;
    final type = e['type'];
    final jobId = e['job_id'];
    switch (type) {
      case 'job.updated':
        _quiet(loadDashboard);
        _quiet(loadJobs);
        if (jobId != null && jobId == currentJobId) _quiet(refreshCurrent);
      case 'notification.new':
        _quiet(loadNotices);
        _quiet(loadLeads);
      case 'lead.closed':
        _quiet(loadLeads);
      case 'payout.updated':
        _quiet(loadEarnings);
      case 'payment.updated':
        _quiet(loadEarnings);
        _quiet(loadJobs);
        if (jobId != null && jobId == currentJobId) _quiet(refreshCurrent);
      case 'verification.updated':
      case 'account.updated':
        _quiet(loadStatus);
        _quiet(loadMe);
    }
  }

  /// Background refresh: errors are ignored, the next event tries again.
  Future<void> _quiet(Future<void> Function() call) async {
    try {
      await call();
    } catch (_) {}
  }

  // ---------- application ----------

  /// CNIC number and date of birth, the team checks them with the CNIC photo.
  Future<void> saveIdentity(String cnicNumber, DateTime born) => updateMe({
        'cnic_number': cnicNumber,
        'date_of_birth': born.toIso8601String().substring(0, 10),
      });

  /// Uploads a photo and saves it as a verification document.
  Future<void> uploadDocument(String type, String path) async {
    final stored = await _api.upload(File(path), purpose: 'document', contentType: ApiClient.contentTypeFor(path));
    await _api.post('/pro/documents', {'document_type': type, 'path': stored});
  }

  String? categoryId(String name) => catalogue.firstWhereOrNull((c) => c['name'] == name)?['id'] as String?;

  List<Map<String, dynamic>> _areaBody() => [
        for (final a in areas)
          {
            'city': city.value.isEmpty ? 'Sahiwal' : city.value,
            'area_name': a,
            'latitude': zones.firstWhereOrNull((z) => z['name'] == a)?['latitude'],
            'longitude': zones.firstWhereOrNull((z) => z['name'] == a)?['longitude'],
            'radius_km': radiusKm.value,
          },
      ];

  Map<String, dynamic> get _hoursBody => {
        'weekdays': weekdays.value,
        'weekday_hours': weekdayHours.value,
        'saturday': saturday.value,
        'sunday': weekend.value,
        'travel_mode': travelMode.value,
        'time_off': [for (final t in timeOff) {'title': t.title, 'dates': t.dates}],
      };

  /// Everything from the last steps that belongs to the profile (P-07).
  Future<void> saveSetup({required String method, required String title, required String account}) => updateMe({
        'payout_method': {'method': method, 'title': title, 'account': account},
        'working_hours': _hoursBody,
        'asked_visit_fee': visitFee.value,
        'hourly_rate': hourlyRate.value,
        'sub_skills': skills.toList(),
        'equipment': equipment.toList(),
      });

  /// POST /pro/application. With submit the application goes to the admin team.
  Future<void> saveApplication({bool submit = false}) async {
    await loadCatalogue();
    final ids = categories.map(categoryId).whereType<String>().toList();
    final data = await _api.post('/pro/application', {
      'public_name': name.value,
      'bio': bio.value,
      'experience_years': years.value,
      'city': city.value.isEmpty ? 'Sahiwal' : city.value,
      'vehicle': travelMode.value,
      'category_ids': ids,
      'areas': _areaBody(),
      'submit': submit,
    }) as Map<String, dynamic>;
    _applyStatus(data['verification_status'] as String?, data['review_reason'] as String?);
  }

  Future<void> submitApplication() async {
    final data = await _api.post('/pro/application/submit') as Map;
    _applyStatus(data['verification_status'] as String?, null);
  }

  // ---------- profile and settings ----------

  Future<void> updateMe(Map<String, dynamic> changes) async {
    final data = await _api.patch('/pro/me', changes) as Map<String, dynamic>;
    // PATCH returns the profile without documents and portfolio, keep those.
    _applyMe({...?me.value, ...data});
  }

  Future<void> saveWorkingHours() => updateMe({'working_hours': _hoursBody});

  /// The server checks the code we sent to the pro's own number first.
  Future<void> savePayout({required String method, required String title, required String account, required String code}) => updateMe({
        'payout_method': {'method': method, 'title': title, 'account': account},
        'code': code,
      });

  Future<void> sendCode() => _api.post('/me/code');

  /// PATCH /pro/me {is_online}. The server says 403 until the pro is approved.
  Future<void> setOnline(bool value) async {
    await updateMe({'is_online': value});
    if (online.value) {
      _startLocation();
    } else {
      _stopLocation();
    }
  }

  Future<void> saveSkills() async {
    final picked = skills.toList();
    await loadCatalogue();
    final ids = categories.map(categoryId).whereType<String>().toList();
    final data = await _api.put('/pro/me/skills', {'category_ids': ids}) as Map<String, dynamic>;
    _applyMe({...?me.value, ...data});
    await updateMe({'sub_skills': picked});
  }

  Future<void> saveAreas() async {
    await loadCatalogue();
    final data = await _api.put('/pro/me/areas', {'areas': _areaBody()}) as Map<String, dynamic>;
    _applyMe({...?me.value, ...data});
  }

  Future<void> addPortfolio(String path) async {
    final stored = await _api.upload(File(path), purpose: 'portfolio', contentType: ApiClient.contentTypeFor(path));
    final p = await _api.post('/pro/me/portfolio', {'path': stored}) as Map;
    portfolioItems.add(PortfolioPhoto(p['id'] as String, (p['url'] ?? '') as String));
    portfolio.add(path); // show the local file straight away
  }

  Future<void> removePortfolio(int i) async {
    await _api.delete('/pro/me/portfolio/${portfolioItems[i].id}');
    portfolioItems.removeAt(i);
    portfolio.removeAt(i);
  }

  // Location while online (every 30 s)

  void _startLocation() {
    if (_locationTimer != null) return;
    _sendLocation();
    _locationTimer = Timer.periodic(const Duration(seconds: 30), (_) => _sendLocation());
  }

  void _stopLocation() {
    _locationTimer?.cancel();
    _locationTimer = null;
  }

  Future<void> _sendLocation() async {
    if (!online.value || !_api.hasToken) return _stopLocation();
    final pos = await DeviceService.currentPosition();
    if (pos == null) {
      // No permission or GPS off: stop so the toast does not repeat every 30 s.
      _stopLocation();
      return;
    }
    await _quiet(() => _api.post('/pro/location', {'latitude': pos.latitude, 'longitude': pos.longitude}));
  }

  void stopAll() => _stopLocation();

  // ---------- leads ----------

  Future<void> acceptRequest(JobRequest r) async {
    final data = await _api.post('/pro/leads/${r.id}/accept', null, {'Idempotency-Key': 'accept-${r.id}'}) as Map<String, dynamic>;
    requests.remove(r);
    _setCurrent(data);
    activeRequestId.value = data['id'] as String;
    await _quiet(loadJobs);
    await _quiet(loadDashboard);
  }

  Future<void> declineRequest(JobRequest r, String reason) async {
    await _api.post('/pro/leads/${r.id}/decline', {'reason': reason});
    requests.remove(r);
  }

  Future<void> refreshRequests() => loadLeads();

  // ---------- current job ----------

  Future<void> _jobAction(String action, [Object? body]) async {
    final data = await _api.post('/pro/jobs/$currentJobId/$action', body) as Map<String, dynamic>;
    _setCurrent(data);
    await _quiet(loadJobs);
  }

  Future<void> depart() async {
    if (booking?['departed_at'] != null || !actions.contains('depart')) return;
    await _jobAction('depart');
  }

  Future<void> arrive({String? code}) => _jobAction('arrive', {'code': code});

  /// Nobody opened the door. Saved on the job and the customer is told.
  Future<void> recordAttempt(String note) => _jobAction('access-attempt', {'reason': note});

  List<Map> get accessAttempts => [
        for (final e in (current.value?['events'] as List? ?? const []))
          if (e['event_type'] == 'access_attempt') e as Map,
      ];

  Future<void> sendQuote({String? note}) async {
    await _api.post('/pro/jobs/$currentJobId/quotes', {
      'items': [for (final l in quoteLines) l.toJson()],
      'scope': diagnosis,
      'note': note,
      'include_visit_fee': true,
    });
    await refreshCurrent();
  }

  /// Change order: a new quote version with the extra work added.
  Future<void> sendChangeOrder(String work, int amount) async {
    final last = approvedQuote ?? workQuotes.firstOrNull;
    final items = [
      for (final i in (last?['items'] as List? ?? const []))
        if (i['kind'] != null) {'label': i['label'], 'amount': i['amount'], 'kind': i['kind']},
      {'label': work, 'amount': amount, 'kind': 'labour'},
    ];
    await _api.post('/pro/jobs/$currentJobId/quotes', {
      'items': items,
      'scope': last?['scope'] ?? '',
      'note': 'Change order: $work',
      'include_visit_fee': true,
    });
    changeOrderSent.value = true;
    await refreshCurrent();
  }

  Future<void> startWork() => _jobAction('start');

  /// Uploads the evidence photos and asks the customer to confirm.
  Future<void> requestCompletion() async {
    final media = <Map<String, dynamic>>[];
    for (final path in evidence) {
      if (path.startsWith('assets/') || path.startsWith('http')) continue;
      final stored = await _api.upload(File(path), purpose: 'completion', contentType: ApiClient.contentTypeFor(path));
      media.add({'path': stored, 'media_type': 'photo'});
    }
    await _jobAction('request-completion', {'note': workNote, 'media': media});
  }

  /// POST /payments/{id}/confirm-cash once the customer paid in cash.
  Future<void> confirmCash(String paymentId) async {
    await _api.post('/payments/$paymentId/confirm-cash');
    await _quiet(refreshCurrent);
    await _quiet(loadEarnings);
    await _quiet(loadJobs);
  }

  Future<void> cancelActiveJob(String reason) async {
    await _api.post('/jobs/$currentJobId/cancel', {'reason': reason});
    current.value = null;
    stage.value = ProStage.enRoute;
    activeRequestId.value = '';
    await _quiet(loadJobs);
  }

  // ---------- money and reviews ----------

  Future<void> requestPayout() async {
    await _api.post('/pro/payouts', {'amount': balance.value});
    await loadEarnings();
  }

  /// POST /pro/payouts/{id}/cancel while staff have not picked it up (P-34).
  Future<void> cancelPayout() async {
    final id = lastPayout.value?['id'];
    if (id == null) return;
    await _api.post('/pro/payouts/$id/cancel');
    await loadEarnings();
  }

  Future<void> replyReview(ProReview r, String text) async {
    await _api.post('/pro/reviews/${r.id}/reply', {'text': text});
    r.reply = text;
    reviews.refresh();
  }

  Future<void> reportReview(ProReview r, String reason) => _api.post('/pro/reviews/${r.id}/report', {'reason': reason});

  /// The dispute on a job: GET /pro/jobs/{id} gives its id, then GET /disputes/{id}.
  Future<Map<String, dynamic>?> loadDispute(String jobId) async {
    final job = await _api.get('/pro/jobs/$jobId') as Map<String, dynamic>;
    final id = job['dispute']?['id'];
    if (id == null) return null;
    return await _api.get('/disputes/$id') as Map<String, dynamic>;
  }

  /// POST /disputes/{id}/notes with the pro's side and photos.
  Future<void> answerDispute(String disputeId, String text, List<String> photos) async {
    final media = <Map<String, dynamic>>[];
    for (final path in photos) {
      if (path.startsWith('assets/') || path.startsWith('http')) continue;
      final stored = await _api.upload(File(path), purpose: 'dispute', contentType: ApiClient.contentTypeFor(path));
      media.add({'path': stored, 'media_type': 'photo'});
    }
    await _api.post('/disputes/$disputeId/notes', {'body': text, 'media': media});
  }

  /// Support ticket, used for safety reports and replies to the verification team.
  Future<void> sendTicket(String topic, String subject, String body, {String? jobId}) =>
      _api.post('/support/tickets', {'topic': topic, 'subject': subject, 'body': body, if (jobId != null && jobId.isNotEmpty) 'job_id': jobId});

  /// Clears everything on sign out.
  void clear() {
    _stopLocation();
    current.value = null;
    me.value = null;
    dash.value = null;
    requests.clear();
    jobs.clear();
    txns.clear();
    reviews.clear();
    notices.clear();
    threads.clear();
    activeRequestId.value = '';
  }
}
