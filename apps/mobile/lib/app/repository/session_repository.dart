import 'dart:io';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_client.dart';
import '../services/live_service.dart';
import 'customer_repository.dart';
import 'pro_repository.dart';

enum AppRole { customer, professional }

/// Who is signed in and in which mode. Only the role and the signed-in flag
/// are saved on the device so the splash screen can restore the session.
class SessionRepository {
  SessionRepository(this._prefs);

  final SharedPreferences? _prefs;

  static const _roleKey = 'role';
  static const _signedInKey = 'signed_in';
  static const _onboardedKey = 'onboarded';

  final language = 'English'.obs;

  // Customer profile (C-05 / C-47)
  final customerName = ''.obs;
  final customerPhone = ''.obs;
  final customerEmail = ''.obs;
  final customerCity = 'Sahiwal'.obs;
  final customerPhoto = false.obs;

  /// Photo the customer picked on the phone; null means the default picture.
  final customerPhotoPath = RxnString();

  // Consents (C-07 / C-48)
  final shareAiPhotos = false.obs;
  final locationAccess = true.obs;
  final marketing = false.obs;

  String pendingPhone = '';

  /// Signed-in user from the backend (`user` in the login response / GET /me).
  final user = Rxn<Map<String, dynamic>>();
  bool isNewUser = false;

  ApiClient get _api => Get.find<ApiClient>();
  LiveService get _live => Get.find<LiveService>();

  String get userId => (user.value?['id'] ?? '') as String;

  AppRole? get role {
    final value = _prefs?.getString(_roleKey);
    if (value == null) return null;
    return value == 'pro' ? AppRole.professional : AppRole.customer;
  }

  bool get isSignedIn => (_prefs?.getBool(_signedInKey) ?? false) && _api.hasToken;
  bool get hasSeenOnboarding => _prefs?.getBool(_onboardedKey) ?? false;

  String get firstName => customerName.value.isEmpty ? 'there' : customerName.value.split(' ').first;

  Future<void> setRole(AppRole role) async {
    await _prefs?.setString(_roleKey, role == AppRole.professional ? 'pro' : 'customer');
  }

  Future<void> markOnboarded() async => _prefs?.setBool(_onboardedKey, true);

  /// Marks the session as finished on this device (after consent / setup).
  Future<void> signIn(AppRole role) async {
    await setRole(role);
    await _prefs?.setBool(_signedInKey, true);
    _live.connect();
  }

  Future<void> signOut() async {
    try {
      await _api.post('/auth/logout');
    } catch (_) {}
    _live.disconnect();
    await _api.clearToken();
    user.value = null;
    await _prefs?.setBool(_signedInKey, false);
    await _prefs?.remove(_roleKey);
    // the old screens are still animating out, so wipe their data a little later
    Future.delayed(const Duration(milliseconds: 800), () {
      if (Get.isRegistered<CustomerRepository>()) Get.find<CustomerRepository>().clear();
      if (Get.isRegistered<ProRepository>()) Get.find<ProRepository>().clear();
    });
  }

  String get _fullPhone => '0${pendingPhone.replaceAll(' ', '')}';

  /// POST /auth/otp/request. Throws [ApiException] with a message to show.
  Future<void> requestOtp([String? phone]) async {
    if (phone != null) pendingPhone = phone;
    await _api.post('/auth/otp/request', {'phone': _fullPhone});
  }

  /// POST /auth/otp/verify. Saves the token and the user.
  Future<void> verifyOtp(String code, AppRole role) async {
    final res = await _api.post('/auth/otp/verify', {
      'phone': _fullPhone,
      'code': code,
      'role': role == AppRole.professional ? 'professional' : 'customer',
    }) as Map<String, dynamic>;
    await _startSession(res, role);
  }

  /// POST /auth/password/login, the other way in next to OTP.
  Future<void> signInWithPassword(String phone, String password, AppRole role) async {
    pendingPhone = phone;
    final res = await _api.post('/auth/password/login', {
      'phone': _fullPhone,
      'password': password,
      'role': role == AppRole.professional ? 'professional' : 'customer',
    }) as Map<String, dynamic>;
    await _startSession(res, role);
  }

