import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/extensions/context_extensions.dart';
import '../../domain/entities/promo_reward.dart';
import '../../l10n/app_localizations.dart';
import '../studio/studio_cubit.dart';

/// Paywall — "Pro'ya Geç" (MASTER_PLAN §1.3 screen 5, T3).
///
/// Opens when free credits run out (Home upsell). Two offers behind one tabbed
/// surface — a Pro subscription and one-off credit packs — plus a success state.
/// The close button is always reachable: the user is never trapped. Mock upgrade
/// only (real payment is out of scope); the entitlement flows through
/// [StudioCubit] into the live profile.
///
/// Pushed as a full-screen route, so closing simply pops back to where the user
/// was. Colours come only from `context.vibe`, so the dark variant is automatic.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

enum _Tab { subscription, credits }

enum _Plan { monthly, yearly }

enum _Pack { ten, thirty }

enum _Result { none, pro, credits }

class _PaywallScreenState extends State<PaywallScreen> {
  _Tab _tab = _Tab.subscription;
  _Plan _plan = _Plan.yearly; // yearly is the highlighted default (design 01)
  _Pack _pack = _Pack.thirty; // best-value default (design 02)
  _Result _result = _Result.none;
  bool _busy = false;
  // Credits granted for the success badge — a pack purchase or a promo code.
  int _resultCredits = 0;

  int get _packCount => _pack == _Pack.ten ? 10 : 30;

