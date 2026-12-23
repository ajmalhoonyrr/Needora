import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/material.dart';
import '../config/app_colors.dart';
import '../config/app_routes.dart';
import '../config/utils.dart';
import '../mvvm/model/models.dart';
import '../services/api_client.dart';
import '../services/live_service.dart';
import 'session_repository.dart';

/// Customer data from the FastAPI backend. Lists are `.obs` so screens rebuild
/// when a request finishes or a live event refreshes them.
class CustomerRepository {
  CustomerRepository() {
    if (Get.isRegistered<LiveService>()) Get.find<LiveService>().events.listen(_onLive);
  }

  ApiClient get _api => Get.find<ApiClient>();

  // Icon and colour per category slug, the backend only sends the names.
  static const _looks = <String, (IconData, Tone)>{
    'electrical': (Icons.bolt_outlined, Tone.orange),
    'plumbing': (Icons.water_drop_outlined, Tone.blue),
    'ac': (Icons.ac_unit_rounded, Tone.teal),
    'cleaning': (Icons.auto_awesome_outlined, Tone.green),
    'appliances': (Icons.build_outlined, Tone.blue),
    'painting': (Icons.format_paint_outlined, Tone.orange),
    'sofa': (Icons.weekend_outlined, Tone.teal),
    'solar_wash': (Icons.wb_sunny_outlined, Tone.orange),
    'carpentry': (Icons.handyman_outlined, Tone.orange),
    'solar': (Icons.solar_power_outlined, Tone.green),
    'cctv': (Icons.videocam_outlined, Tone.blue),
    'pumps': (Icons.water_outlined, Tone.teal),
    'geyser': (Icons.local_fire_department_outlined, Tone.red),
    'generator': (Icons.electrical_services_outlined, Tone.navy),
    'seepage': (Icons.roofing_outlined, Tone.blue),
    'pest': (Icons.bug_report_outlined, Tone.red),
  };
  static const _fixedPrice = {'cleaning', 'sofa', 'solar_wash'};
  static const _projects = {'painting', 'carpentry', 'cctv', 'seepage'};

  final categories = <ServiceCategory>[].obs;

  /// Every professional we have seen (matches and assigned pros), by id.
  final pros = <Professional>[].obs;

  /// Matches for the job in [draft] (C-16).
  final matches = <Professional>[].obs;

  final jobs = <CustomerJob>[].obs;
  final addresses = <Address>[].obs;
  final notices = <AppNotice>[].obs;
  final payments = <PaymentRecord>[].obs;
  final tickets = <SupportTicket>[].obs;
  final savedProIds = <String>{}.obs;
  final waitlist = <String>{}.obs;

  final loading = false.obs;
  final loaded = false.obs;

  /// Home strip numbers from GET /public/stats (null until loaded).
  final stats = Rxn<Map<String, dynamic>>();

  // Notification preferences (C-46), saved in notification_prefs on PATCH /me
  final jobUpdates = true.obs;
  final quoteUpdates = true.obs;
  final offers = false.obs;
  final smsBackup = true.obs;

  /// The request being reported right now (C-09 to C-15).
  RequestDraft draft = RequestDraft();

  /// Job the tracking / quote / payment screens are showing.
  final currentJobId = ''.obs;

  // Lookups

  ServiceCategory category(String id) {
    return categories.firstWhereOrNull((c) => c.id == id || c.apiId == id) ??
        ServiceCategory(id: id, name: 'Service', icon: Icons.build_outlined, tone: Tone.blue);
  }

  ServiceCategory categoryByName(String name) {
    return categories.firstWhereOrNull((c) => c.name.toLowerCase() == name.toLowerCase()) ??
        categories.firstWhereOrNull((c) => c.name.toLowerCase().startsWith(name.toLowerCase())) ??
        category(name.toLowerCase());
  }

  Professional pro(String? id) {
    return pros.firstWhereOrNull((p) => p.id == id) ??
        Professional(id: id ?? '', name: 'Professional', trade: '', rating: 0, reviews: 0, jobs: 0, years: 0);
  }

  CustomerJob job(String? id) {
    return jobs.firstWhereOrNull((j) => j.id == id) ??
        CustomerJob(id: id ?? '', title: 'Job', categoryId: '', when: '', status: JobStatus.requested);
  }

  CustomerJob get currentJob => job(currentJobId.value);

  Address? get defaultAddressOrNull => addresses.firstWhereOrNull((a) => a.isDefault) ?? addresses.firstOrNull;

  Address get defaultAddress => defaultAddressOrNull ?? Address(id: '', label: 'Home', line: 'No address yet', area: '');

