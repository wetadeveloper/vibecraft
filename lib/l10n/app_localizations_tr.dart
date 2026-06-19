// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'vibecraft';

  @override
  String get tagline => 'Aklındaki vibe\'ı şarkıya çevir.';

  @override
  String get splashLoading => 'yükleniyor…';

  @override
  String get onbTitle1 => 'Fikrini yaz,\ngerisini bize bırak';

  @override
  String get onbSubtitle1 =>
      'Aklındaki vibe\'ı birkaç kelimeyle anlat; yapay zeka onu dinlenebilir bir parçaya dönüştürsün.';

  @override
  String get onbTitle2 => 'Dakikalar içinde,\nsenin sesin';

  @override
  String get onbSubtitle2 =>
      'Nota bilgisi gerekmez. Üret, dinle, beğen ve arkadaşlarınla paylaş.';

  @override
  String get onbSkip => 'Atla';

  @override
  String get onbNext => 'Devam';

  @override
  String get onbStart => 'Başla';

  @override
  String get onbTypePhrase => 'gün batımında sahil yolu';

  @override
  String get onbTypingLabel => 'yazılıyor';

  @override
  String get onbComposingLabel => 'besteleniyor';

  @override
  String get greetingMorning => 'Günaydın';

  @override
  String get greetingAfternoon => 'İyi günler';

  @override
  String get greetingEvening => 'İyi akşamlar';

  @override
  String get greetingWelcome => 'Hoş geldin';

  @override
  String get homeHeadline => 'Bugün ne besteleyelim?';

  @override
  String get homeHeadlineEmpty => 'Hadi başlayalım';

  @override
  String get promptHint => 'Nasıl bir vibe istiyorsun?';

  @override
  String get generate => 'Üret';

  @override
  String generateCost(int count) {
    return '$count kredi';
  }

  @override
  String get creditsOut =>
      'Kredilerin bitti. Yarın 3 ücretsiz kredi yüklenecek.';

  @override
  String get promptTooShort =>
      'Vibe\'ını anlatmak için birkaç kelime daha ekle.';

  @override
  String get generationStarted => 'Parçanı bestelemeye başladık…';

  @override
  String get pushRationaleTitle => 'Hazır olunca haber verelim';

  @override
  String get pushRationaleBody =>
      'Besteleme biraz sürer. Bildirimlere izin ver, parçan biter bitmez sana haber verelim — bu ekranda beklemene gerek kalmasın.';

  @override
  String get pushRationaleAllow => 'İzin ver';

  @override
  String get pushRationaleDismiss => 'Şimdi değil';

  @override
  String get pushReadyForeground => '🎵 Şarkın hazır!';

  @override
  String get pushListenAction => 'Dinle';

  @override
  String get yourCreations => 'Üretimlerin';

  @override
  String get seeAll => 'Tümü';

  @override
  String get inspiration => 'İlham';

  @override
  String get composing => 'Besteleniyor…';

  @override
  String get generationFailed => 'Üretilemedi';

  @override
  String trackMeta(String mood, String duration) {
    return '$mood · $duration';
  }

  @override
  String get emptyTitle => 'Henüz üretimin yok';

  @override
  String get emptyBody =>
      'Aklındaki ilk vibe\'ı yaz — \"yağmurlu bir gecede lo-fi\" gibi. Gerisini dalga halletsin.';

  @override
  String get emptyCta => 'İlk şarkını üret';

  @override
  String get upsellTitle => 'Sınırsız üret';

  @override
  String get upsellBody => 'vibecraft Pro ile beklemeden beste yap.';

  @override
  String get buyCredits => 'Kredi al';

  @override
  String get paywallRestore => 'Satın alımları geri yükle';

  @override
  String get paywallCreditNote => 'Ücretsiz kredilerini kullandın';

  @override
  String get paywallTitle => 'Sınırların kalksın,\nüretmeye devam et.';

  @override
  String get paywallSubtitle =>
      'İlk şarkıların harikaydı. Pro ile akışını hiç durdurma — beklemeden, dilediğin kadar üret.';

  @override
  String get paywallValueUnlimited => 'Sınırsız üretim';

  @override
  String get paywallValueUnlimitedNote =>
      'Kredi saymadan dilediğin kadar şarkı';

  @override
  String get paywallValuePriority => 'Öncelikli hızlı kuyruk';

  @override
  String get paywallValuePriorityNote =>
      'Sıranı bekleme, parçan önce hazır olsun';

  @override
  String get paywallValueQuality => 'Daha uzun, yüksek kaliteli parçalar';

  @override
  String get paywallValueQualityNote =>
      'Stüdyo kalitesi, tam uzunlukta şarkılar';

  @override
  String get paywallValueCommercial => 'Ticari kullanım hakkı';

  @override
  String get paywallValueCommercialNote => 'Ürettiğin müziği özgürce yayınla';

  @override
  String get paywallTabSubscription => 'Abonelik';

  @override
  String get paywallTabCredits => 'Kredi paketi';

  @override
  String get paywallMonthly => 'Aylık';

  @override
  String get paywallMonthlyPrice => '₺149';

  @override
  String get paywallPerMonth => '/ay';

  @override
  String get paywallMonthlyNote => 'Her ay yenilenir';

  @override
  String get paywallYearly => 'Yıllık';

  @override
  String get paywallYearlyPrice => '₺89';

  @override
  String get paywallYearlyNote => '%40 tasarruf · ₺1.069/yıl';

  @override
  String get paywallPopular => 'EN POPÜLER';

  @override
  String get paywallCta => 'Pro\'ya Geç';

  @override
  String get paywallTrial => 'İstediğin an iptal et · 7 gün ücretsiz';

  @override
  String get paywallTerms => 'Şartlar';

  @override
  String get paywallPrivacy => 'Gizlilik';

  @override
  String get paywallPackTitle => 'Tek seferlik kredi,\nabonelik istemiyorsan.';

  @override
  String get paywallPackSubtitle =>
      'Krediler süresizdir — istediğinde kullan. Abonelik yok, otomatik yenileme yok.';

  @override
  String get paywallPack10 => '10 kredi';

  @override
  String get paywallPack10Note => '≈ 10 şarkı · ₺9,9 / kredi';

  @override
  String get paywallPack10Price => '₺99';

  @override
  String get paywallPack30 => '30 kredi';

  @override
  String get paywallPack30Note => '≈ 30 şarkı · ₺8,3 / kredi · %16 ucuz';

  @override
  String get paywallPack30Price => '₺249';

  @override
  String get paywallBestValue => 'EN AVANTAJLI';

  @override
  String get paywallPackNudge =>
      'Çok üretiyorsan Yıllık abonelik kredi başına çok daha hesaplı.';

  @override
  String paywallBuyPackCta(Object count, Object price) {
    return '$count krediyi al · $price';
  }

  @override
  String get paywallPackFinePrint => 'Tek seferlik ödeme · krediler süresizdir';

  @override
  String get paywallProActive => 'Pro aktif.';

  @override
  String get paywallProActiveBody =>
      'Artık sınır yok. Aklındaki her vibe\'ı, beklemeden şarkıya çevirebilirsin.';

  @override
  String get paywallUnlimitedBadge => 'Sınırsız kredi';

  @override
  String get paywallCreditsReady => 'Kredilerin hazır.';

  @override
  String get paywallCreditsReadyBody =>
      'Hesabına eklendi. Kaldığın yerden üretmeye devam et.';

  @override
  String paywallCreditsBadge(Object count) {
    return '$count kredi';
  }

  @override
  String get paywallStartCreating => 'Üretmeye başla';

  @override
  String get paywallReceipt => 'Makbuzun e-postana gönderildi';

  @override
  String get paywallPromoPrompt => 'Promosyon kodun mu var?';

  @override
  String get paywallPromoHint => 'Kodu gir';

  @override
  String get paywallPromoRedeem => 'Kullan';

  @override
  String paywallPromoSuccessCredits(Object count) {
    return '$count kredi eklendi.';
  }

  @override
  String paywallPromoSuccessPro(Object days) {
    return '$days günlük Pro tanımlandı.';
  }

  @override
  String get paywallPromoErrInvalid => 'Geçerli bir kod gir.';

  @override
  String get paywallPromoErrNotFound => 'Böyle bir kod yok.';

  @override
  String get paywallPromoErrExpired => 'Bu kodun süresi dolmuş.';

  @override
  String get paywallPromoErrExhausted => 'Bu kod kullanım limitine ulaştı.';

  @override
  String get paywallPromoErrUsed => 'Bu kodu zaten kullandın.';

  @override
  String get paywallPromoErrGeneric => 'Kod kullanılamadı. Tekrar dene.';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navCreate => 'Oluştur';

  @override
  String get navLibrary => 'Kütüphane';

  @override
  String get navProfile => 'Profil';

  @override
  String get moodChill => 'chill';

  @override
  String get moodEnergetic => 'energetic';

  @override
  String get moodLofi => 'lo-fi';

  @override
  String get moodEpic => 'epik';

  @override
  String get moodRomantic => 'romantik';

  @override
  String get inspiration1 => 'yağmurlu bir akşam için sakin lo-fi piyano';

  @override
  String get inspiration2 => 'sabah koşusuna enerjik elektronik beat';

  @override
  String get inspiration3 => 'gece sürüşü için karanlık synthwave';

  @override
  String get inspiration4 => 'çalışırken odaklanmak için yumuşak lo-fi';

  @override
  String get inspiration5 => 'deniz kenarında huzurlu akustik gitar';

  @override
  String get inspiration6 => 'epik bir film finali için orkestral yükseliş';

  @override
  String get createTitle => 'Oluştur';

  @override
  String get createSubtitle => 'Boş bir tuvalden ya da bir mood\'dan başla.';

  @override
  String get libraryTitle => 'Kütüphane';

  @override
  String get libraryEmpty =>
      'Henüz kayıtlı parçan yok. Biten şarkıların burada birikir.';

  @override
  String get libraryFilterAll => 'Tümü';

  @override
  String get favoriteAdd => 'Favorilere ekle';

  @override
  String get favoriteRemove => 'Favorilerden çıkar';

  @override
  String get shareTrack => 'Paylaş';

  @override
  String get shareLinkCopied => 'Paylaşım linki kopyalandı';

  @override
  String get shareFailed => 'Paylaşılamadı. Tekrar dene.';

  @override
  String get sharedBadge => 'Paylaşılan parça';

  @override
  String get sharedNotFoundTitle => 'Parça bulunamadı';

  @override
  String get sharedNotFoundBody =>
      'Bu paylaşım linki geçersiz ya da kaldırılmış.';

  @override
  String get sharedCtaTitle => 'Sen de kendi vibe\'ını yap';

  @override
  String get sharedCtaButton => 'vibecraft\'ı aç';

  @override
  String get challengeSectionTitle => 'Günün teması';

  @override
  String get challengeTapHint => 'Dokun, prompt\'u doldur';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileGuest => 'Misafir';

  @override
  String get profileEditName => 'Adı düzenle';

  @override
  String get profileEditNameTitle => 'Adın';

  @override
  String get profileNameHint => 'örn. Furkan';

  @override
  String get profileCreditsLabel => 'Kalan kredi';

  @override
  String get profileCreationsLabel => 'Üretim';

  @override
  String get profileAppearance => 'Görünüm';

  @override
  String get profileLanguage => 'Dil';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get profileGeneral => 'Genel';

  @override
  String get profileResetOnboarding => 'Tanıtımı sıfırla';

  @override
  String get profileResetOnboardingDesc => 'Tanıtım ekranlarını yeniden gör';

  @override
  String get profileResetOnboardingTitle => 'Tanıtım sıfırlansın mı?';

  @override
  String get profileResetOnboardingBody =>
      'Bir sonraki açılışta tanıtım ekranlarını tekrar göreceksin. Parçaların ve kredilerin olduğu gibi kalır.';

  @override
  String get profileResetOnboardingConfirm => 'Sıfırla';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get error => 'Bir hata oluştu';

  @override
  String get networkError => 'İnternet bağlantınızı kontrol edin.';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get cancel => 'İptal';

  @override
  String get confirm => 'Onayla';

  @override
  String get save => 'Kaydet';

  @override
  String get delete => 'Sil';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get close => 'Kapat';

  @override
  String get settings => 'Ayarlar';

  @override
  String get noItemsFound => 'Öğe bulunamadı';
}
