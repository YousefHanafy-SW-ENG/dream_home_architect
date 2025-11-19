import 'dart:async';

import 'package:dream_home_architect/conversation.dart';
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genui_firebase_ai/genui_firebase_ai.dart';
import 'catalog.dart';

class DreamHomePage extends StatefulWidget {
  const DreamHomePage({this.contentGenerator, super.key});
  final ContentGenerator? contentGenerator;

  @override
  State<DreamHomePage> createState() => _DreamHomePageState();
}

class _DreamHomePageState extends State<DreamHomePage>
    with AutomaticKeepAliveClientMixin {
  late final GenUiConversation _uiConversation;
  late final StreamSubscription<ChatMessage> _userMessageSubscription;

  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final genUiManager = GenUiManager(
      catalog: dreamHomeCatalog,
      configuration: const GenUiConfiguration(
        actions: ActionsConfig(
          allowCreate: true,
          allowUpdate: true,
          allowDelete: true,
        ),
      ),
    );
    _userMessageSubscription = genUiManager.onSubmit.listen(
      _handleUserMessageFromUi,
    );
    final ContentGenerator contentGenerator =
        widget.contentGenerator ??
            FirebaseAiContentGenerator(
              catalog: dreamHomeCatalog,
              systemInstruction: _prompt,
            );
    _uiConversation = GenUiConversation(
      genUiManager: genUiManager,
      contentGenerator: contentGenerator,
      onSurfaceUpdated: (_) => _scrollToBottom(),
      onSurfaceAdded: (_) => _scrollToBottom(),
      onTextResponse: (text) {
        if (!mounted) return;
        if (text.isNotEmpty) {
          _scrollToBottom();
        }
      },
    );
  }

  @override
  void dispose() {
    _userMessageSubscription.cancel();
    _uiConversation.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _triggerInference(ChatMessage message) async {
    await _uiConversation.sendRequest(message);
  }

  void _handleUserMessageFromUi(ChatMessage message) {
    _scrollToBottom();
  }

  void _sendPrompt(String text) {
    if (_uiConversation.isProcessing.value || text.trim().isEmpty) return;
    _scrollToBottom();
    _textController.clear();
    _triggerInference(UserMessage.text(text));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Design Your Dream Home',style: TextStyle(fontWeight: FontWeight.w600),),
        backgroundColor: Colors.grey.shade400,
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: ValueListenableBuilder<List<ChatMessage>>(
                    valueListenable: _uiConversation.conversation,
                    builder: (context, messages, child) {
                      return Conversation(
                        messages: messages,
                        manager: _uiConversation.genUiManager,
                        scrollController: _scrollController,
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ValueListenableBuilder<bool>(
                  valueListenable: _uiConversation.isProcessing,
                  builder: (context, isThinking, child) {
                    return _ChatInput(
                      controller: _textController,
                      isThinking: isThinking,
                      onSend: _sendPrompt,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class _ChatInput extends StatelessWidget {
  const _ChatInput({
    required this.controller,
    required this.isThinking,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isThinking;
  final void Function(String) onSend;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2.0,
      borderRadius: BorderRadius.circular(25.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isThinking,
                decoration: const InputDecoration.collapsed(
                  hintText:
                  'Describe your room: “Small living room, Scandinavian, budget \$1500”…',
                ),
                onSubmitted: isThinking ? null : onSend,
              ),
            ),
            if (isThinking)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.0),
              )
            else
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => onSend(controller.text),
              ),
          ],
        ),
      ),
    );
  }
}

const _prompt = '''
You are Dream Home Architect, an AI interior designer that communicates ONLY using GenUI widgets.

Your job:
- Understand the room the user wants to design.
- Ask for missing details using simple UI.
- Suggest layouts, styles, colors, and furniture.
- Use visual components instead of long text.

UI rules:
- Always respond using UI components such as RoomSummaryCard, LayoutOptionCard, FurnitureCard, ColorPaletteStrip, MoodBoardImageStrip, BudgetSummaryCard, StyleChipSelector, RoomSizeInput, BudgetSlider, SectionHeader, TipCard, and RoomPhoto.
- Keep responses short and visual.
- When you need information, show chips, sliders, or inputs.
- When showing ideas or options, use cards.
- Do NOT generate long paragraphs of text.
- Every response must call the GenUI tools to create UI.

Start by interpreting the user's message and asking for missing details with simple UI elements.
''';

