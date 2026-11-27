import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/shimmer_skeleton.dart';
import '../../provider/chat_provider.dart';
import '../../model/chat_room_model.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatefulWidget {
  final String currentUserId;
  final bool isEmbedded;

  const ChatListScreen({
    super.key,
    required this.currentUserId,
    this.isEmbedded = false,
  });

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chatProv = Provider.of<ChatProvider>(context, listen: false);
      chatProv.loadChatRooms(silent: chatProv.hasFetchedRooms);
    });

    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        Provider.of<ChatProvider>(
          context,
          listen: false,
        ).loadChatRooms(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _showNewChatDialog() {
    final provider = Provider.of<ChatProvider>(context, listen: false);
    provider.loadContacts();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _NewChatContactsSheet(
        onContactSelected: (contact) async {
          Navigator.pop(ctx);
          final convId = await provider.startConversationWith(contact.userId);
          if (convId != null && mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatDetailScreen(
                  roomId: convId,
                  roomTitle: contact.name,
                  partnerAvatar: contact.avatar,
                  partnerSubtitle: contact.subtitle,
                  currentUserId: widget.currentUserId,
                ),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    final showBack = !widget.isEmbedded && canPop;
    final chatProvider = context.watch<ChatProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.border),
        ),
        leading: showBack
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.deepForest,
                  size: 18,
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        titleSpacing: showBack ? 0 : 16,
        title: Row(
          children: [
            const Text(
              'Messages',
              style: TextStyle(
                color: AppColors.deepForest,
                fontWeight: FontWeight.w900,
                fontSize: 19,
                letterSpacing: 0,
              ),
            ),
            if (chatProvider.totalUnreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.mustardGold, width: 1.2),
                ),
                child: Text(
                  '${chatProvider.totalUnreadCount}',
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepForest,
              size: 22,
            ),
            tooltip: 'Refresh',
            onPressed: () {
              context.read<ChatProvider>().loadChatRooms();
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          // Minimalist Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                  });
                },
                style: const TextStyle(
                  color: AppColors.deepForest,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'Search chats or messages...',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                  border: InputBorder.none,
                  icon: const Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.tealDark,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),

          // Chat Rooms List
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, provider, child) {
                // Shimmer skeleton when loading initial data
                if (!provider.hasFetchedRooms ||
                    (provider.isLoadingRooms && provider.chatRooms.isEmpty)) {
                  return ShimmerLoading(
                    child: ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 6,
                      itemBuilder: (_, _) => const ChatTileSkeleton(),
                    ),
                  );
                }

                final rooms = provider.chatRooms.filterRooms(_searchQuery);

                if (rooms.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 28,
                              color: AppColors.deepForest,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'No conversations matching "$_searchQuery"'
                                : 'No conversations yet',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.deepForest,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'Try a different search term or contact name.'
                                : 'Tap "New Chat" to connect with teachers, students, or staff.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.deepForest,
                  onRefresh: () async {
                    await provider.loadChatRooms();
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 80),
                    itemCount: rooms.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      return _buildRoomCard(room);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: AppColors.deepForest,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        onPressed: _showNewChatDialog,
        icon: const Icon(
          Icons.edit_note_rounded,
          color: Colors.white,
          size: 20,
        ),
        label: const Text(
          'New Chat',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildRoomCard(ChatRoomModel room) {
    String formattedTime = '';
    if (room.lastMessageTime != null) {
      final now = DateTime.now();
      final diff = now.difference(room.lastMessageTime!);
      if (diff.inDays == 0) {
        formattedTime = DateFormat('h:mm a').format(room.lastMessageTime!);
      } else if (diff.inDays == 1) {
        formattedTime = 'Yesterday';
      } else {
        formattedTime = DateFormat('MMM d').format(room.lastMessageTime!);
      }
    }

    final hasUnread = room.unreadCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasUnread ? AppColors.tealDark : AppColors.border,
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatDetailScreen(
                  roomId: room.id,
                  roomTitle: room.partnerName,
                  partnerAvatar: room.partnerAvatar,
                  partnerSubtitle:
                      room.partnerInstitutionName ?? room.partnerRole,
                  currentUserId: widget.currentUserId,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                // Avatar with unread indicator dot
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AppAvatar(
                      imageUrl: room.partnerAvatar,
                      fallbackText: room.partnerName,
                      radius: 22,
                      fontSize: 15,
                    ),
                    if (hasUnread)
                      Positioned(
                        right: -1,
                        top: -1,
                        child: Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: AppColors.mustardGold,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),

                // Name & last message
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              room.partnerName,
                              style: TextStyle(
                                fontWeight: hasUnread
                                    ? FontWeight.w900
                                    : FontWeight.w700,
                                fontSize: 14,
                                color: AppColors.deepForest,
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formattedTime,
                            style: TextStyle(
                              fontSize: 11,
                              color: hasUnread
                                  ? AppColors.deepForest
                                  : AppColors.textMuted,
                              fontWeight: hasUnread
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              room.lastMessageText ??
                                  'Tap to view conversation',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: hasUnread
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                                fontWeight: hasUnread
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          if (hasUnread) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.deepForest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${room.unreadCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension ChatRoomFilter on List<ChatRoomModel> {
  List<ChatRoomModel> filterRooms(String query) {
    if (query.isEmpty) return this;
    return where(
      (r) =>
          r.partnerName.toLowerCase().contains(query) ||
          (r.lastMessageText != null &&
              r.lastMessageText!.toLowerCase().contains(query)),
    ).toList();
  }
}

class _NewChatContactsSheet extends StatefulWidget {
  final ValueChanged<ChatContactModel> onContactSelected;

  const _NewChatContactsSheet({required this.onContactSelected});

  @override
  State<_NewChatContactsSheet> createState() => _NewChatContactsSheetState();
}

class _NewChatContactsSheetState extends State<_NewChatContactsSheet> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            // Top Drag Handle
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Contact',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepForest,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),

            // Search Field
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (val) {
                    Provider.of<ChatProvider>(
                      context,
                      listen: false,
                    ).loadContacts(search: val);
                  },
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.deepForest,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Search contacts by name, role, class...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.tealDark,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                  ),
                ),
              ),
            ),

            // Contacts List
            Expanded(
              child: Consumer<ChatProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoadingContacts) {
                    return ShimmerLoading(
                      child: ListView.builder(
                        itemCount: 6,
                        itemBuilder: (_, _) => const ChatTileSkeleton(),
                      ),
                    );
                  }

                  if (provider.contacts.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text(
                          'No permitted contacts found.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    itemCount: provider.contacts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, idx) {
                      final contact = provider.contacts[idx];
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 2,
                            ),
                            leading: AppAvatar(
                              imageUrl: contact.avatar,
                              fallbackText: contact.name,
                              radius: 20,
                              fontSize: 14,
                            ),
                            title: Text(
                              contact.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: AppColors.deepForest,
                              ),
                            ),
                            subtitle: Text(
                              contact.subtitle ??
                                  contact.role.replaceAll('_', ' '),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            trailing: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                color: AppColors.deepForest,
                                size: 16,
                              ),
                            ),
                            onTap: () => widget.onContactSelected(contact),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
