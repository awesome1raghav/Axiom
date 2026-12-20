import 'dart:async';
import 'dart:typed_data';

import 'package:axiom_client/axiom_client.dart' as api;
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/tokens.dart';
import '../../core/live/gs1.dart';
import '../../core/ocr/text_recognizer.dart';
import '../../core/providers.dart';
import '../../core/workspace/evidence_board.dart';
import '../../core/workspace/workspace_gateway.dart';
import '../../shared/failure_text.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/axiom_scaffold.dart';
import '../../shared/widgets/fields.dart';
import '../../shared/widgets/states.dart';

/// Shared package evidence: a workspace, its members' packages and the
/// printed dates each one carries. Nothing here becomes confirmed without
/// a person pressing Confirm.
class SharedEvidencePage extends ConsumerWidget {
  const SharedEvidencePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      _AccountSharedEvidencePage(
        key: ValueKey(ref.watch(inspectionAccountProvider)),
      );
}

class _AccountSharedEvidencePage extends ConsumerStatefulWidget {
  const _AccountSharedEvidencePage({super.key});

  @override
  ConsumerState<_AccountSharedEvidencePage> createState() =>
      _SharedEvidencePageState();
}

class _SharedEvidencePageState
    extends ConsumerState<_AccountSharedEvidencePage> {
  List<api.WorkspaceSummary>? _workspaces;
  String? _error;
  bool _busy = false;
  api.WorkspaceInviteCode? _invite;
  EvidenceBoard? _board;
  final _name = TextEditingController();
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_loadWorkspaces());
  }

  @override
  void dispose() {
    _board?.dispose();
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  WorkspaceGateway? get _gateway => ref.read(workspaceGatewayProvider);

  Future<void> _run(Future<void> Function(WorkspaceGateway g) action) async {
    final gateway = _gateway;
    if (gateway == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(gateway);
    } catch (error) {
      if (mounted) setState(() => _error = messageFor(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadWorkspaces() => _run((g) async {
    final list = await g.mine();
    if (!mounted) return;
    setState(() => _workspaces = list);
    final active = ref.read(activeWorkspaceProvider);
    final keep = list.where((w) => w.id == active?.id).firstOrNull;
    _open(keep ?? (list.length == 1 ? list.single : null));
  });

  void _open(api.WorkspaceSummary? workspace) {
    ref.read(activeWorkspaceProvider.notifier).choose(workspace);
    _board?.dispose();
    _board = null;
    _invite = null;
    final gateway = _gateway;
    if (workspace != null && gateway != null) {
      _board = EvidenceBoard(gateway, workspace.id)..addListener(_changed);
      unawaited(_board!.start());
    }
    if (mounted) setState(() {});
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final gateway = ref.watch(workspaceGatewayProvider);
    final active = ref.watch(activeWorkspaceProvider);
    final c = context.ax.colors;
    final t = context.ax.text;

    return AxiomScaffold(
      topBar: AxiomTopBar(
        title: 'Shared packages',
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: gateway == null
          ? const Padding(
              padding: EdgeInsets.all(AxiomSpace.xl),
              child: EmptyState(
                title: 'Sign in to share package evidence',
                body:
                    'Shared workspaces live on the AXIOM server. Sign in from '
                    'Settings, then come back here.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(AxiomSpace.lg),
              children: [
                if (_error != null) ...[
                  StatusBanner(message: _error!, tone: BannerTone.danger),
                  const SizedBox(height: AxiomSpace.md),
                ],
                if (_workspaces == null)
                  const LoadingState(label: 'Loading workspaces', compact: true)
                else
                  _picker(active, c, t),
                if (active != null && _board != null) ...[
                  const SizedBox(height: AxiomSpace.xl),
                  _NewPackage(
                    key: ValueKey('draft-${active.id}'),
                    board: _board!,
                  ),
                  const SizedBox(height: AxiomSpace.xl),
                  _BoardList(board: _board!),
                ],
              ],
            ),
    );
  }

  Widget _picker(
    api.WorkspaceSummary? active,
    AxiomColors c,
    AxiomTextStyles t,
  ) {
    final list = _workspaces!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Workspace',
          caption: list.isEmpty
              ? 'Create one, or join with a code from its owner.'
              : 'Members see each other\'s packages here. Your personal '
                    'sessions and scans stay private.',
        ),
        if (list.isNotEmpty)
          AxiomChoiceChips(
            options: [for (final w in list) w.name],
            selected: active?.name,
            includeAll: false,
            onSelect: (name) =>
                _open(list.where((w) => w.name == name).firstOrNull),
          ),
        if (active != null) ...[
          const SizedBox(height: AxiomSpace.sm),
          Text(
            '${active.isOwner ? 'You own this workspace' : 'You are a member'}'
            ' · ${active.memberCount} '
            '${active.memberCount == 1 ? 'member' : 'members'}',
            style: t.bodySmall.copyWith(color: c.inkMuted),
          ),
          if (active.isOwner) ...[
            const SizedBox(height: AxiomSpace.sm),
            if (_invite != null)
              StatusBanner(
                title: 'Join code: ${_invite!.code}',
                message:
                    'Single use, valid until '
                    '${_invite!.expiresAt.toLocal().toString().substring(0, 16)}.'
                    ' Give it to the other person yourself; AXIOM sends '
                    'nothing.',
                tone: BannerTone.accent,
              )
            else
              SecondaryAction(
                label: 'Create a join code',
                onPressed: _busy
                    ? null
                    : () => _run((g) async {
                        final code = await g.invite(active.id);
                        if (!mounted) return;
                        setState(() => _invite = code);
                      }),
              ),
          ],
        ],
        const SizedBox(height: AxiomSpace.lg),
        AxiomTextField(
          controller: _name,
          hint: 'New workspace name',
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: AxiomSpace.sm),
        SecondaryAction(
          label: 'Create workspace',
          onPressed: _busy
              ? null
              : () => _run((g) async {
                  final created = await g.create(_name.text);
                  if (!mounted) return;
                  _name.clear();
                  setState(() => _workspaces = [...?_workspaces, created]);
                  _open(created);
                }),
        ),
        const SizedBox(height: AxiomSpace.md),
        AxiomTextField(
          controller: _code,
          hint: 'Join code from an owner',
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: AxiomSpace.sm),
        SecondaryAction(
          label: 'Join workspace',
          onPressed: _busy
              ? null
              : () => _run((g) async {
                  final joined = await g.join(_code.text);
                  if (!mounted) return;
                  _code.clear();
                  final list = await g.mine();
                  if (!mounted) return;
                  setState(() => _workspaces = list);
                  _open(list.where((w) => w.id == joined.id).firstOrNull);
                }),
        ),
      ],
    );
  }
}

/// Recording one physical package: optional barcode, a close-up of the
/// printed date, and the text read from it or typed.
class _NewPackage extends StatefulWidget {
  const _NewPackage({super.key, required this.board});
  final EvidenceBoard board;

  @override
  State<_NewPackage> createState() => _NewPackageState();
}

class _NewPackageState extends State<_NewPackage> {
  PackageDraft _draft = PackageDraft();
  final PrintedTextReader _reader = createPrintedTextReader();
  final _text = TextEditingController();
  final _barcode = TextEditingController();
  CodeFormat _format = CodeFormat.ean13;
  bool _busy = false;
  String? _message;
  bool _failed = false;

  @override
  void dispose() {
    unawaited(_reader.close());
    _text.dispose();
    _barcode.dispose();
    super.dispose();
  }

  void _newPackage() => setState(() {
    _draft = PackageDraft();
    _text.clear();
    _barcode.clear();
    _message = null;
    _failed = false;
  });

  Future<void> _photo() async {
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 85,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _message = 'The camera could not be opened.';
      });
      return;
    }
    if (file == null) return;
    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 2 * 1024 * 1024) {
      setState(() {
        _failed = true;
        _message = 'That photo is over 2 MB. Move closer and try again.';
      });
      return;
    }
    setState(() {
      _draft
        ..photo = bytes
        ..photoMime = file!.mimeType;
      _message = null;
      _failed = false;
    });
    if (!_reader.available) return;
    setState(() => _busy = true);
    try {
      final read = (await _reader.read(bytes)).trim();
      if (!mounted) return;
      setState(() {
        _draft
          ..ocrEngine = _reader.engine
          ..ocrText = read;
        _text.text = read;
        _message = read.isEmpty
            ? 'No text was recognised. Type the date as printed.'
            : 'Recognised by ${_reader.engine}. Check it against the package '
                  'and correct anything wrong.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _message = 'Recognition failed. Type the date as printed.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_draft.stored == null) {
      final raw = _barcode.text.trim();
      _draft
        ..rawBarcode = raw.isEmpty ? null : raw
        ..barcodeFormat = raw.isEmpty ? null : _format.name;
    }
    setState(() {
      _busy = true;
      _message = null;
      _failed = false;
    });
    try {
      final stored = await widget.board.submit(_draft, _text.text);
      if (!mounted) return;
      setState(
        () => _message = stored.candidateDate == null
            ? 'Saved for review. The server could not propose a single date; '
                  'review it below.'
            : 'Saved for review. Confirm or correct the date below.',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _message =
            '${messageFor(error)} Retrying keeps the same package, so it '
            'will not be counted twice.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final saved = _draft.stored != null;
    final complete = saved && (_draft.photo == null || _draft.photoAttached);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'This package',
          caption:
              'One physical item. Two packages with the same barcode are '
              'kept apart.',
          trailing: TextAction(label: 'New package', onPressed: _newPackage),
        ),
        AxiomTextField(
          controller: _barcode,
          hint: 'Barcode digits (optional)',
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AxiomSpace.sm),
        AxiomChoiceChips(
          options: const ['EAN-13', 'UPC-A', 'Code 128', 'Data Matrix'],
          selected: _format.label,
          includeAll: false,
          onSelect: (label) => setState(
            () => _format = CodeFormat.values.firstWhere(
              (f) => f.label == label,
            ),
          ),
        ),
        const SizedBox(height: AxiomSpace.md),
        SecondaryAction(
          label: _draft.photo == null
              ? 'Take a close-up of the date'
              : 'Retake close-up',
          onPressed: _busy || saved ? null : _photo,
        ),
        if (_draft.photo != null) ...[
          const SizedBox(height: AxiomSpace.sm),
          ClipRRect(
            borderRadius: AxiomRadius.card,
            child: Image.memory(_draft.photo!, height: 160, fit: BoxFit.cover),
          ),
        ],
        if (!_reader.available) ...[
          const SizedBox(height: AxiomSpace.sm),
          Text(
            _reader.unavailableReason,
            style: t.bodySmall.copyWith(color: c.inkMuted),
          ),
        ],
        const SizedBox(height: AxiomSpace.md),
        AxiomTextField(
          controller: _text,
          hint: 'Printed text, e.g. EXP 31/03/2027',
          textInputAction: TextInputAction.done,
        ),
        if (_message != null) ...[
          const SizedBox(height: AxiomSpace.sm),
          Text(
            _message!,
            style: t.bodySmall.copyWith(color: _failed ? c.danger : c.inkMuted),
          ),
        ],
        const SizedBox(height: AxiomSpace.md),
        PrimaryAction(
          label: complete
              ? 'Saved — review below'
              : saved
              ? 'Retry attaching the photo'
              : _failed
              ? 'Retry saving this package'
              : 'Save for review',
          expand: true,
          onPressed: _busy || complete ? null : _submit,
        ),
      ],
    );
  }
}