  /// POST /auth/password, sets or changes the password of this account.
  Future<void> setPassword(String password, {String? current}) async {
    await _api.post('/auth/password', {'password': password, if (current != null) 'current_password': current});
    user.value = {...?user.value, 'has_password': true};
  }

  bool get hasPassword => user.value?['has_password'] == true;

  // Same for OTP and password: keep the token and the user, then go live.
  Future<void> _startSession(Map<String, dynamic> res, AppRole role) async {
    await _api.saveToken(res['access_token'] as String);
    isNewUser = res['is_new_user'] == true;
    _applyUser(res['user'] as Map<String, dynamic>);
    await setRole(role);
    _live.connect();
  }

  /// GET /me, used on app start to restore the profile.
  Future<void> loadMe() async {
    final me = await _api.get('/me') as Map<String, dynamic>;
    _applyUser(me);
    _live.connect();
  }

  /// PATCH /me with name / email / city / language.
  Future<void> updateProfile(Map<String, dynamic> changes) async {
    final me = await _api.patch('/me', changes) as Map<String, dynamic>;
    _applyUser(me);
  }

  /// PATCH /me consents from C-07 / C-48. Only the keys given are changed.
  Future<void> saveConsents() async {
    await updateProfile({
      'consents': {
        'terms': true,
        'privacy': true,
        'safety': true,
        'ai_photos': shareAiPhotos.value,
        'location': locationAccess.value,
        'marketing': marketing.value,
      },
    });
  }

  /// Uploads the picked photo and saves it as the profile picture.
  Future<void> uploadAvatar(String path) async {
    final stored = await _api.upload(File(path), purpose: 'avatar', contentType: ApiClient.contentTypeFor(path));
    await updateProfile({'avatar_path': stored});
  }

  // Number, devices and pausing the account

  Future<void> sendPhoneCode(String phone) => _api.post('/me/phone/request', {'phone': '0${phone.replaceAll(' ', '')}'});

  /// POST /me/phone/verify. The number is the login, so the server checks the code.
  Future<void> changePhone(String phone, String code) async {
    final me = await _api.post('/me/phone/verify', {'phone': '0${phone.replaceAll(' ', '')}', 'code': code});
    _applyUser(me as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> loadDevices() async {
    final res = await _api.get('/me/sessions') as Map;
    return List<Map<String, dynamic>>.from(res['items'] as List);
  }

  Future<void> signOutDevice(String id) => _api.delete('/me/sessions/$id');

  /// POST /me/deactivate. Signing in again brings the account back.
  Future<String> deactivate() async {
    final res = await _api.post('/me/deactivate') as Map;
    return (res['message'] as String?) ?? 'Your account is paused.';
  }

  /// DELETE /me. Returns the message from the server.
  Future<String> requestDeletion() async {
    final res = await _api.delete('/me') as Map;
    return (res['message'] as String?) ?? 'Your request was received.';
  }

  void _applyUser(Map<String, dynamic> data) {
    user.value = data;
    final name = data['full_name'] as String?;
    if (name != null && name.isNotEmpty) customerName.value = name;
    final phone = data['phone'] as String?;
    if (phone != null && phone.startsWith('+92')) {
      final digits = phone.substring(3);
      customerPhone.value = '${digits.substring(0, 3)} ${digits.substring(3)}';
    }
    customerEmail.value = (data['email'] as String?) ?? '';
    final city = data['city'] as String?;
    if (city != null && city.isNotEmpty) customerCity.value = city;
    language.value = data['language'] == 'ur' ? 'Urdu' : 'English';
    final consents = (data['consents'] as Map?) ?? const {};
    if (consents['ai_photos'] is bool) shareAiPhotos.value = consents['ai_photos'] as bool;
    if (consents['location'] is bool) locationAccess.value = consents['location'] as bool;
    if (consents['marketing'] is bool) marketing.value = consents['marketing'] as bool;
  }

  /// True when the backend already has a name, so the setup screens can be skipped.
  bool get hasProfile => ((user.value?['full_name'] as String?) ?? '').isNotEmpty;
}
