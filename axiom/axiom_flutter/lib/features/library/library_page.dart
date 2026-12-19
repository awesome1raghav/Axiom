import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../app/tokens.dart';
import '../../core/providers.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/axiom_icons.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/cards.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';

/// Holds the search text and category while the tab stays alive.
final _queryProvider = NotifierProvider<_QueryController, ReferenceQuery>(
  _QueryController.new,
);

class _QueryController extends Notifier<ReferenceQuery> {
  @override
  ReferenceQuery build() => ReferenceQuery.all;

  void setText(String value) =>
      state = ReferenceQuery(text: value, category: state.category);

  void setCategory(String? value) =>
      state = ReferenceQuery(text: state.text, category: value);
}

/// F07 — Library.
///
/// The catalogue of objects this build knows about, including the ones it
/// knows about but cannot open. Entries carry their availability on the
/// face, so nothing is discovered only after a tap.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ax.text;
    final query = ref.watch(_queryProvider);
    final references = ref.watch(referenceListProvider(query));
    final categories = ref.watch(referenceCategoriesProvider);
    final gutter = AxiomSpace.gutter(MediaQuery.sizeOf(context).width);

    return AxiomScaffold(
      topBar: const AxiomTopBar(title: 'Library'),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              AxiomSpace.md,
              gutter,
              AxiomSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AxiomTextField(
                  controller: _search,
                  hint: 'Search references',
                  glyph: AxiomGlyph.search,
                  semanticLabel: 'Search the reference library',
                  onChanged: ref.read(_queryProvider.notifier).setText,
                ),
                if (categories.value case final list? when list.isNotEmpty) ...[
                  const SizedBox(height: AxiomSpace.md),
                  AxiomChoiceChips(
                    options: list,
                    selected: query.category,
                    onSelect: ref.read(_queryProvider.notifier).setCategory,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: switch (references) {
              AsyncError(:final error) => InlineError(
                message: messageFor(error),
                onRetry: () => ref.invalidate(referenceListProvider(query)),
              ),
              AsyncLoading() => const LoadingState(
                label: 'Reading the catalogue',
              ),
              AsyncValue(:final value?) when value.isEmpty => EmptyState(
                glyph: AxiomGlyph.search,
                title: 'Nothing matches',
                body:
                    'No reference in this build matches what you typed. The '
                    'catalogue is small and made of samples.',
                actionLabel: 'Clear the search',
                onAction: () {
                  _search.clear();
                  ref.read(_queryProvider.notifier).setText('');
                  ref.read(_queryProvider.notifier).setCategory(null);
                },
              ),
              AsyncValue(:final value?) => ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  0,
                  gutter,
                  gutter,
                ),
                itemCount: value.length + 1,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AxiomSpace.md),
                itemBuilder: (context, index) {
                  if (index == value.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: AxiomSpace.lg),
                      child: Text(
                        'Every entry here is a sample built for development. '
                        'None of it describes equipment anyone owns.',
                        style: t.bodySmall,
                      ),
                    );
                  }
                  final reference = value[index];
                  return ObjectSummary(
                    reference: reference,
                    onTap: () => Navigator.of(
                      context,
                    ).pushNamed(AxiomRoutes.reference(reference.id)),
                  );
                },
              ),
            },
          ),
        ],
      ),
    );
  }
}