class _BoardList extends StatelessWidget {
  const _BoardList({required this.board});
  final EvidenceBoard board;

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final liveText = switch (board.live) {
      LiveState.connecting => 'Connecting to live updates…',
      LiveState.live => 'Live: other members\' changes appear here.',
      LiveState.paused => 'Live updates paused. Reload to reconnect.',
      LiveState.revoked => 'You are no longer a member of this workspace.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Workspace evidence',
          caption: liveText,
          trailing: TextAction(label: 'Reload', onPressed: board.reconnect),
        ),
        if (board.error != null)
          InlineError(message: board.error!, onRetry: board.reload)
        else if (board.loading && board.items.isEmpty)
          const LoadingState(label: 'Loading packages', compact: true)
        else if (board.items.isEmpty)
          Text(
            'No packages yet.',
            style: t.bodySmall.copyWith(color: c.inkMuted),
          )
        else
          for (final row in board.items)
            Padding(
              padding: const EdgeInsets.only(bottom: AxiomSpace.md),
              child: _PackageCard(
                key: ValueKey('pkg-${row.id}-${row.version}'),
                row: row,
                board: board,
              ),
            ),
      ],
    );
  }
}

class _PackageCard extends StatefulWidget {
  const _PackageCard({super.key, required this.row, required this.board});
  final api.PackageObservation row;
  final EvidenceBoard board;