  Future<void> _purchase() async {
    if (_busy) return;
    setState(() => _busy = true);
    final studio = context.read<StudioCubit>();
    if (_tab == _Tab.subscription) {
      await studio.goPro();
      if (mounted) setState(() => _result = _Result.pro);
    } else {
      await studio.addCredits(_packCount);
      if (mounted) {
        setState(() {
          _resultCredits = _packCount;
          _result = _Result.credits;
        });
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  /// Redeem a promo code (K12.3). On success, route into the same success
  /// surface as a purchase; on failure, surface the localized reason inline.
  Future<void> _redeemPromo(String code) async {
    final studio = context.read<StudioCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final reward = await studio.redeemPromoCode(code);
      if (!mounted) return;
      setState(() {
        if (reward.isPro) {
          _result = _Result.pro;
        } else {
          _resultCredits = reward.credits;
          _result = _Result.credits;
        }
      });
    } on PromoException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(_promoError(l10n, e.failure))),
      );
    }
  }

  String _promoError(AppLocalizations l10n, PromoFailure f) => switch (f) {
    PromoFailure.invalidCode => l10n.paywallPromoErrInvalid,
    PromoFailure.notFound => l10n.paywallPromoErrNotFound,
    PromoFailure.expired => l10n.paywallPromoErrExpired,
    PromoFailure.exhausted => l10n.paywallPromoErrExhausted,
    PromoFailure.alreadyRedeemed => l10n.paywallPromoErrUsed,
    PromoFailure.unknown => l10n.paywallPromoErrGeneric,
  };

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Scaffold(
      backgroundColor: v.bg,
      body: SafeArea(
        child: _result == _Result.none ? _buildOffer(context) : _buildSuccess(context),
      ),
    );
  }

  // ── offer (subscription / credit-pack) ──────────────────────────────────────

  Widget _buildOffer(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    final isSub = _tab == _Tab.subscription;
    return Column(
      children: [
        _Header(onClose: () => Navigator.of(context).pop()),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 6, 22, 8),
            children: [
              if (isSub) ...[
                _CreditNote(text: l10n.paywallCreditNote),
                const SizedBox(height: 16),
              ],
              SizedBox(height: 32, child: _FlowWave(color: v.primary, seed: isSub ? 12 : 18)),
              const SizedBox(height: 14),
              Text(
                isSub ? l10n.paywallTitle : l10n.paywallPackTitle,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                isSub ? l10n.paywallSubtitle : l10n.paywallPackSubtitle,
                style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted),
              ),
              if (isSub) ...[
                const SizedBox(height: 18),
                _ValueRow(icon: Icons.all_inclusive_rounded, title: l10n.paywallValueUnlimited, note: l10n.paywallValueUnlimitedNote),
                _ValueRow(icon: Icons.bolt_rounded, title: l10n.paywallValuePriority, note: l10n.paywallValuePriorityNote),
                _ValueRow(icon: Icons.graphic_eq_rounded, title: l10n.paywallValueQuality, note: l10n.paywallValueQualityNote),
                _ValueRow(icon: Icons.verified_user_rounded, title: l10n.paywallValueCommercial, note: l10n.paywallValueCommercialNote),
              ],
              const SizedBox(height: 20),
              _TabSwitch(
                tab: _tab,
                onChanged: (t) => setState(() => _tab = t),
              ),
              const SizedBox(height: 12),
              if (isSub) _planCards(context) else _packCards(context),
              if (!isSub) ...[
                const SizedBox(height: 16),
                _PackNudge(text: l10n.paywallPackNudge),
              ],
              const SizedBox(height: 18),
              _PromoSection(onRedeem: _redeemPromo),
            ],
          ),
        ),
        _Footer(
          label: isSub
              ? l10n.paywallCta
              : l10n.paywallBuyPackCta(
                  _packCount,
                  _pack == _Pack.ten ? l10n.paywallPack10Price : l10n.paywallPack30Price,
                ),
          icon: isSub ? Icons.auto_awesome_rounded : null,
          finePrint: isSub ? l10n.paywallTrial : l10n.paywallPackFinePrint,
          busy: _busy,
          onTap: _purchase,
        ),
      ],
    );
  }

  Widget _planCards(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _PlanCard(
            title: l10n.paywallMonthly,
            price: l10n.paywallMonthlyPrice,
            per: l10n.paywallPerMonth,
            note: l10n.paywallMonthlyNote,
            selected: _plan == _Plan.monthly,
            onTap: () => setState(() => _plan = _Plan.monthly),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: _PlanCard(
            title: l10n.paywallYearly,
            price: l10n.paywallYearlyPrice,
            per: l10n.paywallPerMonth,
            note: l10n.paywallYearlyNote,
            badge: l10n.paywallPopular,
            highlightNote: true,
            selected: _plan == _Plan.yearly,
            onTap: () => setState(() => _plan = _Plan.yearly),
          ),
        ),
      ],
    );
  }

  Widget _packCards(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        _PackCard(
          title: l10n.paywallPack10,
          note: l10n.paywallPack10Note,
          price: l10n.paywallPack10Price,
          selected: _pack == _Pack.ten,
          onTap: () => setState(() => _pack = _Pack.ten),
        ),
        const SizedBox(height: 12),
        _PackCard(
          title: l10n.paywallPack30,
          note: l10n.paywallPack30Note,
          price: l10n.paywallPack30Price,
          badge: l10n.paywallBestValue,
          selected: _pack == _Pack.thirty,
          onTap: () => setState(() => _pack = _Pack.thirty),
        ),
      ],
    );
  }

  // ── success (Pro active / credits added) ─────────────────────────────────────

  Widget _buildSuccess(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    final isPro = _result == _Result.pro;
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Medallion(icon: isPro ? Icons.auto_awesome_rounded : Icons.bolt_rounded),
                const SizedBox(height: 26),
                SizedBox(width: 240, height: 48, child: _FlowWave(color: v.primary, seed: 41, layers: 3)),
                const SizedBox(height: 24),
                Text(
                  isPro ? l10n.paywallProActive : l10n.paywallCreditsReady,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 11),
                Text(
                  isPro ? l10n.paywallProActiveBody : l10n.paywallCreditsReadyBody,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyLarge?.copyWith(color: v.textMuted),
                ),
                const SizedBox(height: 24),
                _ResultBadge(
                  icon: isPro ? Icons.all_inclusive_rounded : Icons.bolt_rounded,
                  label: isPro ? l10n.paywallUnlimitedBadge : l10n.paywallCreditsBadge(_resultCredits),
                ),
              ],
            ),
          ),
        ),
        _Footer(
          label: l10n.paywallStartCreating,
          trailingIcon: Icons.arrow_forward_rounded,
          finePrint: l10n.paywallReceipt,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

// ── pieces ─────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Semantics(
            button: true,
            label: MaterialLocalizations.of(context).closeButtonTooltip,
            child: InkWell(
              onTap: onClose,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: v.surface,
                  border: Border.all(color: v.border),
                ),
                child: Icon(Icons.close_rounded, size: 20, color: v.text),
              ),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: Text(
              l10n.paywallRestore,
              style: context.textTheme.labelLarge?.copyWith(color: v.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditNote extends StatelessWidget {
  const _CreditNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.fromLTRB(9, 6, 12, 6),
        decoration: BoxDecoration(
          color: v.primaryWash(0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: v.primary.withValues(alpha: 0.26)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 15, color: v.primary),
            const SizedBox(width: 7),
            Text(
              text,
              style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.icon, required this.title, required this.note});
  final IconData icon;
  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: v.primaryWash(0.13),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 20, color: v.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 1),
                Text(note,
                    style: context.textTheme.bodySmall?.copyWith(color: v.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabSwitch extends StatelessWidget {
  const _TabSwitch({required this.tab, required this.onChanged});
  final _Tab tab;
  final ValueChanged<_Tab> onChanged;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: v.surface2,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _segment(context, l10n.paywallTabSubscription, tab == _Tab.subscription, () => onChanged(_Tab.subscription)),
          _segment(context, l10n.paywallTabCredits, tab == _Tab.credits, () => onChanged(_Tab.credits)),
        ],
      ),
    );
  }

  Widget _segment(BuildContext context, String label, bool active, VoidCallback onTap) {
    final v = context.vibe;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? v.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: context.textTheme.labelLarge?.copyWith(
              color: active ? v.text : v.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.per,
    required this.note,
    required this.selected,
    required this.onTap,
    this.badge,
    this.highlightNote = false,
  });

  final String title;
  final String price;
  final String per;
  final String note;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;
  final bool highlightNote;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: badge == null ? EdgeInsets.zero : const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
        decoration: BoxDecoration(
          color: selected ? v.primaryWash(0.07) : v.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? v.primary : v.border,
            width: 1.5,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(title,
                          style: context.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: selected ? v.text : v.textMuted,
                          )),
                    ),
                    _RadioDot(selected: selected),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(price,
                        style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(width: 3),
                    Text(per, style: context.textTheme.labelMedium?.copyWith(color: v.textMuted)),
                  ],
                ),
                const SizedBox(height: 5),
                Text(note,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: highlightNote ? v.text : v.textMuted,
                      fontWeight: highlightNote ? FontWeight.w600 : FontWeight.w400,
                    )),
              ],
            ),
            if (badge != null)
              Positioned(
                top: -16,
                left: 0,
                right: 0,
                child: Center(child: _Badge(label: badge!)),
              ),
          ],
        ),
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  const _PackCard({
    required this.title,
    required this.note,
    required this.price,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String note;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        // Leave headroom above the card so a floating badge sits clear of the
        // card above instead of crowding the icon / subtitle inside.
        margin: badge == null ? EdgeInsets.zero : const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? v.primaryWash(0.07) : v.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? v.primary : v.border, width: 1.5),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? v.primary : v.primaryWash(0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(Icons.auto_awesome_rounded,
                      size: 22, color: selected ? v.onPrimary : v.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(note,
                          style: context.textTheme.bodySmall?.copyWith(
                            // Best-value note reads at full strength (design).
                            color: badge != null ? v.text : v.textMuted,
                          )),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(price,
                        style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    _RadioDot(selected: selected),
                  ],
                ),
              ],
            ),
            // Float fully above the icon row (badge height ≈ 24) and indent it,
            // mirroring the design's `top:-11px; left:18px`.
            if (badge != null)
              Positioned(top: -26, left: 12, child: _Badge(label: badge!)),
          ],
        ),
      ),
    );
  }
}

