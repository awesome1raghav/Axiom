import 'package:flutter/widgets.dart';

import '../core/theme.dart';
import 'buttons.dart';
import 'layout.dart';
import 'sculpture_slot.dart';
import 'thread_tile.dart';
import 'type_bits.dart';

/// 01 · Introduction. The monumental assembled silhouette sits opposite the
/// claim; the three threads below name the channels it is made of.
class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.height,
    required this.live,
    required this.animate,
    required this.titleKey,
    required this.onExplore,
    required this.onTalk,
    required this.onThread,
    required this.onThreadEnter,
    required this.onThreadExit,
  });

  final double height;
  final bool live;
  final bool animate;
  final GlobalKey titleKey;
  final VoidCallback onExplore;
  final VoidCallback onTalk;
  final void Function(int index) onThread;
  final void Function(int index) onThreadEnter;
  final void Function(int index) onThreadExit;

  static const List<(String, String)> _threads = [
    ('Inspect', 'Inspect, see how AXIOM works'),
    ('Ask', 'Ask, read about the question composer'),
    ('Evidence', 'Evidence, read about inspection records'),
  ];

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    final c = context.colors;
    final t = context.type;

    final title = Align(
      alignment: Alignment.centerLeft,
      child: KeyedSubtree(
        key: titleKey,
        child: Text.rich(
          const TextSpan(text: 'Look closer.\nSee inside.'),
          style: t.displayHero,
          textHeightBehavior: kEvenLeading,
        ),
      ),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow(text: 'Spatial inspection preview', animate: animate),
        SizedBox(height: m.heroContentGap),
        title,
      ],
    );

    final ledeBlock = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: m.ch(18, m.lede)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Hairline(color: c.ink),
          const SizedBox(height: 16),
          Text('Explore physical objects, part by part.', style: t.lede),
        ],
      ),
    );

    final actions = Wrap(
      spacing: m.narrow ? 20 : 28,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AxiomButton(label: 'See the flow', onPressed: onExplore),
        AxiomTextLink(label: 'Get in touch', onPressed: onTalk),
      ],
    );

    final meta = m.compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ledeBlock,
              SizedBox(height: m.heroMetaGap),
              actions,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Only the lede gives way: the actions keep their natural width,
              // as the flex row did.
              Flexible(child: ledeBlock),
              SizedBox(width: m.heroMetaGap),
              actions,
            ],
          );

    final threads = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: m.compact ? double.infinity : 600),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Hairline(color: c.line),
          Row(
            children: [
              for (var i = 0; i < _threads.length; i++)
                Expanded(
                  child: ThreadTile(
                    index: i,
                    name: _threads[i].$1,
                    semanticLabel: _threads[i].$2,
                    firstInRow: i == 0,
                    leadingDivider: i > 0,
                    onTap: () => onThread(i),
                    onEnter: () => onThreadEnter(i),
                    onExit: () => onThreadExit(i),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    final foot = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Hairline(color: c.line),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text('01', style: t.micro),
                Text(' / ', style: t.micro.copyWith(color: c.soft)),
                Text('04', style: t.micro),
              ],
            ),
            ScrollCue(animate: animate),
            const MicroText('Continuum'),
          ],
        ),
      ],
    );

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (m.compact)
          content
        else
          Expanded(
            child: Align(alignment: Alignment.bottomLeft, child: content),
          ),
        if (m.compact && !live) ...[
          const SizedBox(height: 14),
          SculptureSlot(
            pose: 'composed',
            live: live,
            compact: true,
            height: m.vh(38).clamp(250, 440),
          ),
        ],
        SizedBox(height: m.heroMetaTop),
        meta,
        SizedBox(height: m.threadsTop),
        threads,
      ],
    );

    final frame = m.compact
        ? BoxConstraints(minHeight: height)
        : BoxConstraints.tightFor(height: height);
    return ConstrainedBox(
      constraints: frame,
      child: AxiomWrap(
        child: Padding(
          padding: EdgeInsets.only(top: m.heroPadTop, bottom: m.heroPadBottom),
          child: Column(
            mainAxisSize: m.compact ? MainAxisSize.min : MainAxisSize.max,
            children: [
              _Fill(
                fill: !m.compact,
                child: m.compact
                    ? left
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: left),
                          SizedBox(width: m.heroColumnGap),
                          Expanded(
                            child: SculptureSlot(
                              pose: 'composed',
                              live: live,
                              compact: false,
                              minHeight: 320,
                            ),
                          ),
                        ],
                      ),
              ),
              SizedBox(height: m.heroFootTop),
              foot,
            ],
          ),
        ),
      ),
    );
  }
}

/// Expands to the remaining height on a wide screen, and sizes to its content
/// on a narrow one where the page is read in sequence.
class _Fill extends StatelessWidget {
  const _Fill({required this.fill, required this.child});

  final bool fill;
  final Widget child;

  @override
  Widget build(BuildContext context) => fill ? Expanded(child: child) : child;
}
