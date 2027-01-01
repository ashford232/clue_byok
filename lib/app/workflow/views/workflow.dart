import 'dart:async';
import 'dart:io';

import 'package:clue_byok/app/workflow/logics/clue_api_service.dart';
import 'package:clue_byok/app/workflow/logics/clue_model.dart';
import 'package:clue_byok/app/workflow/logics/clue_provider.dart';
import 'package:clue_byok/app/workflow/logics/gemini_service.dart';
import 'package:clue_byok/app/workflow/logics/tts_provider.dart';
import 'package:clue_byok/auth/logic/auth_extensions.dart';
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:clue_byok/services/object_storage.dart';
import 'package:clue_byok/services/tts_service.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/ui/app_cached_image.dart';
import 'package:clue_byok/shared/ui/avatar.dart';
import 'package:clue_byok/shared/ui/extras.dart';
import 'package:clue_byok/shared/ui/src/overlay/ui_overlay.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

class Workflow extends ConsumerStatefulWidget {
  final String? description;
  final File? image;
  final UserModel user;
  final ClueModel? oldClue;

  const Workflow({
    super.key,
    this.description,
    this.image,
    required this.user,
    this.oldClue,
  });

  @override
  ConsumerState<Workflow> createState() => _WorkflowState();
}

class _WorkflowState extends ConsumerState<Workflow>
    with WidgetsBindingObserver {
  ClueModel? _clue;
  String? _error;
  bool _isLoading = true;
  bool _showTitle = false;

  late final String _id;
  late final TtsService _ttsService;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ttsService = ref.read(ttsServiceProvider);
    _id = widget.oldClue?.id ?? const Uuid().v4();

    if (widget.oldClue == null) {
      _loadClue();
    } else {
      _clue = widget.oldClue;
      _isLoading = false;
    }

    _scrollController.addListener(() {
      final show = _scrollController.offset > 30;
      if (show != _showTitle) {
        setState(() => _showTitle = show);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(_ttsService.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_ttsService.stop());
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSpeaking = ref.watch(ttsSpeakingProvider);
    final description =
        (_clue?.description ??
                widget.oldClue?.description ??
                widget.description)
            ?.trim() ??
        '';
    final appBarLabel = _clue?.title.isNotEmpty == true
        ? _clue!.title
        : (description.isEmpty ? 'Untitled' : description);

    final colors = ref.theme.colorScheme;
    final model =
        ref.watch(getGeminiModel).value ?? ClueGeminiModel.gemini25Flash;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          unawaited(_ttsService.stop());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: appBackButton(context: context),
          scrolledUnderElevation: 0,
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoButton(
                foregroundColor: colors.onSurface,
                minimumSize: Size.zero,
                padding: EdgeInsets.zero,
                onPressed: () async {
                  final res = await UI.overlay.showMenu(
                    items: ClueGeminiModel.values
                        .map(
                          (m) => UIPopupMenuItem(
                            dividerAfter: m != ClueGeminiModel.gemini25Flash,
                            label: m.label,
                            value: m,
                          ),
                        )
                        .toList(),
                    title: '',
                  );

                  if (res != null) {
                    await ref.api.setGeminiModel(res);
                    UI.overlay.show(title: 'Model updated');
                    ref.invalidate(getGeminiModel);
                    ref.invalidate(clueApiServiceProvider);
                  }
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      model.label,
                      style: const TextStyle(
                        letterSpacing: 0,
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(CupertinoIcons.chevron_down, size: 18),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _showTitle
                    ? appBarTitle(appBarLabel, fontSize: 15)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          actions: [
            appIconButton(
              icon: HugeIconsStroke.moreVertical,
              onPressed: onMore,
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                appBarTitle(appBarLabel, fontSize: 19),
                const SizedBox(height: 12),
                ClipRRect(
                  clipBehavior: Clip.hardEdge,
                  borderRadius: BorderRadius.circular(8),
                  child: (_clue == null || _clue!.image.isEmpty)
                      ? Image.file(
                          widget.image!,
                          fit: BoxFit.cover,
                          height: 200,
                          width: double.infinity,
                        )
                      : AppCachedImage(
                          url: _clue!.image,
                          fit: BoxFit.cover,
                          height: 200,
                          width: double.infinity,
                        ),
                ),
                const SizedBox(height: 24),
                if (description.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: colors.primary.withValues(alpha: 0.9),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            description,
                            softWrap: true,
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      buildUserAvatar(user: widget.user, width: 30, height: 30),
                    ],
                  ),
                if (_isLoading) ...[
                  const SizedBox(height: 16),
                  UI.skeleton.reader(),
                  const SizedBox(height: 16),
                  UI.skeleton.list(withLeading: false, count: 2),
                ] else if (_error != null && _clue == null) ...[
                  const SizedBox(height: 16),
                  Column(
                    children: [
                      Text(
                        'Could not analyze this image.',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      UI.button.button(
                        fullWidth: false,
                        onPressed: _loadClue,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ] else if (_clue != null) ...[
                  const SizedBox(height: 24),
                  MarkdownBody(data: _clue!.output, selectable: true),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      appIconButton(
                        fontWeight: FontWeight.normal,
                        onPressed: () async {
                          final plainText = md.Text(_clue?.output ?? '');
                          await Clipboard.setData(
                            ClipboardData(text: plainText.text),
                          );
                        },
                        icon: HugeIconsStroke.copy01,
                        size: 25,
                        color: colors.onSurface.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 12),
                      appIconButton(
                        fontWeight: FontWeight.normal,
                        onPressed: () async {
                          UI.overlay.runWithLoading(() async {
                            final img = widget.image != null
                                ? XFile(widget.image!.path)
                                : await urlToFile(_clue!.image);

                            await SharePlus.instance.share(
                              ShareParams(
                                text: _clue?.output,
                                files: img != null ? [img] : null,
                              ),
                            );
                          });
                        },
                        icon: HugeIconsStroke.share08,
                        size: 25,
                        color: colors.onSurface.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 12),
                      appIconButton(
                        fontWeight: FontWeight.normal,
                        onPressed: () async {
                          final notifier = ref.read(
                            ttsNotifierProvider.notifier,
                          );

                          if (isSpeaking) {
                            await notifier.stop();
                            return;
                          }

                          try {
                            await notifier.speak(_clue?.output ?? '');
                          } catch (_) {
                            if (mounted) {
                              UI.overlay.show(title: 'Could not play audio');
                            }
                          }
                        },
                        icon: isSpeaking
                            ? HugeIconsStroke.stop
                            : HugeIconsStroke.volumeHigh,
                        size: 25,
                        color: colors.onSurface.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 12),
                      appIconButton(
                        fontWeight: FontWeight.normal,
                        onPressed: onMore,
                        icon: HugeIconsStroke.moreHorizontal,
                        size: 25,
                        color: colors.onSurface.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                  if (_clue?.model != null && _clue!.model != '') ...[
                    const SizedBox(height: 24),
                    Text('Responded with ${_clue!.model}'),
                  ],
                  const SizedBox(height: 36),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loadClue() async {
    if (!mounted) return;

    await _ttsService.stop();

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api = ref.read(clueApiServiceProvider);
      final apiKey = await api.getGeminiApiKey();
      if (apiKey == null || apiKey.trim().isEmpty) {
        throw Exception('Please add your Gemini API key before analyzing.');
      }

      final selectedModel = await api.getGeminiModel();
      final existingClue = _clue ?? widget.oldClue;
      final existingImageUrl = existingClue?.image ?? '';

      File? imageFile = widget.image;
      if (imageFile == null && existingImageUrl.isNotEmpty) {
        final file = await urlToFile(existingImageUrl);
        imageFile = file != null ? File(file.path) : null;
      }

      if (imageFile == null) {
        throw Exception('Could not retrieve the original image.');
      }

      final bytes = await imageFile.readAsBytes();
      final mimeType = _inferMimeType(imageFile.path);

      final analysisFuture = ref
          .read(geminiServiceProvider)
          .analyzeClue(
            model: selectedModel.id,
            apiKey: apiKey,
            imageBytes: bytes,
            mimeType: mimeType,
            description: widget.description ?? existingClue?.description,
          );

      final uploadFuture = existingImageUrl.isNotEmpty
          ? Future.value(existingImageUrl)
          : ref
                .read(objectStorageProvider)
                .uploadClueImage(
                  file: imageFile,
                  userId: widget.user.id,
                  clueId: _id,
                );

      final results = await Future.wait([analysisFuture, uploadFuture]);

      final res = results[0] as Map<String, dynamic>;
      final uploadedImageUrl = results[1] as String;

      final title = (res['title'] as String?)?.trim().isNotEmpty == true
          ? (res['title'] as String).trim()
          : 'Untitled';
      final output =
          (res['content'] as String?) ?? (res['output'] as String?) ?? '';

      final newClue = ClueModel(
        id: _id,
        model: selectedModel.label,
        title: title,
        description:
            widget.description?.trim() ?? existingClue?.description ?? '',
        image: uploadedImageUrl,
        output: output,
        createdAt: existingClue?.createdAt ?? DateTime.now(),
      );

      await ref.read(clueProvider).createClue(newClue);

      if (!mounted) return;
      setState(() {
        _clue = newClue;
        _isLoading = false;
      });
    } catch (err, stack) {
      debugPrint('Clue analysis failed: $err');
      debugPrintStack(stackTrace: stack);

      if (!mounted) return;
      setState(() {
        _error = _humanizeError(err);
        _isLoading = false;
      });
    }
  }

  String _inferMimeType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  Future<void> onMore() async {
    final res = await UI.overlay.showMenu(
      items: [
        UIPopupMenuItem(
          leading: const Icon(HugeIconsStroke.refresh),
          label: 'Retry',
          value: 'retry',
        ),

        if (_clue != null)
          UIPopupMenuItem(
            leading: const Icon(HugeIconsStroke.delete01),
            label: 'Delete',
            subtitle: 'Permanently delete this clue',
            value: 'delete',
            destructive: true,
          ),
      ],
      title: '',
    );

    if (res == 'retry') {
      await _loadClue();
    }
    if (res == 'delete') {
      UI.overlay.runWithLoading(() async {
        await ref.read(clueProvider).deleteClue(_clue!.id);
      });
      if (mounted) {
        context.back();
      }
    }
  }
}

Future<XFile?> urlToFile(String? url) async {
  if (url == null || url.trim().isEmpty) return null;

  final uri = Uri.tryParse(url);
  if (uri == null) return null;

  final response = await http.get(uri);
  if (response.statusCode != 200) return null;

  final directory = await getApplicationDocumentsDirectory();
  final filename = uri.pathSegments.isNotEmpty
      ? uri.pathSegments.last
      : 'shared_file';
  final file = File('${directory.path}/$filename');

  await file.writeAsBytes(response.bodyBytes);
  return XFile(file.path);
}

String _humanizeError(Object error) {
  final message = error.toString().toLowerCase();

  if (message.contains('please add your gemini api key')) {
    return 'You need to add your Gemini API key before analyzing an image.';
  }
  if (message.contains('no image provided') ||
      message.contains('could not retrieve the original image')) {
    return 'We couldn’t find an image to analyze. Please select one and try again.';
  }
  if (message.contains('socketexception') ||
      message.contains('failed host lookup') ||
      message.contains('network is unreachable')) {
    return 'Unable to connect. Check your internet connection and try again.';
  }
  if (message.contains('timeoutexception') || message.contains('timed out')) {
    return 'The request took too long. Please try again.';
  }
  if (message.contains('429') ||
      message.contains('resource_exhausted') ||
      message.contains('quota exceeded')) {
    return 'You’ve reached the model’s usage limit. Try another model or come back later.';
  }
  if (message.contains('503') ||
      message.contains('service unavailable') ||
      message.contains('model is overloaded')) {
    return 'This model is currently busy. Try switching to another model.';
  }
  if (message.contains('401') ||
      message.contains('403') ||
      message.contains('api key not valid') ||
      message.contains('unauthenticated')) {
    return 'Your Gemini API key seems invalid. Check your API key and try again.';
  }
  if (message.contains('404') || message.contains('model not found')) {
    return 'This model is unavailable. Try selecting a different model.';
  }
  if (message.contains('400') ||
      message.contains('invalid_argument') ||
      message.contains('bad request')) {
    return 'We couldn’t process this request. Try another image or update its description.';
  }
  if (message.contains('storage') ||
      message.contains('upload') ||
      message.contains('permission_denied')) {
    return 'We couldn’t save your image. Please try again.';
  }

  return 'Something went wrong while analyzing your image. Please try again.';
}