class _PackNudge extends StatelessWidget {
  const _PackNudge({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: v.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: v.border),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: v.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: context.textTheme.bodySmall?.copyWith(color: v.textMuted)),
          ),
        ],
      ),
    );
  }
}

/// Promo-code entry (K12.3). Collapsed to a quiet link by default so it never
/// competes with the offers; expands to a code field + redeem button. Owns its
/// own controller and busy state; redemption itself lives in the parent.
class _PromoSection extends StatefulWidget {
  const _PromoSection({required this.onRedeem});
  final Future<void> Function(String code) onRedeem;

  @override
  State<_PromoSection> createState() => _PromoSectionState();
}

class _PromoSectionState extends State<_PromoSection> {
  final _controller = TextEditingController();
  bool _open = false;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _controller.text.trim();
    if (code.isEmpty || _busy) return;
    setState(() => _busy = true);
    await widget.onRedeem(code);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;

    if (!_open) {
      return Center(
        child: TextButton.icon(
          onPressed: () => setState(() => _open = true),
          icon: Icon(Icons.redeem_rounded, size: 18, color: v.textMuted),
          label: Text(
            l10n.paywallPromoPrompt,
            style: context.textTheme.labelLarge?.copyWith(color: v.textMuted),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: v.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: v.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: true,
              enabled: !_busy,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: l10n.paywallPromoHint,
                hintStyle: context.textTheme.bodyMedium?.copyWith(
                  color: v.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 40,
            child: FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: v.primary,
                foregroundColor: v.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: v.onPrimary,
                      ),
                    )
                  : Text(
                      l10n.paywallPromoRedeem,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.label,
    required this.finePrint,
    required this.onTap,
    this.icon,
    this.trailingIcon,
    this.busy = false,
  });

  final String label;
  final String finePrint;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: busy ? null : onTap,
              style: FilledButton.styleFrom(
                backgroundColor: v.primary,
                foregroundColor: v.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: busy
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: v.onPrimary),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
                        Flexible(
                          child: Text(
                            label,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16.5),
                          ),
                        ),
                        if (trailingIcon != null) ...[const SizedBox(width: 8), Icon(trailingIcon, size: 18)],
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 11),
          Text(
            finePrint,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(color: v.textMuted),
          ),
        ],
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? v.primary : Colors.transparent,
        border: selected ? null : Border.all(color: v.border, width: 2),
      ),
      child: selected ? Icon(Icons.check_rounded, size: 13, color: v.onPrimary) : null,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: v.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: context.textTheme.labelSmall?.copyWith(
          color: v.onPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _ResultBadge extends StatelessWidget {
  const _ResultBadge({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 16, 9),
      decoration: BoxDecoration(
        color: v.primaryWash(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: v.primary.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: v.primary),
          const SizedBox(width: 8),
          Text(label,
              style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Medallion extends StatelessWidget {
  const _Medallion({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    return Container(
      width: 108,
      height: 108,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: v.primaryWash(0.14)),
      child: Container(
        width: 80,
        height: 80,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: v.primary,
          boxShadow: [
            BoxShadow(
              color: v.primary.withValues(alpha: 0.45),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Icon(icon, size: 40, color: v.onPrimary),
      ),
    );
  }
}

/// The signature "vibe flow" — overlapping silky sine ribbons that fade in/out
/// at both ends (mirrors the design's `flowSvg`). No bars/peaks/zigzag.
class _FlowWave extends StatelessWidget {
  const _FlowWave({required this.color, this.seed = 7, this.layers = 3});
  final Color color;
  final int seed;
  final int layers;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _FlowWavePainter(color: color, seed: seed, layers: layers),
    );
  }
}

class _FlowWavePainter extends CustomPainter {
  _FlowWavePainter({required this.color, required this.seed, required this.layers});
  final Color color;
  final int seed;
  final int layers;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, mid = h / 2;
    const n = 90;
    for (var l = 0; l < layers; l++) {
      final amp = (h * 0.30) * (1 - l * 0.16);
      final f1 = 1.05 + l * 0.22, f2 = 2.2 + l * 0.4;
      final ph = seed * 0.7 + l * 1.35;
      final yoff = (l - (layers - 1) / 2) * (h * 0.05);
      final path = Path();
      for (var i = 0; i <= n; i++) {
        final t = i / n, x = w * t;
        final env = math.sin(math.pi * t);
        final y = mid +
            yoff +
            env *
                (amp * math.sin(2 * math.pi * f1 * t + ph) +
                    amp * 0.34 * math.sin(2 * math.pi * f2 * t + ph * 1.6));
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: (0.92 - l * 0.27).clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 * (1 - l * 0.13)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_FlowWavePainter old) =>
      old.color != color || old.seed != seed || old.layers != layers;
}
