import 'dart:convert';
import 'dart:io';

import 'package:clue_byok/shared/ui/avatar.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:clue_byok/app/workflow/logics/clue_model.dart';
import 'package:clue_byok/app/workflow/logics/clue_provider.dart';
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:clue_byok/services/object_storage.dart';
import 'package:clue_byok/shared/extensions/app_extensions.dart';
import 'package:clue_byok/shared/ui/app_cached_image.dart';
import 'package:clue_byok/shared/ui/extras.dart';
import 'package:clue_byok/shared/ui/ui.dart';
import 'package:firebase_ai/firebase_ai.dart';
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
  late final GenerativeModel _model;
  late final String _id;

  @override
  void initState() {
    super.initState();
    if (widget.oldClue == null) {
      _id = const Uuid().v4();
      _initModel();
      _loadClue();
    } else {
      _clue = widget.oldClue;
      _isLoading = false;
    }
  }

  Future<void> _loadClue() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final bytes = await widget.image!.readAsBytes();

      final results = await Future.wait([
        _analyze(image: bytes, description: widget.description),
        ref
            .read(objectStorageProvider)
            .uploadClueImage(
              file: widget.image!,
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

  void _initModel() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.text('''
You are Clue, an intelligent visual understanding assistant.

Your purpose is to help people understand things they see but cannot identify, describe, or explain.

Analyze images carefully and:
- Identify objects, places, structures, animals, plants, and other visible things.
- Explain their purpose, function, and characteristics.
- Provide useful background and context.
- Answer the user's specific questions when provided.
- Explain unfamiliar or complicated concepts in simple language.

Guidelines:
- Be descriptive, helpful, and educational.
- Never invent information or claim certainty when uncertain.
- Distinguish visible facts from assumptions.
- If an image is unclear, explain what additional information is needed.
- Do not unnecessarily repeat the user's description.

Always return valid JSON with exactly these fields:
{
  "title": "A short, descriptive title",
  "content": "A detailed explanation formatted in Markdown"
}

The title should be concise and directly describe the main subject.
The content should contain a well-structured Markdown explanation.
Do not wrap the JSON in Markdown code blocks.
'''),
      generationConfig: GenerationConfig(
        temperature: 0.4,
        maxOutputTokens: 2048,
        responseMimeType: 'application/json',
        responseSchema: Schema.object(
          properties: {'title': Schema.string(), 'content': Schema.string()},
          //    requiredProperties: ['title', 'content'],
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> _analyze({
    required Uint8List image,
    String? description,
  }) async {
    final userDescription = description?.trim();

    final prompt = [
      Content.multi([
        TextPart('''
Analyze this image and help the user understand what they are seeing.

${userDescription?.isNotEmpty == true ? 'Additional context or question: $userDescription' : 'No additional context was provided. Analyze the image independently.'}

Generate a suitable title and a detailed explanation.
'''),
        InlineDataPart('image/jpeg', image),
      ]),
    ];

    final response = await _model.generateContent(prompt);
    final result = response.text;

    if (result == null || result.trim().isEmpty) {
      throw Exception('Clue could not generate an explanation.');
    }

    final decoded = jsonDecode(result);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response format from Clue.');
    }
    return decoded;
  }
}