  List<CustomerJob> get activeJobs => jobs.where((j) => j.isActive).toList();

  int get unreadCount => notices.where((n) => n.unread).length;

  // Loading

  /// Everything the customer tabs show. Called after sign in and on pull to refresh.
  Future<void> loadAll() async {
    loading.value = true;
    try {
      await loadCategories();
      await Future.wait([loadAddresses(), loadJobs(), loadNotifications(), loadPayments(), loadTickets()]);
      _quiet(loadStats());
      _quiet(loadSaved());
      _loadPrefs();
      loaded.value = true;
    } finally {
      loading.value = false;
    }
  }

  void clear() {
    jobs.clear();
    addresses.clear();
    notices.clear();
    payments.clear();
    tickets.clear();
    matches.clear();
    pros.clear();
    savedProIds.clear();
    loaded.value = false;
    draft = RequestDraft();
    forgetDraft();
    currentJobId.value = '';
  }

  Future<void> loadStats() async {
    stats.value = Map<String, dynamic>.from(await _api.get('/public/stats') as Map);
  }

  Future<void> loadCategories() async {
    final res = await _api.get('/categories') as Map;
    categories.assignAll([for (final c in res['items'] as List) _categoryFrom(c as Map)]);
  }

  ServiceCategory _categoryFrom(Map c) {
    final slug = c['slug'] as String;
    final look = _looks[slug] ?? (Icons.build_outlined, Tone.blue);
    return ServiceCategory(
      id: slug,
      apiId: c['id'] as String,
      name: c['name'] as String,
      icon: look.$1,
      tone: look.$2,
      visitFee: (c['visit_fee'] as num?)?.toInt() ?? 0,
      description: (c['description'] as String?) ?? '',
      available: c['is_active'] != false,
      directBooking: _fixedPrice.contains(slug),
      project: _projects.contains(slug),
    );
  }

  /// GET /jobs. Active jobs are then loaded one by one because the list
  /// does not say if a quote is waiting or the pro is on the way.
  Future<void> loadJobs() async {
    final res = await _api.get('/jobs', query: {'limit': 100}) as Map;
    final list = [for (final j in res['items'] as List) _jobFrom(j as Map)];
    // the list has no payment or photos, so a job that was opened already stays
    final opened = {for (final j in jobs.where((j) => j.detailed)) j.id: j};
    jobs.assignAll([
      for (final j in list) opened[j.id]?.apiStatus == j.apiStatus ? opened[j.id]! : j,
    ]);
    await Future.wait([for (final j in list.where((j) => j.isActive)) loadJob(j.id)]);
  }

  /// GET /jobs/{id} and put the fresh copy into [jobs].
  Future<CustomerJob> loadJob(String id) async {
    final res = await _api.get('/jobs/$id') as Map;
    return _keepJob(res);
  }

  CustomerJob _keepJob(Map data) {
    final fresh = _jobFrom(data)..detailed = true;
    final i = jobs.indexWhere((j) => j.id == fresh.id);
    if (i == -1) {
      jobs.insert(0, fresh);
    } else {
      jobs[i] = fresh;
    }
    return fresh;
  }

  Future<void> loadWaitlist() async {
    final res = await _api.get('/me/waitlist') as Map;
    waitlist.assignAll([for (final slug in res['items'] as List) '$slug']);
  }

  /// Saved on the server so the team sees where the demand is.
  Future<void> joinWaitlist(String slug) async {
    await _api.post('/me/waitlist', {'category_slug': slug});
    waitlist.add(slug);
  }

  // Request flow

  void startDraft() => draft = RequestDraft();

  static const _draftKey = 'request_draft';

  /// "Save as draft" on C-14, stays on this phone until it is sent.
  Future<void> saveDraft() async =>
      (await SharedPreferences.getInstance()).setString(_draftKey, jsonEncode(draft.toJson()));

  Future<void> forgetDraft() async => (await SharedPreferences.getInstance()).remove(_draftKey);

  Future<RequestDraft?> savedDraft() async {
    final text = (await SharedPreferences.getInstance()).getString(_draftKey);
    if (text == null) return null;
    final saved = RequestDraft.fromJson(jsonDecode(text) as Map<String, dynamic>);
    // the phone may have cleaned up old camera files
    saved.photos.removeWhere((p) => !File(p).existsSync());
    saved.voiceNotes.removeWhere((p) => !File(p).existsSync());
    if (saved.video != null && !File(saved.video!).existsSync()) saved.video = null;
    return saved;
  }

