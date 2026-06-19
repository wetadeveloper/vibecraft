import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// The application name
  ///
  /// In en, this message translates to:
  /// **'vibecraft'**
  String get appName;

  /// Brand tagline on splash
  ///
  /// In en, this message translates to:
  /// **'Turn the vibe in your head into a song.'**
  String get tagline;

  /// Splash loading label
  ///
  /// In en, this message translates to:
  /// **'loading…'**
  String get splashLoading;

  /// No description provided for @onbTitle1.
  ///
  /// In en, this message translates to:
  /// **'Write your idea,\nleave the rest to us'**
  String get onbTitle1;

  /// No description provided for @onbSubtitle1.
  ///
  /// In en, this message translates to:
  /// **'Describe the vibe in your head with a few words; AI turns it into a track you can actually listen to.'**
  String get onbSubtitle1;

  /// No description provided for @onbTitle2.
  ///
  /// In en, this message translates to:
  /// **'In minutes,\nyour own sound'**
  String get onbTitle2;

  /// No description provided for @onbSubtitle2.
  ///
  /// In en, this message translates to:
  /// **'No music theory needed. Generate, listen, love it and share with your friends.'**
  String get onbSubtitle2;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onbNext;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get onbStart;

  /// No description provided for @onbTypePhrase.
  ///
  /// In en, this message translates to:
  /// **'a coastal road at sunset'**
  String get onbTypePhrase;

  /// No description provided for @onbTypingLabel.
  ///
  /// In en, this message translates to:
  /// **'writing'**
  String get onbTypingLabel;

  /// No description provided for @onbComposingLabel.
  ///
  /// In en, this message translates to:
  /// **'composing'**
  String get onbComposingLabel;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get greetingWelcome;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'What shall we compose today?'**
  String get homeHeadline;

  /// No description provided for @homeHeadlineEmpty.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get started'**
  String get homeHeadlineEmpty;

  /// No description provided for @promptHint.
  ///
  /// In en, this message translates to:
  /// **'What kind of vibe do you want?'**
  String get promptHint;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// Credit cost pill on the generate button
  ///
  /// In en, this message translates to:
  /// **'{count} credit'**
  String generateCost(int count);

  /// No description provided for @creditsOut.
  ///
  /// In en, this message translates to:
  /// **'You\'re out of credits. 3 free credits arrive tomorrow.'**
  String get creditsOut;

  /// No description provided for @promptTooShort.
  ///
  /// In en, this message translates to:
  /// **'Add a few more words to describe your vibe.'**
  String get promptTooShort;

  /// No description provided for @generationStarted.
  ///
  /// In en, this message translates to:
  /// **'We started composing your track…'**
  String get generationStarted;

  /// No description provided for @pushRationaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Get a ping when it\'s ready'**
  String get pushRationaleTitle;

  /// No description provided for @pushRationaleBody.
  ///
  /// In en, this message translates to:
  /// **'Composing takes a moment. Allow notifications and we\'ll let you know the instant your track is done — no need to wait on this screen.'**
  String get pushRationaleBody;

  /// No description provided for @pushRationaleAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get pushRationaleAllow;

  /// No description provided for @pushRationaleDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushRationaleDismiss;

  /// No description provided for @pushReadyForeground.
  ///
  /// In en, this message translates to:
  /// **'🎵 Your track is ready!'**
  String get pushReadyForeground;

  /// No description provided for @pushListenAction.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get pushListenAction;

  /// No description provided for @yourCreations.
  ///
  /// In en, this message translates to:
  /// **'Your creations'**
  String get yourCreations;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @inspiration.
  ///
  /// In en, this message translates to:
  /// **'Inspiration'**
  String get inspiration;

  /// No description provided for @composing.
  ///
  /// In en, this message translates to:
  /// **'Composing…'**
  String get composing;

  /// No description provided for @generationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t compose'**
  String get generationFailed;

  /// Subtitle under a track: mood and duration
  ///
  /// In en, this message translates to:
  /// **'{mood} · {duration}'**
  String trackMeta(String mood, String duration);

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No creations yet'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Write your first vibe — like \"lo-fi on a rainy night\". Let the wave handle the rest.'**
  String get emptyBody;

  /// No description provided for @emptyCta.
  ///
  /// In en, this message translates to:
  /// **'Create your first song'**
  String get emptyCta;

  /// No description provided for @upsellTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate without limits'**
  String get upsellTitle;

  /// No description provided for @upsellBody.
  ///
  /// In en, this message translates to:
  /// **'Compose without waiting with vibecraft Pro.'**
  String get upsellBody;

  /// No description provided for @buyCredits.
  ///
  /// In en, this message translates to:
  /// **'Get credits'**
  String get buyCredits;

  /// No description provided for @paywallRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get paywallRestore;

  /// No description provided for @paywallCreditNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used your free credits'**
  String get paywallCreditNote;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Lift the limits,\nkeep creating.'**
  String get paywallTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your first tracks were great. With Pro your flow never stops — create as much as you like, no waiting.'**
  String get paywallSubtitle;

  /// No description provided for @paywallValueUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited generation'**
  String get paywallValueUnlimited;

  /// No description provided for @paywallValueUnlimitedNote.
  ///
  /// In en, this message translates to:
  /// **'As many songs as you want, no counting credits'**
  String get paywallValueUnlimitedNote;

  /// No description provided for @paywallValuePriority.
  ///
  /// In en, this message translates to:
  /// **'Priority fast lane'**
  String get paywallValuePriority;

  /// No description provided for @paywallValuePriorityNote.
  ///
  /// In en, this message translates to:
  /// **'Skip the queue — your track is ready first'**
  String get paywallValuePriorityNote;

  /// No description provided for @paywallValueQuality.
  ///
  /// In en, this message translates to:
  /// **'Longer, higher-quality tracks'**
  String get paywallValueQuality;

  /// No description provided for @paywallValueQualityNote.
  ///
  /// In en, this message translates to:
  /// **'Studio quality, full-length songs'**
  String get paywallValueQualityNote;

  /// No description provided for @paywallValueCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial usage rights'**
  String get paywallValueCommercial;

  /// No description provided for @paywallValueCommercialNote.
  ///
  /// In en, this message translates to:
  /// **'Release the music you make, freely'**
  String get paywallValueCommercialNote;

  /// No description provided for @paywallTabSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get paywallTabSubscription;

  /// No description provided for @paywallTabCredits.
  ///
  /// In en, this message translates to:
  /// **'Credit pack'**
  String get paywallTabCredits;

  /// No description provided for @paywallMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywallMonthly;

  /// No description provided for @paywallMonthlyPrice.
  ///
  /// In en, this message translates to:
  /// **'₺149'**
  String get paywallMonthlyPrice;

  /// No description provided for @paywallPerMonth.
  ///
  /// In en, this message translates to:
  /// **'/mo'**
  String get paywallPerMonth;

  /// No description provided for @paywallMonthlyNote.
  ///
  /// In en, this message translates to:
  /// **'Renews every month'**
  String get paywallMonthlyNote;

  /// No description provided for @paywallYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get paywallYearly;

  /// No description provided for @paywallYearlyPrice.
  ///
  /// In en, this message translates to:
  /// **'₺89'**
  String get paywallYearlyPrice;

  /// No description provided for @paywallYearlyNote.
  ///
  /// In en, this message translates to:
  /// **'Save 40% · ₺1,069/yr'**
  String get paywallYearlyNote;

  /// No description provided for @paywallPopular.
  ///
  /// In en, this message translates to:
  /// **'MOST POPULAR'**
  String get paywallPopular;

  /// No description provided for @paywallCta.
  ///
  /// In en, this message translates to:
  /// **'Go Pro'**
  String get paywallCta;

  /// No description provided for @paywallTrial.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime · 7 days free'**
  String get paywallTrial;

  /// No description provided for @paywallTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get paywallTerms;

  /// No description provided for @paywallPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get paywallPrivacy;

  /// No description provided for @paywallPackTitle.
  ///
  /// In en, this message translates to:
  /// **'One-time credits,\nno subscription needed.'**
  String get paywallPackTitle;

  /// No description provided for @paywallPackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Credits never expire — use them whenever. No subscription, no auto-renewal.'**
  String get paywallPackSubtitle;

  /// No description provided for @paywallPack10.
  ///
  /// In en, this message translates to:
  /// **'10 credits'**
  String get paywallPack10;

  /// No description provided for @paywallPack10Note.
  ///
  /// In en, this message translates to:
  /// **'≈ 10 songs · ₺9.9 / credit'**
  String get paywallPack10Note;

  /// No description provided for @paywallPack10Price.
  ///
  /// In en, this message translates to:
  /// **'₺99'**
  String get paywallPack10Price;

  /// No description provided for @paywallPack30.
  ///
  /// In en, this message translates to:
  /// **'30 credits'**
  String get paywallPack30;

  /// No description provided for @paywallPack30Note.
  ///
  /// In en, this message translates to:
  /// **'≈ 30 songs · ₺8.3 / credit · 16% off'**
  String get paywallPack30Note;

  /// No description provided for @paywallPack30Price.
  ///
  /// In en, this message translates to:
  /// **'₺249'**
  String get paywallPack30Price;

  /// No description provided for @paywallBestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get paywallBestValue;

  /// No description provided for @paywallPackNudge.
  ///
  /// In en, this message translates to:
  /// **'If you create a lot, the Yearly plan is far cheaper per credit.'**
  String get paywallPackNudge;

  /// No description provided for @paywallBuyPackCta.
  ///
  /// In en, this message translates to:
  /// **'Get {count} credits · {price}'**
  String paywallBuyPackCta(Object count, Object price);

  /// No description provided for @paywallPackFinePrint.
  ///
  /// In en, this message translates to:
  /// **'One-time payment · credits never expire'**
  String get paywallPackFinePrint;

  /// No description provided for @paywallProActive.
  ///
  /// In en, this message translates to:
  /// **'Pro is active.'**
  String get paywallProActive;

  /// No description provided for @paywallProActiveBody.
  ///
  /// In en, this message translates to:
  /// **'No more limits. Turn every vibe in your head into a song, instantly.'**
  String get paywallProActiveBody;

  /// No description provided for @paywallUnlimitedBadge.
  ///
  /// In en, this message translates to:
  /// **'Unlimited credits'**
  String get paywallUnlimitedBadge;

  /// No description provided for @paywallCreditsReady.
  ///
  /// In en, this message translates to:
  /// **'Your credits are ready.'**
  String get paywallCreditsReady;

  /// No description provided for @paywallCreditsReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Added to your account. Pick up right where you left off.'**
  String get paywallCreditsReadyBody;

  /// No description provided for @paywallCreditsBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} credits'**
  String paywallCreditsBadge(Object count);

  /// No description provided for @paywallStartCreating.
  ///
  /// In en, this message translates to:
  /// **'Start creating'**
  String get paywallStartCreating;

  /// No description provided for @paywallReceipt.
  ///
  /// In en, this message translates to:
  /// **'A receipt was sent to your email'**
  String get paywallReceipt;

  /// No description provided for @paywallPromoPrompt.
  ///
  /// In en, this message translates to:
  /// **'Have a promo code?'**
  String get paywallPromoPrompt;

  /// No description provided for @paywallPromoHint.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get paywallPromoHint;

  /// No description provided for @paywallPromoRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get paywallPromoRedeem;

  /// No description provided for @paywallPromoSuccessCredits.
  ///
  /// In en, this message translates to:
  /// **'{count} credits added.'**
  String paywallPromoSuccessCredits(Object count);

  /// No description provided for @paywallPromoSuccessPro.
  ///
  /// In en, this message translates to:
  /// **'{days} days of Pro unlocked.'**
  String paywallPromoSuccessPro(Object days);

  /// No description provided for @paywallPromoErrInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid code.'**
  String get paywallPromoErrInvalid;

  /// No description provided for @paywallPromoErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t exist.'**
  String get paywallPromoErrNotFound;

  /// No description provided for @paywallPromoErrExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired.'**
  String get paywallPromoErrExpired;

  /// No description provided for @paywallPromoErrExhausted.
  ///
  /// In en, this message translates to:
  /// **'This code has reached its limit.'**
  String get paywallPromoErrExhausted;

  /// No description provided for @paywallPromoErrUsed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already used this code.'**
  String get paywallPromoErrUsed;

  /// No description provided for @paywallPromoErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t redeem the code. Try again.'**
  String get paywallPromoErrGeneric;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get navCreate;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @moodChill.
  ///
  /// In en, this message translates to:
  /// **'chill'**
  String get moodChill;

  /// No description provided for @moodEnergetic.
  ///
  /// In en, this message translates to:
  /// **'energetic'**
  String get moodEnergetic;

  /// No description provided for @moodLofi.
  ///
  /// In en, this message translates to:
  /// **'lo-fi'**
  String get moodLofi;

  /// No description provided for @moodEpic.
  ///
  /// In en, this message translates to:
  /// **'epic'**
  String get moodEpic;

  /// No description provided for @moodRomantic.
  ///
  /// In en, this message translates to:
  /// **'romantic'**
  String get moodRomantic;

  /// No description provided for @inspiration1.
  ///
  /// In en, this message translates to:
  /// **'calm lo-fi piano for a rainy evening'**
  String get inspiration1;

  /// No description provided for @inspiration2.
  ///
  /// In en, this message translates to:
  /// **'energetic electronic beat for a morning run'**
  String get inspiration2;

  /// No description provided for @inspiration3.
  ///
  /// In en, this message translates to:
  /// **'dark synthwave for a late-night drive'**
  String get inspiration3;

  /// No description provided for @inspiration4.
  ///
  /// In en, this message translates to:
  /// **'soft lo-fi to focus while working'**
  String get inspiration4;

  /// No description provided for @inspiration5.
  ///
  /// In en, this message translates to:
  /// **'peaceful acoustic guitar by the sea'**
  String get inspiration5;

  /// No description provided for @inspiration6.
  ///
  /// In en, this message translates to:
  /// **'orchestral build-up for an epic film finale'**
  String get inspiration6;

  /// No description provided for @createTitle.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createTitle;

  /// No description provided for @createSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start from a blank canvas or a mood.'**
  String get createSubtitle;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved tracks yet. Your finished songs land here.'**
  String get libraryEmpty;

  /// No description provided for @libraryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryFilterAll;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoriteRemove;

  /// No description provided for @shareTrack.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareTrack;

  /// No description provided for @shareLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Share link copied'**
  String get shareLinkCopied;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share. Try again.'**
  String get shareFailed;

  /// No description provided for @sharedBadge.
  ///
  /// In en, this message translates to:
  /// **'Shared track'**
  String get sharedBadge;

  /// No description provided for @sharedNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Track not found'**
  String get sharedNotFoundTitle;

  /// No description provided for @sharedNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This share link is invalid or was removed.'**
  String get sharedNotFoundBody;

  /// No description provided for @sharedCtaTitle.
  ///
  /// In en, this message translates to:
  /// **'Make your own vibe'**
  String get sharedCtaTitle;

  /// No description provided for @sharedCtaButton.
  ///
  /// In en, this message translates to:
  /// **'Open vibecraft'**
  String get sharedCtaButton;

  /// No description provided for @challengeSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme of the day'**
  String get challengeSectionTitle;

  /// No description provided for @challengeTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to fill the prompt'**
  String get challengeTapHint;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuest;

  /// No description provided for @profileEditName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get profileEditName;

  /// No description provided for @profileEditNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileEditNameTitle;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Furkan'**
  String get profileNameHint;

  /// No description provided for @profileCreditsLabel.
  ///
  /// In en, this message translates to:
  /// **'Credits left'**
  String get profileCreditsLabel;

  /// No description provided for @profileCreationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Creations'**
  String get profileCreationsLabel;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @profileGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get profileGeneral;

  /// No description provided for @profileResetOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Reset onboarding'**
  String get profileResetOnboarding;

  /// No description provided for @profileResetOnboardingDesc.
  ///
  /// In en, this message translates to:
  /// **'Show the intro screens again'**
  String get profileResetOnboardingDesc;

  /// No description provided for @profileResetOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset onboarding?'**
  String get profileResetOnboardingTitle;

  /// No description provided for @profileResetOnboardingBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see the intro screens again the next time. Your tracks and credits stay untouched.'**
  String get profileResetOnboardingBody;

  /// No description provided for @profileResetOnboardingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get profileResetOnboardingConfirm;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please try again.'**
  String get networkError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFound;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
