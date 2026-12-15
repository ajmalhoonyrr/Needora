import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:needora_mobile/app/mvvm/model/models.dart';
import 'package:needora_mobile/app/repository/customer_repository.dart';
import 'package:needora_mobile/app/repository/pro_repository.dart';
import 'package:needora_mobile/app/repository/session_repository.dart';
import 'package:needora_mobile/app/services/api_client.dart';
import 'package:needora_mobile/app/services/live_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Repositories wired to the fake backend, without any screen.
Future<FakeBackend> signIn(String role, {bool withToken = true}) async {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  // no GPS in tests: the location service reports as switched off
  binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/geolocator'),
    (call) async => call.method == 'isLocationServiceEnabled' ? false : null,
  );
  Get.reset();
  SharedPreferences.setMockInitialValues({
    if (withToken) ...{'access_token': 'test-token', 'signed_in': true, 'role': role},
  });
  final prefs = await SharedPreferences.getInstance();
  final backend = FakeBackend(role);
  final api = Get.put(ApiClient(prefs, client: backend.client), permanent: true);
  Get.put<LiveService>(FakeLive(api), permanent: true);
  Get.put(SessionRepository(prefs), permanent: true);
  Get.put(CustomerRepository(), permanent: true);
  Get.put(ProRepository(), permanent: true);
  return backend;
}

Map<String, dynamic> customerJob() => Map<String, dynamic>.from(FakeBackend.fixture('customer', 'job') as Map);