  /// POST /ai/intake: danger check, service guess and follow-up questions.
  /// If AI is off, over its daily limit or offline the customer simply picks
  /// the service himself.
  Future<void> runIntake() async {
    draft
      ..aiResultId = null
      ..aiGuesses = []
      ..questions = []
      ..questionsFor = null
      ..emergency = false
      ..safetyMessage = '';
    try {
      final res = await _api.post('/ai/intake', {
        'description': draft.description,
        if (draft.categoryId != null) 'category_slug': draft.categoryId,
      }) as Map;
      draft.emergency = res['status'] == 'EMERGENCY';
      draft.safetyMessage = (res['message'] as String?) ?? '';
      draft.aiResultId = res['assessment_id'] as String?;
      draft.aiGuesses = [for (final c in (res['candidates'] as List? ?? const [])) '${c['slug']}'];
      draft.questionsFor = draft.categoryId ?? res['suggested_slug'] as String?;
      if (draft.questionsFor != null) draft.questions = AiQuestion.listFrom(res['questions']);
      if (res['urgency'] == 'URGENT') draft.urgent = true;
    } on ApiException {
      // manual selection
    }
  }

  /// The fixed questions of a service, when the customer picked another one.
  Future<void> loadQuestions(String slug) async {
    try {
      final res = await _api.get('/ai/questions/$slug') as Map;
      draft.questions = AiQuestion.listFrom(res['questions']);
    } on ApiException {
      draft.questions = [];
    }
    draft.questionsFor = slug;
  }

  /// Uploads the photos, video and voice notes, then POST /jobs.
  Future<CustomerJob> createJob({
    required String categoryId,
    required String title,
    String description = '',
    DateTime? when,
    bool urgent = false,
    bool emergency = false,
    Map<String, String> answers = const {},
    List<String> photos = const [],
    List<String> voiceNotes = const [],
    String? video,
    String language = 'English',
    String? aiResultId,
  }) async {
    final address = defaultAddressOrNull;
    if (address == null) {
      throw const ApiException(0, 'NO_ADDRESS', 'Add your address first in My addresses.');
    }
    final media = <Map<String, dynamic>>[];
    for (final p in photos) {
      media.add(await _uploadMedia(p, 'job', 'photo'));
    }
    if (video != null) media.add(await _uploadMedia(video, 'job', 'video'));
    for (final v in voiceNotes) {
      media.add(await _uploadMedia(v, 'job', 'voice'));
    }
    final res = await _api.post('/jobs', {
      'category_id': category(categoryId).apiId,
      'title': title,
      'description': description,
      'answers': answers,
      'urgency': emergency ? 'EMERGENCY' : (urgent ? 'URGENT' : 'NORMAL'),
      'language': language.toLowerCase().startsWith('ur') ? 'ur' : 'en',
      'address_id': address.id,
      if (when != null) 'preferred_from': when.toUtc().toIso8601String(),
      'media': media,
      'customer_confirmed_category': true,
      if (aiResultId != null) 'ai_assessment_id': aiResultId,
    }) as Map;
    final job = _keepJob(res);
    currentJobId.value = job.id;
    return job;
  }

  Future<Map<String, dynamic>> _uploadMedia(String path, String purpose, String type) async {
    final stored = await _api.upload(File(path), purpose: purpose, contentType: ApiClient.contentTypeFor(path));
    return {'path': stored, 'media_type': type};
  }

  /// GET /jobs/{id}/matches into [matches].
  Future<void> loadMatches(String jobId) async {
    final res = await _api.get('/jobs/$jobId/matches') as Map;
    final trade = job(jobId).categoryId.isEmpty ? '' : category(job(jobId).categoryId).name;
    matches.assignAll([for (final p in res['items'] as List) _keepPro(p as Map, trade)]);
  }

  /// GET /professionals/{id}/public, the latest published reviews.
  Future<List<PublicReview>> loadReviews(String proId) async {
    final res = await _api.get('/professionals/$proId/public') as Map;
    return [
      for (final r in (res['reviews'] as List? ?? const []))
        PublicReview(
          (r['customer_name'] as String?) ?? 'Customer',
          (r['rating'] as num).toInt(),
          (r['text'] as String?) ?? '',
          _time(r['created_at']) == null ? '' : Fmt.shortDate(_time(r['created_at'])!),
        ),
    ];
  }

  /// POST /jobs/{id}/request-pro, the pro then sees it in his leads.
  Future<void> requestPro(String jobId, String proId) async {
    await _api.post('/jobs/$jobId/request-pro', {'professional_id': proId});
    final j = job(jobId);
    j.proId = proId;
    jobs.refresh();
    currentJobId.value = jobId;
    await loadJob(jobId);
  }

  Future<void> cancelJob(CustomerJob job, [String reason = '']) async {
    _keepJob(await _api.post('/jobs/${job.id}/cancel', {'reason': reason}) as Map);
  }

