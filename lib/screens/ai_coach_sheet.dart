import 'package:flutter/material.dart';
import '../ai_service.dart';
import '../models.dart';
import '../widgets/brand_widgets.dart';

Future<void> showAiCoachSheet(
  BuildContext context, {
  required String contextSummary,
  required List<ChatMessage> history,
  required Function(List<ChatMessage>) onUpdateHistory,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AiCoachBody(
      contextSummary: contextSummary,
      history: history,
      onUpdateHistory: onUpdateHistory,
    ),
  );
}

class _AiCoachBody extends StatefulWidget {
  final String contextSummary;
  final List<ChatMessage> history;
  final Function(List<ChatMessage>) onUpdateHistory;

  const _AiCoachBody({
    required this.contextSummary,
    required this.history,
    required this.onUpdateHistory,
  });

  @override
  State<_AiCoachBody> createState() => _AiCoachBodyState();
}

class _AiCoachBodyState extends State<_AiCoachBody> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late List<ChatMessage> _messages;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.history);
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _sending) return;
    _msgCtrl.clear();
    setState(() {
      _sending = true;
      _messages.add(ChatMessage(role: 'user', text: clean, time: formatTimeNow()));
    });
    widget.onUpdateHistory(_messages);
    _scrollToBottom();

    final reply = await AiService.askCoach(
      prompt: clean,
      contextSummary: widget.contextSummary,
    );

    if (!mounted) return;
    setState(() {
      _sending = false;
      _messages.add(ChatMessage(role: 'assistant', text: reply, time: formatTimeNow()));
    });
    widget.onUpdateHistory(_messages);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height * 0.85;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: h,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const AiCoachOrb(size: 46),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('المساعد الذكي (AI Coach)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('متصل بالإنترنت لتوجيهك بالتغذية والتمارين', style: TextStyle(fontSize: 11.5, color: Colors.grey)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Quick interactive shortcuts
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  _shortcutChip('تحدث مع المساعد', 'مرحباً، أعطني نصيحة سريعة لليوم'),
                  _shortcutChip('ساعدني أخطط للفطور', 'ساعدني أخطط للفطور الصحي المناسب لأهدافي'),
                  _shortcutChip('راجع أسبوعي', 'راجع أسبوعي في التغذية والتمارين'),
                  _shortcutChip('خطّط تمريني', 'خطّط تمريني اليوم بناءً على هدفي'),
                ],
              ),
            ),
            const Divider(height: 16),
            Expanded(
              child: _messages.isEmpty
                  ? const Center(
                      child: Text(
                        'ابدأ المحادثة مع المساعد الذكي أو اختر أحد الاختصارات أعلاه ✨',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) {
                        final m = _messages[i];
                        final isUser = m.role == 'user';
                        return Align(
                          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? AppColors.primary
                                  : Theme.of(context).scaffoldBackgroundColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.text,
                                  style: TextStyle(
                                    color: isUser ? Colors.white : null,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  m.time,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isUser ? Colors.white70 : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (_sending)
              const Padding(
                padding: EdgeInsets.all(6),
                child: LinearProgressIndicator(color: AppColors.primary),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: 'اكتب سؤالك للمساعد الذكي...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton.small(
                    onPressed: () => _send(_msgCtrl.text),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    child: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shortcutChip(String label, String prompt) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ActionChip(
        avatar: const Icon(Icons.bolt_rounded, size: 16, color: AppColors.primary),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        onPressed: () => _send(prompt),
      ),
    );
  }
}
