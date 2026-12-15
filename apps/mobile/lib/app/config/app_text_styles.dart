import 'material.dart';

import 'app_colors.dart';

/// Poppins for headings, Inter for everything else (UI/UX spec 2.3).
class AppTextStyles {
  AppTextStyles._();

  static const _poppins = 'Poppins';
  static const _inter = 'Inter';

  static const display = TextStyle(
      fontFamily: _poppins, fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.navy, height: 1.2);
  static const h1 = TextStyle(
      fontFamily: _poppins, fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.navy, height: 1.2);
  static const h2 = TextStyle(
      fontFamily: _poppins, fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.navy, height: 1.25);
  static const h3 = TextStyle(
      fontFamily: _poppins, fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.navy, height: 1.3);
  static const button = TextStyle(
      fontFamily: _poppins, fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white);

  static const body = TextStyle(
      fontFamily: _inter, fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.slate, height: 1.45);
  static const bodyStrong = TextStyle(
      fontFamily: _inter, fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.navy, height: 1.4);
  static const small = TextStyle(
      fontFamily: _inter, fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.slate, height: 1.4);
  static const caption = TextStyle(
      fontFamily: _inter, fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.muted, height: 1.35);
  static const label = TextStyle(
      fontFamily: _inter,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppColors.slate,
      letterSpacing: 1.1);
  static const amount = TextStyle(
      fontFamily: _poppins, fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.navy, height: 1.15);
}