  Future<void> approveQuote(CustomerJob job) async {
    if (job.quoteId == null) throw const ApiException(0, 'NO_QUOTE', 'There is no quote waiting for approval.');
    _keepJob(await _api.post('/quotes/${job.quoteId}/accept') as Map);
  }

  /// Declining with a reason asks the pro to send a revised quote (C-41).
  Future<void> declineQuote(CustomerJob job, String reason) async {
    if (job.quoteId == null) throw const ApiException(0, 'NO_QUOTE', 'There is no quote waiting for approval.');
    _keepJob(await _api.post('/quotes/${job.quoteId}/decline', {'reason': reason}) as Map);
  }

  Future<void> confirmCompletion(CustomerJob job) async {
    _keepJob(await _api.post('/jobs/${job.id}/completion/confirm') as Map);
  }

  Future<void> rejectCompletion(CustomerJob job, String reason) async {
    _keepJob(await _api.post('/jobs/${job.id}/completion/reject', {'reason': reason}) as Map);
  }

  /// Moves the visit, allowed until the pro is on his way.
  Future<void> reschedule(CustomerJob job, DateTime when) async {
    _keepJob(await _api.post('/jobs/${job.id}/reschedule', {'preferred_from': when.toUtc().toIso8601String()}) as Map);
  }

  /// Customer says "I paid cash". The job closes when the pro confirms too.
  Future<PaymentRecord> payCash(CustomerJob job) async {
    var paymentId = job.paymentId;
    if (paymentId == null) {
      paymentId = (await loadJob(job.id)).paymentId;
      if (paymentId == null) throw const ApiException(0, 'NO_PAYMENT', 'The payment is created after you confirm the work.');
    }
    final res = await _api.post('/payments/$paymentId/confirm-cash') as Map;
    final record = _paymentFrom(res);
    payments.removeWhere((p) => p.id == record.id);
    payments.insert(0, record);
    await loadJob(job.id);
    return record;
  }

  // Online payment

  final onlinePayment = false.obs;

  /// The server uses the practice checkout, no real money moves.
  final testPayment = false.obs;

  Future<void> loadPaymentOptions() async {
    try {
      final res = await _api.get('/payments/options') as Map;
      onlinePayment.value = res['online'] == true;
      testPayment.value = res['test_mode'] == true;
    } on ApiException {
      onlinePayment.value = false;
    }
  }

  /// POST /payments/checkout. Returns the page the customer pays on.
  Future<String> startCheckout(CustomerJob job, String channel) async {
    final paymentId = job.paymentId ?? (job.id.isEmpty ? null : (await loadJob(job.id)).paymentId);
    if (paymentId == null) throw const ApiException(0, 'NO_PAYMENT', 'The payment is created after you confirm the work.');
    final res = await _api.post('/payments/checkout', {'payment_id': paymentId, 'channel': channel}) as Map;
    return (res['checkout'] as Map)['url'] as String;
  }

  /// GET /payments/{id}/checkout. The server decides if it is paid, not the app.
  /// Returns the state of the last try (OPEN, PAID, FAILED...) and the receipt.
  Future<(String, PaymentRecord)> checkoutState(CustomerJob job) async {
    final res = await _api.get('/payments/${job.paymentId}/checkout') as Map;
    final record = _paymentFrom(res['payment'] as Map);
    if (record.settled) {
      payments.removeWhere((p) => p.id == record.id);
      payments.insert(0, record);
      await loadJob(job.id);
    }
    return (((res['checkout'] as Map?)?['status'] as String?) ?? '', record);
  }

  static String payMethodName(Object? method) => switch (method) {
        'CASH' => 'Cash',
        'CARD' => 'Card',
        'JAZZCASH' => 'JazzCash',
        'EASYPAISA' => 'Easypaisa',
        _ => 'Online',
      };

  Future<void> rateJob(CustomerJob job, int stars, {String text = '', List<String> tags = const []}) async {
    await _api.post('/jobs/${job.id}/reviews', {'rating': stars, 'text': text, 'tags': tags});
    job.rating = stars.toDouble();
    jobs.refresh();
  }

  /// POST /jobs/{id}/disputes with the evidence photos. Returns the dispute code.
  Future<String> openDispute(String jobId, {required String reason, String details = '', List<String> photos = const []}) async {
    final media = [for (final p in photos) await _uploadMedia(p, 'dispute', 'photo')];
    final res = await _api.post('/jobs/$jobId/disputes', {'reason': reason, 'details': details, 'media': media}) as Map;
    await loadJob(jobId);
    return (res['code'] as String?) ?? '';
  }

