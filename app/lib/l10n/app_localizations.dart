import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'strings_en.dart';
import 'strings_es.dart';
import 'strings_pt.dart';

class AppLocalizations {
  final String languageCode;
  static const Map<String, Map<String, String>> values = {
    'pt': pt,
    'en': en,
    'es': es,
  };
  static const supportedLocales = [Locale('pt'), Locale('en'), Locale('es')];
  static const List<LocalizationsDelegate<Object?>> localizationsDelegates = [
    _AppLocalizationsDelegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  AppLocalizations(this.languageCode);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  String _text(String key) => values[languageCode]?[key] ?? pt[key] ?? key;

  String greeting(String name) => _text('greeting').replaceAll('{name}', name);

  String get appName => _text('appName');

  String get tagline => _text('tagline');

  String get signIn => _text('signIn');

  String get signInHint => _text('signInHint');

  String get email => _text('email');

  String get password => _text('password');

  String get showPassword => _text('showPassword');

  String get hidePassword => _text('hidePassword');

  String get invalidEmail => _text('invalidEmail');

  String get requiredPassword => _text('requiredPassword');

  String get signInFailed => _text('signInFailed');

  String get invalidCredentials => _text('invalidCredentials');
  String get tooManyAttempts => _text('tooManyAttempts');

  String get networkError => _text('networkError');

  String get unexpectedError => _text('unexpectedError');

  String get close => _text('close');

  String get today => _text('today');

  String get comingSoonTitle => _text('comingSoonTitle');

  String get comingSoonMessage => _text('comingSoonMessage');

  String get settings => _text('settings');

  String get settingsShort => _text('settingsShort');

  String get language => _text('language');

  String get theme => _text('theme');

  String get themeSystem => _text('themeSystem');

  String get themeLight => _text('themeLight');

  String get themeDark => _text('themeDark');

  String get signOut => _text('signOut');

  String get history => _text('history');

  String get statusWorking => _text('statusWorking');

  String get statusOnBreak => _text('statusOnBreak');

  String get statusOff => _text('statusOff');

  String get statusClosed => _text('statusClosed');

  String get statusIncomplete => _text('statusIncomplete');

  String get statusLongShift => _text('statusLongShift');

  String get statusTravel => _text('statusTravel');

  String get actionClockIn => _text('actionClockIn');

  String get actionBreakStart => _text('actionBreakStart');

  String get actionBreakEnd => _text('actionBreakEnd');

  String get actionClockOut => _text('actionClockOut');

  String get entryClockIn => _text('entryClockIn');

  String get entryBreakStart => _text('entryBreakStart');

  String get entryBreakEnd => _text('entryBreakEnd');

  String get entryClockOut => _text('entryClockOut');

  String get workedToday => _text('workedToday');

  String get notStartedToday => _text('notStartedToday');

  String get timeline => _text('timeline');

  String get timelineEmpty => _text('timelineEmpty');

  String get thisWeek => _text('thisWeek');

  String get recordedClockIn => _text('recordedClockIn');

  String get recordedBreakStart => _text('recordedBreakStart');

  String get recordedBreakEnd => _text('recordedBreakEnd');

  String get recordedClockOut => _text('recordedClockOut');

  String get registerFailed => _text('registerFailed');

  String get loadFailed => _text('loadFailed');

  String get invalidSequence => _text('invalidSequence');

  String get concurrentUpdate => _text('concurrentUpdate');

  String get longShiftRequired => _text('longShiftRequired');

  String get retry => _text('retry');

  String get confirmClockOutTitle => _text('confirmClockOutTitle');

  String get confirm => _text('confirm');

  String get cancel => _text('cancel');

  String get longShiftTitle => _text('longShiftTitle');

  String get stillWorking => _text('stillWorking');

  String get forgotClockOut => _text('forgotClockOut');

  String get week => _text('week');

  String get month => _text('month');

  String get total => _text('total');

  String get colDate => _text('colDate');

  String get colTimes => _text('colTimes');

  String get colPlace => _text('colPlace');

  String get colBreakdown => _text('colBreakdown');

  String get colStatus => _text('colStatus');

  String get historyEmptyTitle => _text('historyEmptyTitle');

  String get historyEmptyMessage => _text('historyEmptyMessage');

  String get previousPeriod => _text('previousPeriod');

  String get nextPeriod => _text('nextPeriod');

  String get adjustments => _text('adjustments');

  String get team => _text('team');

  String get myRequests => _text('myRequests');

  String get toReview => _text('toReview');

  String get newAdjustment => _text('newAdjustment');

  String get adjustmentsEmptyTitle => _text('adjustmentsEmptyTitle');

  String get adjustmentsEmptyMine => _text('adjustmentsEmptyMine');

  String get adjustmentsEmptyReview => _text('adjustmentsEmptyReview');

  String get statusPending => _text('statusPending');

  String get statusApproved => _text('statusApproved');

  String get statusRejected => _text('statusRejected');

  String get approve => _text('approve');

  String get reject => _text('reject');

  String get reasonLabel => _text('reasonLabel');

  String get reasonHint => _text('reasonHint');

  String get formShiftTitle => _text('formShiftTitle');

  String get formTargetTitle => _text('formTargetTitle');

  String get selectOption => _text('selectOption');

  String get formWhenTitle => _text('formWhenTitle');

  String get forgottenRecord => _text('forgottenRecord');

  String get pickDate => _text('pickDate');

  String get pickTime => _text('pickTime');

  String get submitRequest => _text('submitRequest');

  String get requestSent => _text('requestSent');

  String get requestSentMessage => _text('requestSentMessage');

  String get requestFailed => _text('requestFailed');

  String get decisionApproved => _text('decisionApproved');

  String get decisionRejected => _text('decisionRejected');

  String get decisionFailed => _text('decisionFailed');

  String get decisionMessage => _text('decisionMessage');

  String get invalidAdjustment => _text('invalidAdjustment');

  String get noApprover => _text('noApprover');

  String get duplicateAdjustment => _text('duplicateAdjustment');

  String get adjustmentNotAllowed => _text('adjustmentNotAllowed');

  String get adjustmentAlreadyDecided => _text('adjustmentAlreadyDecided');

  String get adjustmentNotFound => _text('adjustmentNotFound');

  String get teamEmptyTitle => _text('teamEmptyTitle');

  String get teamEmptyMessage => _text('teamEmptyMessage');

  String get noRecordToday => _text('noRecordToday');

  String decidedBy(String name) {
    return _text('decidedBy').replaceAll('{name}', name);
  }

  String adjustCorrection(String label, String from, String to) {
    return _text('adjustCorrection')
        .replaceAll('{label}', label)
        .replaceAll('{from}', from)
        .replaceAll('{to}', to);
  }

  String adjustMissing(String label, String time) {
    return _text(
      'adjustMissing',
    ).replaceAll('{label}', label).replaceAll('{time}', time);
  }

  String lastRecord(String label, String time, String place) {
    return _text('lastRecord')
        .replaceAll('{label}', label)
        .replaceAll('{time}', time)
        .replaceAll('{place}', place);
  }

  String pendingRequests(int count) {
    return _text('pendingRequests').replaceAll('{count}', '$count');
  }

  String teamPendingSummary(int count) {
    return _text('teamPendingSummary').replaceAll('{count}', '$count');
  }

  String clockedInAt(String time) {
    return _text('clockedInAt').replaceAll('{time}', time);
  }

  String weekReference(int hours) {
    return _text('weekReference').replaceAll('{hours}', '$hours');
  }

  String recordedAt(String time, String place) {
    return _text(
      'recordedAt',
    ).replaceAll('{time}', time).replaceAll('{place}', place);
  }

  String confirmClockOutMessage(String worked) {
    return _text('confirmClockOutMessage').replaceAll('{worked}', worked);
  }

  String longShiftMessage(String duration, String since, String place) {
    return _text('longShiftMessage')
        .replaceAll('{duration}', duration)
        .replaceAll('{since}', since)
        .replaceAll('{place}', place);
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.values.containsKey(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture(AppLocalizations(locale.languageCode));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
