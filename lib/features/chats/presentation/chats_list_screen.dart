import 'dart:ui';

import 'package:flutter/material.dart';

import '../data/mock_chat_repository.dart';
import 'chat_screen.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  final MockChatRepository _repository = MockChatRepository();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<ChatListItemModel>> _futureChats;

  int _selectedBottomIndex = 1;
  String _selectedFilter = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _futureChats = _repository.loadChatListItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reloadChats() async {
    setState(() {
      _futureChats = _repository.loadChatListItems();
    });
    await _futureChats;
  }

  List<ChatListItemModel> _applyFilters(List<ChatListItemModel> chats) {
    var filtered = chats;

    if (_selectedFilter != 'all') {
      filtered =
          filtered.where((chat) => chat.chatType == _selectedFilter).toList();
    }

    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((chat) {
        return chat.title.toLowerCase().contains(query) ||
            chat.subtitle.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  void _showSoon(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: FutureBuilder<List<ChatListItemModel>>(
              future: _futureChats,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Ошибка загрузки: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final chats = _applyFilters(snapshot.data ?? []);

                return RefreshIndicator(
                  onRefresh: _reloadChats,
                  edgeOffset: 120,
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _TopHeader(
                                onEditTap: () => _showSoon('Редактирование будет позже'),
                                onAddTap: () => _showSoon('Создание чата будет позже'),
                                onComposeTap: () => _showSoon('Новое сообщение будет позже'),
                              ),
                              const SizedBox(height: 18),
                              _SearchField(
                                controller: _searchController,
                                searchQuery: _searchQuery,
                                onChanged: (value) {
                                  setState(() {
                                    _searchQuery = value;
                                  });
                                },
                                onClear: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              ),
                              const SizedBox(height: 14),
                              _FilterTabs(
                                selectedFilter: _selectedFilter,
                                onSelected: (value) {
                                  setState(() {
                                    _selectedFilter = value;
                                  });
                                },
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
                      ),
                      if (chats.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyChatsView(),
                        )
                      else
                        SliverList.separated(
                          itemCount: chats.length,
                          itemBuilder: (context, index) {
                            final chat = chats[index];
                            return _ChatTile(
                              chat: chat,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatScreen(chatId: chat.chatId),
                                  ),
                                );

                                if (mounted) {
                                  _reloadChats();
                                }
                              },
                            );
                          },
                          separatorBuilder: (_, __) => Divider(
                            height: 1,
                            indent: 88,
                            endIndent: 16,
                            color: Colors.white.withOpacity(0.06),
                          ),
                        ),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: 120),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          _FloatingBottomBar(
            selectedIndex: _selectedBottomIndex,
            onSelected: (index) {
              setState(() {
                _selectedBottomIndex = index;
              });

              if (index != 1) {
                _showSoon('Этот раздел пока в разработке');
              }
            },
          ),
          Positioned(
            right: 16,
            bottom: 34,
            child: _FloatingSearchButton(
              onTap: () => _showSoon('Глобальный поиск будет позже'),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  final VoidCallback onEditTap;
  final VoidCallback onAddTap;
  final VoidCallback onComposeTap;

  const _TopHeader({
    required this.onEditTap,
    required this.onAddTap,
    required this.onComposeTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PillActionButton(
          label: 'Изм.',
          onTap: onEditTap,
        ),
        const Spacer(),
        Row(
          children: [
            const _MiniAvatarStack(),
            const SizedBox(width: 10),
            Text(
              'Чаты',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        const Spacer(),
        _IconPillButton(
          onTap: onAddTap,
          icon: Icons.add,
        ),
        const SizedBox(width: 8),
        _IconPillButton(
          onTap: onComposeTap,
          icon: Icons.edit_outlined,
        ),
      ],
    );
  }
}

class _MiniAvatarStack extends StatelessWidget {
  const _MiniAvatarStack();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 28,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            child: _smallAvatar(const Color(0xFF67B7FF), 'A'),
          ),
          Positioned(
            left: 14,
            child: _smallAvatar(const Color(0xFF8D8D93), 'T'),
          ),
          Positioned(
            left: 28,
            child: _smallAvatar(const Color(0xFF5B8CFF), 'U'),
          ),
        ],
      ),
    );
  }

  Widget _smallAvatar(Color color, String letter) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF0F0F10),
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String searchQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchField({
    required this.controller,
    required this.searchQuery,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFF232326),
        borderRadius: BorderRadius.circular(26),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          hintText: 'Поиск',
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.38),
            fontSize: 18,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: Colors.white.withOpacity(0.45),
            size: 28,
          ),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
            onPressed: onClear,
            icon: Icon(
              Icons.close_rounded,
              color: Colors.white.withOpacity(0.5),
            ),
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onSelected;

  const _FilterTabs({
    required this.selectedFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = const [
      ('all', 'Все'),
      ('private', 'Личные'),
      ('group', 'Группы'),
      ('channel', 'Каналы'),
      ('bots', 'Bots'),
    ];

    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
        color: Colors.black.withOpacity(0.12),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final (value, label) = tabs[index];
          final isSelected = selectedFilter == value;

          return GestureDetector(
            onTap: () => onSelected(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF3A3A3D) : Colors.transparent,
                borderRadius: BorderRadius.circular(24),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: Colors.white.withOpacity(isSelected ? 1 : 0.88),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final ChatListItemModel chat;
  final VoidCallback onTap;

  const _ChatTile({
    required this.chat,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final titleLetter = chat.title.isNotEmpty ? chat.title[0].toUpperCase() : '?';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _avatarGradient(chat.chatType),
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    titleLetter,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (chat.isOnline)
                  Positioned(
                    right: 3,
                    bottom: 3,
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: const Color(0xFF34C759),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF0F0F10),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          chat.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _ChatTypeMark(chatType: chat.chatType),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chat.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.2,
                      color: Colors.white.withOpacity(
                        chat.unreadCount > 0 ? 0.90 : 0.55,
                      ),
                      fontWeight:
                      chat.unreadCount > 0 ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.time,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.58),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                if (chat.unreadCount > 0)
                  Container(
                    constraints: const BoxConstraints(minWidth: 24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFAF52DE),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      chat.unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  Icon(
                    Icons.push_pin_rounded,
                    size: 22,
                    color: Colors.white.withOpacity(0.34),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _avatarGradient(String chatType) {
    switch (chatType) {
      case 'group':
        return const [Color(0xFF54D38A), Color(0xFF8BE15B)];
      case 'channel':
        return const [Color(0xFF5AC8FA), Color(0xFF3478F6)];
      case 'private':
      default:
        return const [Color(0xFF6EA8FF), Color(0xFF7B61FF)];
    }
  }
}

class _ChatTypeMark extends StatelessWidget {
  final String chatType;

  const _ChatTypeMark({
    required this.chatType,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;

    switch (chatType) {
      case 'group':
        icon = Icons.group_rounded;
        break;
      case 'channel':
        icon = Icons.campaign_rounded;
        break;
      case 'private':
      default:
        icon = Icons.lock_outline_rounded;
        break;
    }

    return Icon(
      icon,
      size: 16,
      color: Colors.white.withOpacity(0.46),
    );
  }
}

class _PillActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PillActionButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: const Color(0xFF17171A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.10)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _IconPillButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconPillButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF17171A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.10)),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 24),
      ),
    );
  }
}