  @override
  State<_PackageCard> createState() => _PackageCardState();
}

class _PackageCardState extends State<_PackageCard> {
  late final TextEditingController _date = TextEditingController(
    text: widget.row.confirmedDate ?? widget.row.candidateDate ?? '',
  );
  late String _kind =
      widget.row.confirmedKind ??
      widget.row.candidateKind ??
      widget.row.candidates
          .map((c) => c.kind)
          .where(_kinds.contains)
          .firstOrNull ??
      'expiry';
  bool _busy = false;
  String? _error;

  static const _kinds = ['expiry', 'use_by', 'best_before', 'manufactured'];

  @override
  void dispose() {
    _date.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final value = _date.text.trim();
    final precision = RegExp(r'^\d{4}-\d{2}$').hasMatch(value)
        ? 'month'
        : 'day';
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.board.review(
        widget.row,
        kind: _kind,
        date: value,
        precision: precision,
      );
    } catch (error) {
      if (mounted) setState(() => _error = messageFor(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ax.colors;
    final t = context.ax.text;
    final row = widget.row;
    final confirmed = row.status == 'confirmed';
    Widget line(String label, String? value) => value == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: AxiomSpace.xs),
            child: Text(
              '$label: $value',
              style: t.bodySmall.copyWith(color: c.inkMuted),
            ),
          );
    return Container(
      padding: const EdgeInsets.all(AxiomSpace.md),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: AxiomRadius.card,
        border: Border.all(color: confirmed ? c.success : c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            confirmed
                ? 'CONFIRMED · ${dateKindLabel(row.confirmedKind!)} '
                      '${row.confirmedDate}'
                : 'AWAITING REVIEW',
            style: t.label.copyWith(color: confirmed ? c.success : c.caution),
          ),
          const SizedBox(height: AxiomSpace.xs),
          Text(
            row.productName ?? row.gtin ?? 'No barcode recorded',
            style: t.body.copyWith(color: c.ink),
          ),
          line('Lot', row.gtin == null ? null : (row.lotCode ?? 'unknown')),
          line('Date in barcode', row.barcodeDate),
          line(
            row.sourceType == 'ocr'
                ? 'Recognised text (${row.ocrEngine})'
                : 'Typed text',
            row.printedText,
          ),
          line(
            'Server proposal',
            row.candidateDate == null
                ? null
                : '${dateKindLabel(row.candidateKind!)} ${row.candidateDate}'
                      '${row.candidatePrecision == 'month' ? ' (month only)' : ''}',
          ),
          for (final issue in row.issues)
            Padding(
              padding: const EdgeInsets.only(top: AxiomSpace.xs),
              child: Text(
                issue,
                style: t.bodySmall.copyWith(color: c.caution),
              ),
            ),
          line('Close-up', row.cropPath == null ? null : 'stored privately'),
          line(
            'Captured',
            row.capturedAt.toLocal().toString().substring(0, 16),
          ),
          const SizedBox(height: AxiomSpace.md),
          AxiomChoiceChips(
            options: [for (final k in _kinds) dateKindLabel(k)],
            selected: dateKindLabel(_kind),
            includeAll: false,
            onSelect: (label) => setState(
              () => _kind = _kinds.firstWhere((k) => dateKindLabel(k) == label),
            ),
          ),
          const SizedBox(height: AxiomSpace.sm),
          AxiomTextField(
            controller: _date,
            hint: 'YYYY-MM-DD, or YYYY-MM if no day is printed',
            textInputAction: TextInputAction.done,
          ),
          if (_error != null) ...[
            const SizedBox(height: AxiomSpace.sm),
            Text(_error!, style: t.bodySmall.copyWith(color: c.danger)),
          ],
          const SizedBox(height: AxiomSpace.sm),
          SecondaryAction(
            label: confirmed
                ? 'Correct the confirmed date'
                : 'I checked the package — confirm this date',
            onPressed: _busy ? null : _confirm,
          ),
        ],
      ),
    );
  }
}
