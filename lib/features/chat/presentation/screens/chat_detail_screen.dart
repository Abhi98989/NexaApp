import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/fcm_service.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/shimmer_skeleton.dart';
import '../../../auth/provider/auth_provider.dart';
import '../../provider/chat_provider.dart';
import '../../model/chat_message_model.dart';

class ChatDetailScreen extends StatefulWidget {
  final String roomId;
  final String roomTitle;
  final String? partnerAvatar;
  final String? partnerSubtitle;
  final String currentUserId;

  const ChatDetailScreen({
    super.key,
    required this.roomId,
    required this.roomTitle,
    this.partnerAvatar,
    this.partnerSubtitle,
    required this.currentUserId,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    FCMService.activeChatConversationId = widget.roomId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final chatProv = Provider.of<ChatProvider>(context, listen: false);
      chatProv.clearCurrentRoom();
      chatProv.loadMessages(widget.roomId);
    });

    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) {
        Provider.of<ChatProvider>(
          context,
          listen: false,
        ).loadMessages(widget.roomId, silent: true);
      }
    });
  }

  @override
  void dispose() {
    if (FCMService.activeChatConversationId == widget.roomId) {
      FCMService.activeChatConversationId = null;
    }
    _pollingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      final authUserId = context.read<AuthProvider>().currentUser?.id ?? '';
      final myId = widget.currentUserId.isNotEmpty
          ? widget.currentUserId
          : authUserId;

      _messageController.clear();
      Future.microtask(_scrollToBottom);
      Provider.of<ChatProvider>(
        context,
        listen: false,
      ).sendMessage(widget.roomId, text, currentUserId: myId);
      Future.delayed(const Duration(milliseconds: 150), _scrollToBottom);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildDateSeparator(DateTime date) {
    final now = DateTime.now();
    String label;
    if (_isSameDay(date, now)) {
      label = 'Today';
    } else if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
      label = 'Yesterday';
    } else {
      label = DateFormat('MMMM d, yyyy').format(date);
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.deepForest,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            AppAvatar(
              imageUrl: widget.partnerAvatar,
              fallbackText: widget.roomTitle,
              radius: 19,
              fontSize: 14,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.roomTitle,
                    style: const TextStyle(
                      color: AppColors.deepForest,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.partnerSubtitle != null &&
                      widget.partnerSubtitle!.isNotEmpty)
                    Text(
                      widget.partnerSubtitle!,
                      style: const TextStyle(
                        color: AppColors.tealDark,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 22,
            ),
            tooltip: 'Refresh messages',
            onPressed: () {
              context.read<ChatProvider>().loadMessages(widget.roomId);
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          // Messages History Stream
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, provider, child) {
                // Skeletons during initial message fetch
                if (!provider.hasFetchedMessages &&
                    provider.isLoadingMessages) {
                  return const ShimmerLoading(child: ChatMessageSkeleton());
                }

                final messages = provider.currentRoomMessages;

                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.waving_hand_rounded,
                              size: 26,
                              color: AppColors.mustardGold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Say Hello!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepForest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Start the conversation by sending a message below.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final authUserId =
                    context.read<AuthProvider>().currentUser?.id ?? '';
                final effectiveUserId = widget.currentUserId.isNotEmpty
                    ? widget.currentUserId
                    : authUserId;

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe =
                        message.id.startsWith('temp_') ||
                        (effectiveUserId.isNotEmpty &&
                            message.senderId == effectiveUserId) ||
                        (authUserId.isNotEmpty &&
                            message.senderId == authUserId);

                    final showDate =
                        index == 0 ||
                        !_isSameDay(
                          messages[index - 1].timestamp,
                          message.timestamp,
                        );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showDate) _buildDateSeparator(message.timestamp),
                        _buildMessageBubble(message, isMe),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          // Message Composer Box
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _messageController,
                        maxLines: 4,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.deepForest,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Consumer<ChatProvider>(
                    builder: (context, provider, _) {
                      return InkWell(
                        onTap: provider.isSendingMessage ? null : _sendMessage,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.deepForest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: provider.isSendingMessage
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.send_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel message, bool isMe) {
    final timeStr = DateFormat('h:mm a').format(message.timestamp);
    final isPending = message.id.startsWith('temp_');

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isMe ? AppColors.deepForest : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: isMe ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isMe ? Colors.white : AppColors.deepForest,
                fontSize: 13.5,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(
                    color: isMe
                        ? Colors.white.withValues(alpha: 0.7)
                        : AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  if (isPending)
                    const Icon(
                      Icons.access_time_rounded,
                      size: 11,
                      color: Colors.white70,
                    )
                  else
                    const Icon(
                      Icons.done_all_rounded,
                      size: 13,
                      color: AppColors.mustardGold,
                    ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
