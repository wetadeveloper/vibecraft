// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'vibecraft';

  @override
  String get tagline => 'Turn the vibe in your head into a song.';

  @override
  String get splashLoading => 'loading…';

  @override
  String get onbTitle1 => 'Write your idea,\nleave the rest to us';

  @override
  String get onbSubtitle1 =>
      'Describe the vibe in your head with a few words; AI turns it into a track you can actually listen to.';

  @override
  String get onbTitle2 => 'In minutes,\nyour own sound';

  @override
  String get onbSubtitle2 =>
      'No music theory needed. Generate, listen, love it and share with your friends.';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbNext => 'Continue';

  @override
  String get onbStart => 'Start';

  @override
  String get onbTypePhrase => 'a coastal road at sunset';

  @override
  String get onbTypingLabel => 'writing';

  @override
  String get onbComposingLabel => 'composing';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingWelcome => 'Welcome';

  @override
  String get homeHeadline => 'What shall we compose today?';

  @override
  String get homeHeadlineEmpty => 'Let\'s get started';

  @override
  String get promptHint => 'What kind of vibe do you want?';

  @override
  String get generate => 'Generate';

  @override
  String generateCost(int count) {
    return '$count credit';
  }

  @override
  String get creditsOut =>
      'You\'re out of credits. 3 free credits arrive tomorrow.';

  @override
  String get promptTooShort => 'Add a few more words to describe your vibe.';

  @override
  String get generationStarted => 'We started composing your track…';

  @override
  String get pushRationaleTitle => 'Get a ping when it\'s ready';

  @override
  String get pushRationaleBody =>
      'Composing takes a moment. Allow notifications and we\'ll let you know the instant your track is done — no need to wait on this screen.';

  @override
  String get pushRationaleAllow => 'Allow';

  @override
  String get pushRationaleDismiss => 'Not now';

  @override
  String get pushReadyForeground => '🎵 Your track is ready!';

  @override
  String get pushListenAction => 'Listen';

  @override
  String get yourCreations => 'Your creations';

  @override
  String get seeAll => 'See all';

  @override
  String get inspiration => 'Inspiration';

  @override
  String get composing => 'Composing…';

  @override
  String get generationFailed => 'Couldn\'t compose';

  @override
  String trackMeta(String mood, String duration) {
    return '$mood · $duration';
  }

  @override
  String get emptyTitle => 'No creations yet';

  @override
  String get emptyBody =>
      'Write your first vibe — like \"lo-fi on a rainy night\". Let the wave handle the rest.';

  @override
  String get emptyCta => 'Create your first song';

  @override
  String get upsellTitle => 'Generate without limits';

  @override
  String get upsellBody => 'Compose without waiting with vibecraft Pro.';

  @override
  String get buyCredits => 'Get credits';

  @override
  String get paywallRestore => 'Restore purchases';

  @override
  String get paywallCreditNote => 'You\'ve used your free credits';

  @override
  String get paywallTitle => 'Lift the limits,\nkeep creating.';

  @override
  String get paywallSubtitle =>
      'Your first tracks were great. With Pro your flow never stops — create as much as you like, no waiting.';

  @override
  String get paywallValueUnlimited => 'Unlimited generation';

  @override
  String get paywallValueUnlimitedNote =>
      'As many songs as you want, no counting credits';

  @override
  String get paywallValuePriority => 'Priority fast lane';

  @override
  String get paywallValuePriorityNote =>
      'Skip the queue — your track is ready first';

  @override
  String get paywallValueQuality => 'Longer, higher-quality tracks';

  @override
  String get paywallValueQualityNote => 'Studio quality, full-length songs';

  @override
  String get paywallValueCommercial => 'Commercial usage rights';

  @override
  String get paywallValueCommercialNote => 'Release the music you make, freely';

  @override
  String get paywallTabSubscription => 'Subscription';

  @override
  String get paywallTabCredits => 'Credit pack';

  @override
  String get paywallMonthly => 'Monthly';

  @override
  String get paywallMonthlyPrice => '₺149';

  @override
  String get paywallPerMonth => '/mo';

  @override
  String get paywallMonthlyNote => 'Renews every month';

  @override
  String get paywallYearly => 'Yearly';

  @override
  String get paywallYearlyPrice => '₺89';

  @override
  String get paywallYearlyNote => 'Save 40% · ₺1,069/yr';

  @override
  String get paywallPopular => 'MOST POPULAR';

  @override
  String get paywallCta => 'Go Pro';

  @override
  String get paywallTrial => 'Cancel anytime · 7 days free';

  @override
  String get paywallTerms => 'Terms';

  @override
  String get paywallPrivacy => 'Privacy';

  @override
  String get paywallPackTitle => 'One-time credits,\nno subscription needed.';

  @override
  String get paywallPackSubtitle =>
      'Credits never expire — use them whenever. No subscription, no auto-renewal.';

  @override
  String get paywallPack10 => '10 credits';

  @override
  String get paywallPack10Note => '≈ 10 songs · ₺9.9 / credit';

  @override
  String get paywallPack10Price => '₺99';

  @override
  String get paywallPack30 => '30 credits';

  @override
  String get paywallPack30Note => '≈ 30 songs · ₺8.3 / credit · 16% off';

  @override
  String get paywallPack30Price => '₺249';

  @override
  String get paywallBestValue => 'BEST VALUE';

  @override
  String get paywallPackNudge =>
      'If you create a lot, the Yearly plan is far cheaper per credit.';

  @override
  String paywallBuyPackCta(Object count, Object price) {
    return 'Get $count credits · $price';
  }

  @override
  String get paywallPackFinePrint => 'One-time payment · credits never expire';

  @override
  String get paywallProActive => 'Pro is active.';

  @override
  String get paywallProActiveBody =>
      'No more limits. Turn every vibe in your head into a song, instantly.';

  @override
  String get paywallUnlimitedBadge => 'Unlimited credits';

  @override
  String get paywallCreditsReady => 'Your credits are ready.';

  @override
  String get paywallCreditsReadyBody =>
      'Added to your account. Pick up right where you left off.';

  @override
  String paywallCreditsBadge(Object count) {
    return '$count credits';
  }

  @override
  String get paywallStartCreating => 'Start creating';

  @override
  String get paywallReceipt => 'A receipt was sent to your email';

  @override
  String get paywallPromoPrompt => 'Have a promo code?';

  @override
  String get paywallPromoHint => 'Enter code';

  @override
  String get paywallPromoRedeem => 'Redeem';

  @override
  String paywallPromoSuccessCredits(Object count) {
    return '$count credits added.';
  }

  @override
  String paywallPromoSuccessPro(Object days) {
    return '$days days of Pro unlocked.';
  }

  @override
  String get paywallPromoErrInvalid => 'Enter a valid code.';

  @override
  String get paywallPromoErrNotFound => 'This code doesn\'t exist.';

  @override
  String get paywallPromoErrExpired => 'This code has expired.';

  @override
  String get paywallPromoErrExhausted => 'This code has reached its limit.';

  @override
  String get paywallPromoErrUsed => 'You\'ve already used this code.';

  @override
  String get paywallPromoErrGeneric => 'Couldn\'t redeem the code. Try again.';

  @override
  String get navHome => 'Home';

  @override
  String get navCreate => 'Create';

  @override
  String get navLibrary => 'Library';

  @override
  String get navProfile => 'Profile';

  @override
  String get moodChill => 'chill';

  @override
  String get moodEnergetic => 'energetic';

  @override
  String get moodLofi => 'lo-fi';

  @override
  String get moodEpic => 'epic';

  @override
  String get moodRomantic => 'romantic';

  @override
  String get inspiration1 => 'calm lo-fi piano for a rainy evening';

  @override
  String get inspiration2 => 'energetic electronic beat for a morning run';

  @override
  String get inspiration3 => 'dark synthwave for a late-night drive';

  @override
  String get inspiration4 => 'soft lo-fi to focus while working';

  @override
  String get inspiration5 => 'peaceful acoustic guitar by the sea';

  @override
  String get inspiration6 => 'orchestral build-up for an epic film finale';

  @override
  String get createTitle => 'Create';

  @override
  String get createSubtitle => 'Start from a blank canvas or a mood.';

  @override
  String get libraryTitle => 'Library';

  @override
  String get libraryEmpty =>
      'No saved tracks yet. Your finished songs land here.';

  @override
  String get libraryFilterAll => 'All';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get shareTrack => 'Share';

  @override
  String get shareLinkCopied => 'Share link copied';

  @override
  String get shareFailed => 'Couldn\'t share. Try again.';

  @override
  String get sharedBadge => 'Shared track';

  @override
  String get sharedNotFoundTitle => 'Track not found';

  @override
  String get sharedNotFoundBody => 'This share link is invalid or was removed.';

  @override
  String get sharedCtaTitle => 'Make your own vibe';

  @override
  String get sharedCtaButton => 'Open vibecraft';

  @override
  String get challengeSectionTitle => 'Theme of the day';

  @override
  String get challengeTapHint => 'Tap to fill the prompt';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileGuest => 'Guest';

  @override
  String get profileEditName => 'Edit name';

  @override
  String get profileEditNameTitle => 'Your name';

  @override
  String get profileNameHint => 'e.g. Furkan';

  @override
  String get profileCreditsLabel => 'Credits left';

  @override
  String get profileCreationsLabel => 'Creations';

  @override
  String get profileAppearance => 'Appearance';

  @override
  String get profileLanguage => 'Language';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get profileGeneral => 'General';

  @override
  String get profileResetOnboarding => 'Reset onboarding';

  @override
  String get profileResetOnboardingDesc => 'Show the intro screens again';

  @override
  String get profileResetOnboardingTitle => 'Reset onboarding?';

  @override
  String get profileResetOnboardingBody =>
      'You\'ll see the intro screens again the next time. Your tracks and credits stay untouched.';

  @override
  String get profileResetOnboardingConfirm => 'Reset';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Something went wrong';

  @override
  String get networkError => 'No internet connection. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get close => 'Close';

  @override
  String get settings => 'Settings';

  @override
  String get noItemsFound => 'No items found';
}
