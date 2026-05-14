import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../branding/quotepro_brand.dart';
import '../branding/quotepro_logo_mark.dart';
import '../config/app_env.dart';
import '../config/feature_flags.dart';
import '../design/quotepro_design_tokens.dart';
import '../models/company_profile.dart';
import '../models/dashboard_data.dart';
import '../models/payout_account.dart';
import '../models/payout_bank.dart';
import '../models/quote_draft.dart';
import '../services/google_sign_in_service.dart';
import '../services/quotepro_api_client.dart';
import '../state/app_flow_controller.dart';

part 'flow/auth_screens.dart';
part 'flow/onboarding_screens.dart';
part 'flow/quote_screens.dart';
part 'flow/account_screens.dart';
part 'flow/dashboard_screens.dart';
part 'flow/settings_screens.dart';
part 'flow/shared_widgets.dart';
part 'flow/formatters.dart';

const _darkStroke = QuoteProColors.line;
const _lightStroke = QuoteProColors.lightLine;

bool _isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color _screenBg(BuildContext context) =>
    _isDark(context) ? QuoteProColors.graphite : QuoteProColors.lightBackground;

Color _panel(BuildContext context) => _isDark(context)
    ? QuoteProColors.graphiteRaised
    : QuoteProColors.lightSurface;

Color _panelHigh(BuildContext context) => _isDark(context)
    ? QuoteProColors.graphiteElevated
    : const Color(0xFFF6F6F6);

Color _text(BuildContext context) =>
    _isDark(context) ? QuoteProColors.ink : QuoteProColors.clientInk;

Color _muted(BuildContext context) =>
    _isDark(context) ? QuoteProColors.ink60 : QuoteProColors.lightMuted;

Color _stroke(BuildContext context) =>
    _isDark(context) ? _darkStroke : _lightStroke;

Color _accent(BuildContext context) =>
    _isDark(context) ? QuoteProColors.primary : QuoteProColors.lightPrimary;

Color _onAccent(BuildContext context) =>
    _isDark(context) ? QuoteProColors.clientInk : Colors.white;

double _typeScale(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  return (width / 390).clamp(1.0, 1.12);
}

TextStyle? _mono(BuildContext context, {Color? color, double? size}) =>
    Theme.of(context).textTheme.labelSmall?.copyWith(
      color: color ?? _muted(context),
      fontSize: size == null ? null : size * _typeScale(context),
      letterSpacing: 1.9,
    );

String _companyInitials(String name) {
  final initials = name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0])
      .join()
      .toUpperCase();
  return initials.isEmpty ? 'CO' : initials;
}

String _activeCompanyName(
  AppFlowController controller, {
  String fallback = 'Your business',
}) {
  final activeName = controller.activeCompany?.businessName.trim();
  if (activeName != null && activeName.isNotEmpty) {
    return activeName;
  }

  final profileName = controller.profile.businessName.trim();
  return profileName.isEmpty ? fallback : profileName;
}

String? _activeCompanyLogoUrl(AppFlowController controller) {
  final logoUrl = controller.activeCompany?.logoUrl?.trim();
  return logoUrl == null || logoUrl.isEmpty ? null : logoUrl;
}

QuoteDraft _draftWithActiveCompanyBranding(
  AppFlowController controller,
  QuoteDraft draft,
) {
  final activeCompany = controller.activeCompany;
  final draftCompanyId = draft.companyId.trim();
  final usesActiveCompany =
      activeCompany != null &&
      (draftCompanyId.isEmpty || draftCompanyId == activeCompany.id);

  final companyName = usesActiveCompany
      ? activeCompany.businessName.trim()
      : draft.companyName.trim();
  final companyServiceLine = usesActiveCompany
      ? activeCompany.serviceLine.trim()
      : draft.companyServiceLine.trim();
  final companyLogoUrl = usesActiveCompany
      ? _activeCompanyLogoUrl(controller)
      : draft.companyLogoUrl;

  return draft.copyWith(
    companyName: companyName.isNotEmpty
        ? companyName
        : _activeCompanyName(controller),
    companyServiceLine: companyServiceLine.isNotEmpty
        ? companyServiceLine
        : controller.profile.serviceLine.trim(),
    companyLogoUrl: companyLogoUrl,
  );
}