  // Chat (the same endpoints serve the pro app)

  Future<List<ChatMessage>> loadMessages(String jobId, String myUserId) async {
    final res = await _api.get('/jobs/$jobId/messages') as Map;
    return [for (final m in res['items'] as List) _messageFrom(m as Map, myUserId)];
  }

  Future<ChatMessage> sendMessage(String jobId, String myUserId, String text, {String? imagePath}) async {
    Map<String, dynamic>? media;
    if (imagePath != null) media = await _uploadMedia(imagePath, 'chat', 'photo');
    final res = await _api.post('/jobs/$jobId/messages', {'body': text, 'media': media}) as Map;
    return _messageFrom(res, myUserId);
  }

  ChatMessage _messageFrom(Map m, String myUserId) {
    final media = m['media'] as Map?;
    final at = _time(m['created_at']);
    return ChatMessage(
      id: m['id'] as String?,
      text: (m['body'] as String?) ?? '',
      mine: m['sender_id'] == myUserId,
      time: at == null ? '' : Fmt.time(at),
      image: media?['url'] as String?,
    );
  }

  // Notifications

  Future<void> loadNotifications() async {
    final res = await _api.get('/notifications', query: {'limit': 50}) as Map;
    notices.assignAll([for (final n in res['items'] as List) _noticeFrom(n as Map)]);
  }

  Future<void> markRead(AppNotice notice) async {
    if (!notice.unread || notice.id == null) return;
    notice.unread = false;
    notices.refresh();
    await _api.post('/notifications/${notice.id}/read');
  }

  Future<void> markAllRead() async {
    for (final n in notices) {
      n.unread = false;
    }
    notices.refresh();
    await _api.post('/notifications/all/read');
  }

  AppNotice _noticeFrom(Map n) {
    final kind = n['kind'] as String? ?? 'system';
    final data = (n['data'] as Map?) ?? const {};
    final (icon, tone, route) = switch (kind) {
      'job' => (Icons.check_rounded, Tone.green, AppRoutes.cTracking),
      'quote' => (Icons.account_balance_wallet_outlined, Tone.blue, AppRoutes.cQuote),
      'payment' => (Icons.receipt_long_outlined, Tone.green, AppRoutes.cPayments),
      'chat' => (Icons.chat_bubble_outline_rounded, Tone.blue, AppRoutes.chat),
      'support' => (Icons.support_agent_rounded, Tone.teal, AppRoutes.cTicket),
      'dispute' => (Icons.gavel_rounded, Tone.red, AppRoutes.cJobRecord),
      _ => (Icons.verified_user_outlined, Tone.teal, null),
    };
    return AppNotice(
      id: n['id'] as String?,
      title: (n['title'] as String?) ?? '',
      body: (n['body'] as String?) ?? '',
      time: _ago(_time(n['created_at'])),
      icon: icon,
      tone: tone,
      unread: n['read'] != true,
      kind: kind == 'payment' ? 'payments' : (kind == 'job' || kind == 'quote' ? 'jobs' : 'system'),
      route: route,
      jobId: data['job_id'] as String?,
      ticketId: data['ticket_id'] as String?,
    );
  }

  // Addresses

  Future<void> loadAddresses() async {
    final res = await _api.get('/addresses') as Map;
    addresses.assignAll([for (final a in res['items'] as List) _addressFrom(a as Map)]);
  }

  /// POST for a new address (empty id), PATCH for an existing one.
  Future<void> saveAddress(Address address) async {
    final body = {
      'label': address.label,
      'address_text': address.line,
      'area': address.area,
      'city': address.city.isEmpty ? null : address.city,
      'latitude': address.latitude,
      'longitude': address.longitude,
      'is_default': address.isDefault,
    };
    if (address.id.isEmpty) {
      await _api.post('/addresses', body);
    } else {
      await _api.patch('/addresses/${address.id}', body);
    }
    await loadAddresses();
  }

  Future<void> deleteAddress(Address address) async {
    await _api.delete('/addresses/${address.id}');
    await loadAddresses();
  }

  Address _addressFrom(Map a) => Address(
        id: a['id'] as String,
        label: (a['label'] as String?) ?? 'Home',
        line: (a['address_text'] as String?) ?? '',
        area: (a['area'] as String?) ?? '',
        city: (a['city'] as String?) ?? '',
        latitude: (a['latitude'] as num?)?.toDouble(),
        longitude: (a['longitude'] as num?)?.toDouble(),
        isDefault: a['is_default'] == true,
      );

  // Payments

  Future<void> loadPayments() async {
    final res = await _api.get('/payments') as Map;
    payments.assignAll([for (final p in res['items'] as List) _paymentFrom(p as Map)]);
  }