void main() {
  tearDown(() {
    if (Get.isRegistered<ProRepository>()) Get.find<ProRepository>().stopAll();
    Get.reset();
  });

  group('Session', () {
    test('OTP sign in saves the token, the role and the name', () async {
      final backend = await signIn('customer', withToken: false);
      final session = Get.find<SessionRepository>();

      await session.requestOtp('300 1234567');
      await session.verifyOtp('1234', AppRole.customer);

      final request = backend.calls('POST', r'^/auth/otp/verify$').single;
      expect(request.body['phone'], '03001234567');
      expect(request.body['code'], '1234');
      expect(Get.find<ApiClient>().token, 'test-token');
      expect(session.role, AppRole.customer);
      expect(session.firstName, 'Ajmal');
    });

    test('password sign in sends the number and role and keeps the token', () async {
      final backend = await signIn('pro', withToken: false);
      final session = Get.find<SessionRepository>();

      await session.signInWithPassword('301 1111111', '1122Qwert', AppRole.professional);

      final sent = backend.calls('POST', r'^/auth/password/login$').single.body;
      expect(sent, {'phone': '03011111111', 'password': '1122Qwert', 'role': 'professional'});
      expect(Get.find<ApiClient>().token, 'test-token');
      expect(session.role, AppRole.professional);
    });

    test('a 401 from the server clears the token and signs the user out', () async {
      final backend = await signIn('customer');
      final api = Get.find<ApiClient>();
      var signedOut = false;
      api.onSignedOut = () => signedOut = true;
      backend.answer('GET', r'^/me$', (_) => FakeBackend.error(401, 'UNAUTHORIZED', 'Please sign in again.'));

      await expectLater(api.get('/me'), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'UNAUTHORIZED')));
      expect(signedOut, isTrue);
      expect(api.hasToken, isFalse);
    });

    test('server error messages reach the screen as they are', () async {
      final backend = await signIn('customer');
      backend.answer('POST', r'^/jobs$', (_) => FakeBackend.error(400, 'NO_ADDRESS', 'Add an address first.'));

      await expectLater(
        Get.find<ApiClient>().post('/jobs', {}),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Add an address first.')),
      );
    });
  });

  group('Customer', () {
    test('loads the categories, jobs and addresses from the backend', () async {
      await signIn('customer');
      final repo = Get.find<CustomerRepository>();

      await repo.loadAll();

      expect(repo.categories.length, 16);
      expect(repo.jobs.length, 4);
      expect(repo.addresses.single.label, 'Home');
      final booked = repo.jobs.firstWhere((j) => j.apiStatus == 'BOOKED');
      expect(booked.status, JobStatus.accepted);
      expect(repo.pro(booked.proId).name, 'Ali Raza');
      expect(repo.jobs.firstWhere((j) => j.apiStatus == 'CLOSED').status, JobStatus.completed);
    });

    test('backend statuses map to the right screen states', () async {
      final backend = await signIn('customer');
      final repo = Get.find<CustomerRepository>();
      final job = customerJob();

      Future<CustomerJob> withChanges(Map<String, dynamic> changes) async {
        backend.set('job', {...job, ...changes});
        return repo.loadJob(job['id'] as String);
      }

      final booking = Map<String, dynamic>.from(job['booking'] as Map);
      expect((await withChanges({'status': 'BOOKED'})).status, JobStatus.accepted);
      expect(
        (await withChanges({'status': 'BOOKED', 'booking': {...booking, 'departed_at': '2026-12-15T05:00:00+00:00'}})).status,
        JobStatus.onTheWay,
      );
      expect((await withChanges({'status': 'IN_PROGRESS'})).status, JobStatus.inProgress);
      expect((await withChanges({'status': 'COMPLETION_REQUESTED'})).status, JobStatus.workDone);
      expect((await withChanges({'status': 'CLOSED'})).status, JobStatus.completed);
      expect((await withChanges({'status': 'CANCELLED'})).status, JobStatus.cancelled);
    });

    test('before he accepts, the requested pro is shown on the job', () async {
      final backend = await signIn('customer');
      final repo = Get.find<CustomerRepository>();
      final job = customerJob();
      final pro = Map<String, dynamic>.from(job['professional'] as Map);
      backend.set('job', {...job, 'status': 'PENDING_MATCH', 'professional': null, 'requested_professional': pro});

      final fresh = await repo.loadJob(job['id'] as String);

      expect(fresh.status, JobStatus.requested);
      expect(repo.pro(fresh.proId).name, 'Ali Raza');
    });

    test('requesting a pro sends his id', () async {
      final backend = await signIn('customer');
      final repo = Get.find<CustomerRepository>();
      await repo.loadAll();

      await repo.requestPro('job-1', 'pro-7');

      final sent = backend.calls('POST', r'^/jobs/job-1/request-pro$').single;
      expect(sent.body, {'professional_id': 'pro-7'});
    });

    test('a new address is posted with the backend field names', () async {
      final backend = await signIn('customer');
      final repo = Get.find<CustomerRepository>();

      await repo.saveAddress(Address(id: '', label: 'Office', line: 'Plot 3, High Street', area: 'Civil Lines', city: 'Sahiwal', isDefault: true));

      final sent = backend.calls('POST', r'^/addresses$').single.body;
      expect(sent['label'], 'Office');
      expect(sent['address_text'], 'Plot 3, High Street');
      expect(sent['area'], 'Civil Lines');
      expect(sent['is_default'], true);
    });

    test('approving a quote calls the quote accept route', () async {
      final backend = await signIn('customer');
      final repo = Get.find<CustomerRepository>();
      final job = customerJob();
      backend.set('job', {
        ...job,
        'quotes': [
          {'id': 'q-1', 'status': 'SENT', 'total': 1650, 'items': [{'label': 'Labour', 'kind': 'labour', 'amount': 1150}]},
        ],
      });
      final fresh = await repo.loadJob(job['id'] as String);
      expect(fresh.status, JobStatus.quoteReceived);

      await repo.approveQuote(fresh);

      expect(backend.calls('POST', r'^/quotes/q-1/accept$'), hasLength(1));
    });

    test('saving a pro is stored on the server and undone if it fails', () async {
      final backend = await signIn('customer');
      final repo = Get.find<CustomerRepository>();

      await repo.toggleSaved('pro-7');
      expect(backend.calls('POST', r'^/me/saved-pros/pro-7$'), hasLength(1));
      expect(repo.savedProIds, contains('pro-7'));

      backend.answer('DELETE', r'^/me/saved-pros/', (_) => FakeBackend.error(500, 'SERVER', 'Try again.'));
      await expectLater(repo.toggleSaved('pro-7'), throwsA(isA<ApiException>()));
      expect(repo.savedProIds, contains('pro-7'), reason: 'failed unsave puts it back');
    });

    test('a live job.updated event reloads that job', () async {
      final backend = await signIn('customer');
      final repo = Get.find<CustomerRepository>();
      await repo.loadAll();
      final job = customerJob();
      final before = backend.calls('GET', '^/jobs/${job['id']}\$').length;

      (Get.find<LiveService>() as FakeLive).emit({'type': 'job.updated', 'job_id': job['id']});
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(backend.calls('GET', '^/jobs/${job['id']}\$').length, before + 1);
    });
  });

  group('Professional', () {
    test('dashboard, leads, jobs and earnings come from the backend', () async {
      await signIn('pro');
      final repo = Get.find<ProRepository>();

      await repo.loadAll();
      await repo.loadLeads();

      expect(repo.todayEarnings, 1485);
      expect(repo.weekEarnings, 2835);
      expect(repo.daily, [1350, 1485, 0, 0, 0, 0, 0]);
      expect(repo.requests.single.title, 'Bathroom shower is dripping');
      expect(repo.jobs, hasLength(3));
      expect(repo.txns, hasLength(3));
    });

    test('accepting a lead sends an idempotency key and opens the job', () async {
      final backend = await signIn('pro');
      final repo = Get.find<ProRepository>();
      await repo.loadLeads();
      final lead = repo.requests.single;
      // what the backend does on accept: the lead is gone and the job is booked
      final booked = {...FakeBackend.fixture('pro', 'job') as Map<String, dynamic>, 'id': 'job-booked', 'status': 'BOOKED'};
      backend.answer('POST', r'/accept$', (_) => booked);
      backend.set('leads', {'items': []});
      backend.set('jobs', {'items': [booked]});

      await repo.acceptRequest(lead);

      final sent = backend.calls('POST', '^/pro/leads/${lead.id}/accept\$').single;
      expect(sent.headers['Idempotency-Key'], 'accept-${lead.id}');
      expect(repo.requests, isEmpty);
      expect(repo.activeRequestId.value, 'job-booked');
    });

    test('declining a lead sends the reason', () async {
      final backend = await signIn('pro');
      final repo = Get.find<ProRepository>();
      await repo.loadLeads();
      final lead = repo.requests.single;

      await repo.declineRequest(lead, 'Too far');

      expect(backend.calls('POST', '^/pro/leads/${lead.id}/decline\$').single.body, {'reason': 'Too far'});
    });

    test('a pending payout can be cancelled', () async {
      final backend = await signIn('pro');
      final repo = Get.find<ProRepository>();
      repo.lastPayout.value = {'id': 'po-1', 'status': 'REQUESTED'};

      await repo.cancelPayout();

      expect(backend.calls('POST', r'^/pro/payouts/po-1/cancel$'), hasLength(1));
      expect(backend.calls('GET', r'^/pro/earnings$'), isNotEmpty, reason: 'balance is reloaded');
    });

    test('a new lead notification reloads the leads', () async {
      final backend = await signIn('pro');
      final before = backend.calls('GET', r'^/pro/leads$').length;

      (Get.find<LiveService>() as FakeLive).emit({'type': 'notification.new'});
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(backend.calls('GET', r'^/pro/leads$').length, before + 1);
    });
  });
}