class _FloatingBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _FloatingBottomBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 18,
      right: 96,
      bottom: 18,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 86,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _BottomBarItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Контакты',
                  selected: selectedIndex == 0,
                  onTap: () => onSelected(0),
                ),
                _BottomBarItem(
                  icon: Icons.chat_bubble_rounded,
                  label: 'Чаты',
                  selected: selectedIndex == 1,
                  onTap: () => onSelected(1),
                ),
                _BottomBarItem(
                  icon: Icons.settings_outlined,
                  label: 'Настройки',
                  selected: selectedIndex == 2,
                  onTap: () => onSelected(2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BottomBarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = const Color(0xFFD06DFB);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? Colors.white.withOpacity(0.08) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 24,
                color: selected ? activeColor : Colors.white.withOpacity(0.88),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? activeColor : Colors.white.withOpacity(0.88),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingSearchButton extends StatelessWidget {
  final VoidCallback onTap;

  const _FloatingSearchButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Material(
          color: Colors.white.withOpacity(0.07),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 76,
              height: 76,
              child: Icon(
                Icons.search_rounded,
                size: 38,
                color: Colors.white.withOpacity(0.92),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyChatsView extends StatelessWidget {
  const _EmptyChatsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 58,
              color: Colors.white.withOpacity(0.7),
            ),
            const SizedBox(height: 14),
            const Text(
              'Чаты пока пустые',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Создай первый диалог, группу или канал',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withOpacity(0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}