  PaymentRecord _paymentFrom(Map p) {
    final jobId = p['job_id'] as String;
    final j = jobs.firstWhereOrNull((j) => j.id == jobId);
    final at = _time(p['settled_at']) ?? _time(p['created_at']);
    return PaymentRecord(
      id: p['id'] as String,
      receiptNo: (p['code'] as String?) ?? '',
      jobId: jobId,
      title: (p['job_title'] as String?) ?? '',
      date: at == null ? '' : Fmt.date(at),
      method: '${payMethodName(p['method'])}${p['test_mode'] == true ? ' (test)' : ''}',
      amount: (p['amount'] as num?)?.toInt() ?? 0,
      proName: j?.proId == null ? '' : pro(j!.proId).name,
      status: (p['status'] as String?) ?? '',
    );
  }

  // Support

  /// Policy text from the admin portal, null while nobody has published one (version 1).
  Future<String?> publishedPage(String slug) async {
    try {
      final page = await _api.get('/pages/$slug') as Map;
      return (page['version'] as int? ?? 1) > 1 ? page['body'] as String? : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> loadTickets() async {
    final res = await _api.get('/support/tickets') as Map;
    tickets.assignAll([for (final t in res['items'] as List) _ticketFrom(t as Map)]);
  }

  Future<SupportTicket> createTicket({
    required String category,
    required String subject,
    required String description,
    List<String> screenshots = const [],
    String? jobId,
  }) async {
    final media = [for (final p in screenshots) await _uploadMedia(p, 'dispute', 'photo')];
    final res = await _api.post('/support/tickets', {
      'topic': category,
      'subject': subject,
      'body': description,
      'job_id': jobId,
      'media': media,
    }) as Map;
    final ticket = _ticketFrom(res)..description = description;
    tickets.insert(0, ticket);
    return ticket;
  }

  /// GET /support/tickets/{id}, returns the messages of the thread.
  Future<List<Map>> loadTicketMessages(String id) async {
    final res = await _api.get('/support/tickets/$id') as Map;
    _replaceTicket(res);
    return [for (final m in (res['messages'] as List? ?? const [])) m as Map];
  }

  Future<List<Map>> replyTicket(String id, String text) async {
    final res = await _api.post('/support/tickets/$id/messages', {'body': text}) as Map;
    _replaceTicket(res);
    return [for (final m in (res['messages'] as List? ?? const [])) m as Map];
  }

  void _replaceTicket(Map data) {
    final i = tickets.indexWhere((t) => t.id == data['id']);
    if (i == -1) return;
    final fresh = _ticketFrom(data)..description = tickets[i].description;
    tickets[i] = fresh;
  }

  SupportTicket _ticketFrom(Map t) {
    final at = _time(t['created_at']);
    return SupportTicket(
      id: t['id'] as String,
      code: t['code'] as String?,
      category: (t['topic'] as String?) ?? '',
      subject: (t['subject'] as String?) ?? '',
      description: '',
      created: at == null ? '' : _when(at),
      status: _ticketStatus(t['status'] as String?),
    );
  }

  String _ticketStatus(String? s) => switch (s) {
        'OPEN' => 'Open',
        'ANSWERED' => 'Answered',
        'PENDING_USER' || 'WAITING' => 'Waiting for you',
        'RESOLVED' => 'Resolved',
        'CLOSED' => 'Closed',
        _ => 'In review',
      };

  // Profile

  void _loadPrefs() {
    final prefs = (Get.find<SessionRepository>().user.value?['notification_prefs'] as Map?) ?? const {};
    jobUpdates.value = prefs['job_updates'] as bool? ?? true;
    quoteUpdates.value = prefs['quote_updates'] as bool? ?? true;
    offers.value = prefs['offers'] as bool? ?? false;
    smsBackup.value = prefs['sms_backup'] as bool? ?? true;
  }

  Future<void> savePrefs({required bool jobs, required bool quotes, required bool offer, required bool sms}) async {
    await Get.find<SessionRepository>().updateProfile({
      'notification_prefs': {'job_updates': jobs, 'quote_updates': quotes, 'offers': offer, 'sms_backup': sms},
    });
    jobUpdates.value = jobs;
    quoteUpdates.value = quotes;
    offers.value = offer;
    smsBackup.value = sms;
  }

  /// GET /me/export, everything the backend keeps about the customer.
  Future<Map> exportData() async => await _api.get('/me/export') as Map;

  /// GET /me/saved-pros (C-28).
  Future<void> loadSaved() async {
    final res = await _api.get('/me/saved-pros') as Map;
    final list = [for (final p in res['items'] as List) _keepPro(p as Map, '')];
    savedProIds
      ..clear()
      ..addAll(list.map((p) => p.id));
  }

  /// Saves or removes a pro. The list changes at once and goes back if the server says no.
  Future<void> toggleSaved(String proId) async {
    final saving = !savedProIds.contains(proId);
    saving ? savedProIds.add(proId) : savedProIds.remove(proId);
    try {
      if (saving) {
        await _api.post('/me/saved-pros/$proId');
      } else {
        await _api.delete('/me/saved-pros/$proId');
      }
    } catch (_) {
      saving ? savedProIds.remove(proId) : savedProIds.add(proId);
      rethrow;
    }
  }

  // Live updates

  bool get _isCustomer {
    final session = Get.find<SessionRepository>();
    return session.role == AppRole.customer && _api.hasToken;
  }

  void _onLive(Map<String, dynamic> e) {
    if (!_isCustomer) return;
    switch (e['type']) {
      case 'job.updated':
        final id = e['job_id'];
        if (id is String) _quiet(loadJob(id));
      case 'pro.location':
        var changed = false;
        for (final j in jobs.where((j) => j.proId == e['professional_id'] && j.isActive)) {
          j.proLat = (e['lat'] as num?)?.toDouble();
          j.proLng = (e['lng'] as num?)?.toDouble();
          changed = true;
        }
        if (changed) jobs.refresh();
      case 'notification.new':
        _quiet(loadNotifications());
      case 'payment.updated':
        _quiet(loadPayments());
      case 'ticket.updated':
        _quiet(loadTickets());
      case 'catalogue.updated':
        _quiet(loadCategories());
    }
  }

  void _quiet(Future<void> f) => f.catchError((_) {});

  // Mapping helpers

  Professional _keepPro(Map p, String trade) {
    final old = pros.firstWhereOrNull((x) => x.id == p['id']);
    final pro = Professional(
      id: p['id'] as String,
      name: (p['name'] as String?) ?? 'Professional',
      trade: trade.isNotEmpty ? trade : (old?.trade ?? ''),
      rating: (p['rating'] as num?)?.toDouble() ?? 0,
      reviews: (p['rating_count'] as num?)?.toInt() ?? 0,
      jobs: (p['jobs_completed'] as num?)?.toInt() ?? 0,
      years: (p['experience_years'] as num?)?.toInt() ?? 0,
      km: (p['distance_km'] as num?)?.toDouble() ?? old?.km,
      vehicle: (p['vehicle'] as String?) ?? '',
      topRated: p['top_rated'] == true,
      online: p['is_online'] == true,
      requestStatus: p['request_status'] as String?,
    );
    final i = pros.indexWhere((x) => x.id == pro.id);
    if (i == -1) {
      pros.add(pro);
    } else {
      pros[i] = pro;
    }
    return pro;
  }

  /// Backend status -> the app's JobStatus. BOOKED is split by what the
  /// booking says (on the way, arrived) and whether a quote is waiting.
  JobStatus _statusFor(String status, Map? booking, bool quoteWaiting) {
    switch (status) {
      case 'QUOTE_ACCEPTED':
      case 'BOOKED':
        if (quoteWaiting) return JobStatus.quoteReceived;
        if (booking?['departed_at'] != null || booking?['arrived_at'] != null) return JobStatus.onTheWay;
        return JobStatus.accepted;
      case 'IN_PROGRESS':
        return quoteWaiting ? JobStatus.quoteReceived : JobStatus.inProgress;
      case 'COMPLETION_REQUESTED':
        return JobStatus.workDone;
      case 'COMPLETED':
      case 'CLOSED':
        return JobStatus.completed;
      case 'CANCELLED':
      case 'EXPIRED':
        return JobStatus.cancelled;
      case 'DISPUTED':
        return JobStatus.inProgress;
      default:
        return JobStatus.requested;
    }
  }

  CustomerJob _jobFrom(Map d) {
    final cat = (d['category'] as Map?) ?? const {};
    final slug = category((cat['id'] as String?) ?? '').id;
    final trade = (cat['name'] as String?) ?? '';
    final booking = d['booking'] as Map?;
    final quotes = [for (final q in (d['quotes'] as List? ?? const [])) q as Map];
    final waiting = _lastWhere(quotes, (q) => q['status'] == 'SENT' || q['status'] == 'VIEWED');
    final shown = waiting ?? _lastWhere(quotes, (q) => q['status'] == 'ACCEPTED');
    final proData = d['professional'] as Map?;
    // before he accepts, the pro we sent the request to comes as requested_professional
    final waitingFor = d['requested_professional'] as Map?;
    final pro = proData != null ? _keepPro(proData, trade) : (waitingFor == null ? null : _keepPro(waitingFor, trade));
    final payment = d['payment'] as Map?;
    final review = d['review'] as Map?;
    final address = (d['address'] as Map?) ?? const {};
    final status = (d['status'] as String?) ?? '';
    final done = _time(booking?['completed_at']) ?? _time(d['updated_at']);
    final paid = payment != null && (payment['status'] == 'CASH_CONFIRMED' || payment['status'] == 'PAID' || payment['customer_confirmed_at'] != null);

    final job = CustomerJob(
      id: d['id'] as String,
      code: (d['code'] as String?) ?? '',
      title: (d['title'] as String?) ?? trade,
      categoryId: slug,
      when: _whenFor(d, booking),
      status: _statusFor(status, booking, waiting != null),
      apiStatus: status,
      proId: pro?.id,
      address: (address['area'] as String?) ?? (d['area'] as String?) ?? '',
      visitFee: (d['visit_fee'] as num?)?.toInt() ?? 0,
      quote: shown == null ? [] : _quoteLines(shown),
      paid: paid ? (payment['amount'] as num?)?.toInt() : null,
      payMethod: payment == null ? null : payMethodName(payment['method']),
      rating: (review?['rating'] as num?)?.toDouble(),
      completedOn: done == null ? null : Fmt.shortDate(done),
    );
    job.description = (d['description'] as String?) ?? '';
    job.quoteId = waiting?['id'] as String?;
    job.quoteTotalFromApi = (shown?['total'] as num?)?.toInt();
    job.arrivalCode = booking?['arrival_code'] as String?;
    job.arrived = booking?['arrived_at'] != null;
    job.actions = [for (final a in (d['allowed_actions'] as List? ?? const [])) '$a'];
    final live = proData?['live_location'] as Map?;
    job.proLat = (live?['lat'] as num?)?.toDouble();
    job.proLng = (live?['lng'] as num?)?.toDouble();
    job.paymentId = payment?['id'] as String?;
    job.paymentStatus = payment?['status'] as String?;
    job.paymentAmount = (payment?['amount'] as num?)?.toInt() ?? (d['amount'] as num?)?.toInt();
    job.receiptNo = payment?['code'] as String?;
    job.photos = [
      for (final m in (d['media'] as List? ?? const []))
        if ((m as Map)['media_type'] == 'photo' && m['url'] != null) m['url'] as String,
    ];
    job.completionNote = booking?['completion_note'] as String?;
    job.disputeCode = (d['dispute'] as Map?)?['code'] as String?;
    for (final e in (d['events'] as List? ?? const [])) {
      final at = _time((e as Map)['created_at']);
      if (at != null) job.eventTimes[e['event_type'] as String] = at;
    }
    return job;
  }

  static Map? _lastWhere(List<Map> items, bool Function(Map) test) {
    for (final item in items.reversed) {
      if (test(item)) return item;
    }
    return null;
  }

  List<QuoteLine> _quoteLines(Map q) {
    final lines = [
      for (final item in (q['items'] as List? ?? const []))
        QuoteLine('${(item as Map)['label']}', (item['amount'] as num?)?.toInt() ?? 0),
    ];
    final total = (q['total'] as num?)?.toInt() ?? 0;
    final sum = lines.fold(0, (s, l) => s + l.amount);
    // the visit fee is added by the backend and is not one of the items
    if (total > sum) lines.add(QuoteLine('Visit fee', total - sum));
    return lines;
  }

  String _whenFor(Map d, Map? booking) {
    final at = _time(d['preferred_from']) ?? _time(booking?['start_at']) ?? _time(d['created_at']);
    return at == null ? '' : _when(at);
  }

  /// "Today, 4:00 PM", "Tomorrow, 10:00 AM" or "12 Dec, 3:00 PM".
  static String _when(DateTime at) {
    final now = DateTime.now();
    final days = DateTime(at.year, at.month, at.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    final day = switch (days) {
      0 => 'Today',
      1 => 'Tomorrow',
      -1 => 'Yesterday',
      _ => Fmt.shortDate(at),
    };
    return '$day, ${Fmt.time(at)}';
  }

  static String _ago(DateTime? at) {
    if (at == null) return '';
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return Fmt.shortDate(at);
  }

  /// The backend sometimes leaves out the time zone, those times are UTC.
  static DateTime? _time(dynamic value) {
    if (value is! String || value.isEmpty) return null;
    final zoned = value.endsWith('Z') || RegExp(r'[+-]\d\d:\d\d$').hasMatch(value);
    return DateTime.tryParse(zoned ? value : '${value}Z')?.toLocal();
  }
}
