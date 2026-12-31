import 'dart:io';

import 'package:clue_byok/app/workflow/logics/clue_api_service.dart';
import 'package:clue_byok/app/workflow/logics/gemini_service.dart';
import 'package:clue_byok/shared/ui/avatar.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:clue_byok/app/workflow/logics/clue_model.dart';
import 'package:clue_byok/app/workflow/logics/clue_provider.dart' hide clueApiServiceProvider;
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:clue_byok/services/object_storage.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/ui/app_cached_image.dart';
import 'package:clue_byok/shared/ui/extras.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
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

class _WorkflowState extends ConsumerState<Workflow> {
  ClueModel? _clue;
  String? _error;
  bool _isLoading = true;
  late final String _id;

  @override
  void initState() {
    super.initState();
    if (widget.oldClue == null) {
      _id = const Uuid().v4();
      _loadClue();
    } else {
      _clue = widget.oldClue;
      _isLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final description = widget.description?.trim() ?? '';
    final appBarLabel = _clue?.title.isNotEmpty == true
        ? _clue!.title
        : (description.isEmpty ? 'Untitled' : description);

    final colors = ref.theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: appBackButton(context: context),
        scrolledUnderElevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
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
              if (_isLoading) ...[
                UI.skeleton.reader(),
                const SizedBox(height: 16),
                UI.skeleton.list(withLeading: false, count: 2),
              ] else if (_error != null && _clue == null) ...[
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
                if (_clue!.description != null) ...[
                  if (_clue!.description!.isNotEmpty)
                    Row(
                      mainAxisAlignment: .end,
                      children: [
                        IntrinsicWidth(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: .circular(25),
                              color: colors.primary.withValues(alpha: 0.9),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Text(
                              _clue!.description!,
                              style: TextStyle(color: colors.onPrimary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        buildUserAvatar(
                          user: widget.user,
                          width: 30,
                          height: 30,
                        ),
                      ],
                    ),
                ],
                const SizedBox(height: 24),
                MarkdownBody(data: _clue!.output, selectable: true),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      appIconButton(
                        fontWeight: .normal,
                        onPressed: () async {
                          final plainText = md.Text(_clue?.output ?? "");

                          await Clipboard.setData(
                            ClipboardData(text: plainText.text),
                          );
                        },
                        icon: HugeIconsStroke.copy01,
                        size: 25,
                        color: colors.onSurface.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }

  GeminiService get geminiService => ref.watch(geminiServiceProvider);



  Future<void> _loadClue() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final api =  ref.read(clueApiServiceProvider);
      final apiKey = await api.getGeminiApiKey();
      if (apiKey == null || apiKey.trim().isEmpty) {
        throw Exception('Please add your Gemini API key before analyzing.');
      }
      final selectedModel = await api.getGeminiModel();

      final imageFile = widget.image;
      if (imageFile == null) {
        throw Exception('No image provided.');
      }

      final bytes = await imageFile.readAsBytes();
      final mimeType = _inferMimeType(imageFile.path);

      final results = await Future.wait([
        ref
            .read(geminiServiceProvider)
            .analyzeClue(
              model: selectedModel.id,
              apiKey: apiKey,
              imageBytes: bytes,
              mimeType: mimeType,
              description: widget.description,
            ),
        ref
            .read(objectStorageProvider)
            .uploadClueImage(
              file: imageFile,
              userId: widget.user.id,
              clueId: _id,
            ),
      ]);

      final res = results[0] as Map<String, dynamic>;
      final uploadedImageUrl = results[1] as String;

      final title = (res['title'] as String?)?.trim().isNotEmpty == true
          ? (res['title'] as String).trim()
          : 'Untitled';
      final output =
          (res['content'] as String?) ?? (res['output'] as String?) ?? '';

      final newClue = ClueModel(
        id: _id,
        title: title,
        description: widget.description?.trim() ?? '',
        image: uploadedImageUrl,
        output: output,
        createdAt: DateTime.now(),
      );

      await ref.read(clueProvider).createClue(newClue);

      if (!mounted) return;
      setState(() {
        _clue = newClue;
        _isLoading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = err.toString();
        _isLoading = false;
      });
      UI.overlay.show(title: err.toString());
    }
  }

  String _inferMimeType(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }
}
