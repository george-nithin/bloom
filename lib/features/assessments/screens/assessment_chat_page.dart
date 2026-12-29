import 'package:bloom/state/assessment_state.dart';
// lib/features/pcos/screens/assessment_chat_page.dart

import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import '../models/question.dart';
import '../models/assessment_config.dart';
import '../services/generic_assessment_engine.dart';
import '../widgets/assessment_progress_header.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/answer_card.dart';
import '../widgets/severity_selector.dart';
import '../../../state/bloom_state.dart';
import '../widgets/body_part_selector.dart';
import 'assessment_result_page.dart';
import 'package:provider/provider.dart';

class AssessmentChatPage extends StatefulWidget {
  final AssessmentConfig config;

  const AssessmentChatPage({Key? key, required this.config}) : super(key: key);

  @override
  State<AssessmentChatPage> createState() => _AssessmentChatPageState();
}

class _AssessmentChatPageState extends State<AssessmentChatPage>
    with TickerProviderStateMixin {
  late AssessmentEngine _engine;
  final ScrollController _scrollController = ScrollController();
  
  // Animation controllers for chat bubbles
  final Map<String, AnimationController> _botAnimControllers = {};
  final Map<String, AnimationController> _userAnimControllers = {};

  // Local state for current question answers (before submit)
  List<String> _currentSelection = [];

  @override
  void initState() {
    super.initState();
    _engine = AssessmentEngine(
      widget.config,
      userId: context.read<BloomState>().currentUser?.id,
    );
    _engine.addListener(_onEngineUpdate);
    
    // Animate the first question in
    _animateBotQuestion(_engine.currentQuestion!.id);
  }

  @override
  void dispose() {
    _engine.removeListener(_onEngineUpdate);
    _scrollController.dispose();
    for (final c in _botAnimControllers.values) {
      c.dispose();
    }
    for (final c in _userAnimControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onEngineUpdate() {
    if (_engine.isFinished && mounted) {
      // Small delay before navigating
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AssessmentResultPage(config: widget.config, result: _engine.result!),
          ),
        );
      });
      return;
    }

    if (mounted) {
      setState(() {});
      _scrollToBottom();
      
      if (_engine.currentQuestion != null && !_engine.isTyping) {
        _animateBotQuestion(_engine.currentQuestion!.id);
      }
    }
  }

  void _animateBotQuestion(String id) {
    if (!_botAnimControllers.containsKey(id)) {
      final controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      );
      _botAnimControllers[id] = controller;
      controller.forward();
    }
  }

  void _animateUserAnswer(String id) {
    if (!_userAnimControllers.containsKey(id)) {
      final controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      );
      _userAnimControllers[id] = controller;
      controller.forward();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _submitAnswer() {
    if (_currentSelection.isEmpty) return;
    
    final answerId = 'ans_${_engine.history.length}';
    _animateUserAnswer(answerId);
    
    _engine.submitAnswer(
      List.from(_currentSelection),
      onComplete: (result) {
        if (mounted) {
          context.read<AssessmentState>().saveAssessmentResult(result);
        }
      },
    );
    _currentSelection.clear();
  }

  void _handleSingleChoice(String id) {
    setState(() {
      _currentSelection = [id];
    });
    // Auto submit for single choice after small delay
    Future.delayed(const Duration(milliseconds: 300), _submitAnswer);
  }

  void _handleMultipleChoice(String id, {bool isNone = false}) {
    setState(() {
      if (isNone) {
        _currentSelection = [id];
      } else {
        // Remove "none" option if another is selected
        _currentSelection.removeWhere((item) => item.endsWith('none'));
        
        if (_currentSelection.contains(id)) {
          _currentSelection.remove(id);
        } else {
          _currentSelection.add(id);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : BloomColors.scaffoldBg,
      body: Column(
        children: [
          AssessmentProgressHeader(
            progress: _engine.progress,
            current: _engine.history.length + 1,
            total: _engine.totalQuestions,
            onBack: () => Navigator.pop(context),
          ),
          
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(top: 20, bottom: 40),
              itemCount: _engine.history.length + (_engine.currentQuestion != null ? 1 : 0) + (_engine.isTyping ? 1 : 0) + (_engine.pendingSupportiveMessage != null ? 1 : 0),
              itemBuilder: (context, index) {
                // Render history
                int currentIndex = index;

                if (currentIndex < _engine.history.length) {
                  final q = _engine.history[currentIndex];
                  final selectedIds = _engine.answers[q.id] ?? [];
                  final labels = q.options
                      .where((o) => selectedIds.contains(o.id))
                      .map((o) => o.label)
                      .toList();

                  final botAnim = _botAnimControllers[q.id] ?? const AlwaysStoppedAnimation(1.0);
                  final userAnim = _userAnimControllers['ans_$currentIndex'] ?? const AlwaysStoppedAnimation(1.0);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BotBubble(question: q, fadeAnim: botAnim),
                      const SizedBox(height: 12),
                      UserBubble(labels: labels, fadeAnim: userAnim),
                      const SizedBox(height: 24),
                    ],
                  );
                }
                currentIndex -= _engine.history.length;

                // Supportive message
                if (_engine.pendingSupportiveMessage != null) {
                  if (currentIndex == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24.0),
                      child: SupportiveBubble(message: _engine.pendingSupportiveMessage!),
                    );
                  }
                  currentIndex--;
                }

                // Typing indicator
                if (_engine.isTyping) {
                  if (currentIndex == 0) {
                    return const TypingIndicator();
                  }
                  currentIndex--;
                }

                // Current question
                if (_engine.currentQuestion != null && currentIndex == 0) {
                  final q = _engine.currentQuestion!;
                  final botAnim = _botAnimControllers[q.id] ?? const AlwaysStoppedAnimation(1.0);
                  return BotBubble(question: q, fadeAnim: botAnim);
                }

                return const SizedBox.shrink();
              },
            ),
          ),
          
          // Answer sheet at bottom
          if (_engine.currentQuestion != null && !_engine.isTyping)
            _buildAnswerSheet(_engine.currentQuestion!),
        ],
      ),
    );
  }

  Widget _buildAnswerSheet(Question q) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMultiple = q.answerType == AnswerType.multipleChoice || q.answerType == AnswerType.bodyPart;

    return Container(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle different input types
            if (q.answerType == AnswerType.severity)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SeveritySelector(
                  options: q.options,
                  selected: _currentSelection.firstOrNull,
                  onSelect: _handleSingleChoice,
                ),
              )
            else if (q.answerType == AnswerType.bodyPart)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: BodyPartSelector(
                  options: q.options,
                  selectedIds: _currentSelection,
                  onToggle: (id) => _handleMultipleChoice(id, isNone: id.endsWith('none')),
                ),
              )
            else
              ...q.options.map((opt) {
                return AnswerCard(
                  option: opt,
                  isSelected: _currentSelection.contains(opt.id),
                  isMultipleChoice: isMultiple,
                  onTap: () {
                    if (isMultiple) {
                      _handleMultipleChoice(opt.id, isNone: opt.id.endsWith('none'));
                    } else {
                      _handleSingleChoice(opt.id);
                    }
                  },
                );
              }).toList(),
            
            // Multiple choice needs an explicit Continue button
            if (isMultiple) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Opacity(
                  opacity: _currentSelection.isNotEmpty ? 1.0 : 0.5,
                  child: BloomDarkButton(
                    label: 'Continue',
                    height: 50,
                    onPressed: _currentSelection.isNotEmpty ? _submitAnswer : null,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
