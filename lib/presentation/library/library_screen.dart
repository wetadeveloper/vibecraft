import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/extensions/context_extensions.dart';
import '../../domain/entities/mood.dart';
import '../common/mood_x.dart';
import '../home/widgets/home_widgets.dart';
import '../studio/studio_cubit.dart';

/// Library — the user's finished tracks (MASTER_PLAN K8). Grid of ready
/// generations with a mood filter; tap a card to play. Source of truth is
/// [StudioState.readyTracks].
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  Mood? _filter; // null = all

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<StudioCubit, StudioState>(
      builder: (context, state) {
        final all = state.readyTracks;
        final tracks = _filter == null
            ? all
            : all.where((g) => g.mood == _filter).toList(growable: false);

        return SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(l10n.libraryTitle,
                      style: context.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ),
              ),
              if (all.isNotEmpty)
                SliverToBoxAdapter(
                  child: _FilterBar(
                    selected: _filter,
                    onSelect: (m) => setState(() => _filter = m),
                  ),
                ),
              if (tracks.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _LibraryEmpty(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => GenerationCard(gen: tracks[i], width: double.infinity),
                      childCount: tracks.length,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
            ],
          ),
        );
      },
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelect});
  final Mood? selected;
  final ValueChanged<Mood?> onSelect;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    final items = <(Mood?, String)>[
      (null, l10n.libraryFilterAll),
      for (final m in Mood.values) (m, m.label(l10n)),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (mood, label) = items[i];
          final active = mood == selected;
          return GestureDetector(
            onTap: () => onSelect(mood),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: active ? v.primary : v.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: active ? v.primary : v.border),
              ),
              child: Text(
                label,
                style: context.textTheme.labelLarge?.copyWith(
                  color: active ? v.onPrimary : v.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LibraryEmpty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_music_outlined, size: 40, color: v.textMuted),
          const SizedBox(height: 14),
          Text(
            l10n.libraryEmpty,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(color: v.textMuted),
          ),
        ],
      ),
    );
  }
}
