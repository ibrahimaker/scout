import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/message.dart';
import 'clubs_screen.dart';
import 'players_screen.dart';
import 'my_players_screen.dart';
import 'message_detail_screen.dart';
import '../services/save_service.dart';
import 'main_menu_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: isWide ? _buildWideLayout() : _buildNarrowLayout(),
      bottomNavigationBar: isWide ? null : _buildBottomNav(),
    );
  }

  Widget _buildWideLayout() {
    return Row(
      children: [
        _buildSideNav(),
        Expanded(child: _getPage(_currentIndex)),
      ],
    );
  }

  Widget _buildSideNav() {
    final provider = Provider.of<GameProvider>(context);
    final company = provider.company;

    return Container(
      width: 240,
      color: const Color(0xFF1B2838),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF0D1B2A),
            child: Column(
              children: [
                const Icon(Icons.sports_soccer, color: Color(0xFF4FC3F7), size: 36),
                const SizedBox(height: 8),
                Text(
                  company?.name ?? 'Scout Co.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  company?.budgetFormatted ?? '€0',
                  style: const TextStyle(color: Color(0xFF4FC3F7), fontSize: 14),
                ),
                Text(
                  'Week ${company?.weekNumber ?? 1} | Rep: ${company?.reputation ?? 0}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _SideNavItem(
            icon: Icons.mail,
            label: 'Inbox',
            badge: provider.unreadMessages.length,
            isSelected: _currentIndex == 0,
            onTap: () => setState(() => _currentIndex = 0),
          ),
          _SideNavItem(
            icon: Icons.search,
            label: 'Clubs',
            isSelected: _currentIndex == 1,
            onTap: () => setState(() => _currentIndex = 1),
          ),
          _SideNavItem(
            icon: Icons.person_search,
            label: 'Players',
            isSelected: _currentIndex == 2,
            onTap: () => setState(() => _currentIndex = 2),
          ),
          _SideNavItem(
            icon: Icons.group,
            label: 'My Players',
            badge: provider.myPlayers.length,
            isSelected: _currentIndex == 3,
            onTap: () => setState(() => _currentIndex = 3),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      provider.advanceWeek();
                    },
                    icon: const Icon(Icons.skip_next, size: 18),
                    label: const Text('Next Week'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4FC3F7),
                      foregroundColor: const Color(0xFF0D1B2A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _saveGame(context),
                    icon: const Icon(Icons.save, size: 18),
                    label: const Text('Save'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _quitGame(context),
                    icon: const Icon(Icons.exit_to_app, size: 18),
                    label: const Text('Quit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade300,
                      side: BorderSide(color: Colors.red.shade800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      children: [
        _buildTopBar(),
        Expanded(child: _getPage(_currentIndex)),
      ],
    );
  }

  Widget _buildTopBar() {
    final provider = Provider.of<GameProvider>(context);
    final company = provider.company;

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 8,
        bottom: 8,
      ),
      color: const Color(0xFF1B2838),
      child: Row(
        children: [
          const Icon(Icons.sports_soccer, color: Color(0xFF4FC3F7), size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company?.name ?? 'Scout Co.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${company?.budgetFormatted ?? "€0"} | Week ${company?.weekNumber ?? 1} | Rep: ${company?.reputation ?? 0}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.skip_next, color: Color(0xFF4FC3F7)),
            onPressed: () => provider.advanceWeek(),
            tooltip: 'Next Week',
          ),
          IconButton(
            icon: const Icon(Icons.save, color: Colors.white54),
            onPressed: () => _saveGame(context),
            tooltip: 'Save Game',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white54),
            color: const Color(0xFF1E3A5F),
            onSelected: (value) {
              if (value == 'quit') _quitGame(context);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'quit',
                child: Text('Quit to Menu', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final provider = Provider.of<GameProvider>(context);

    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFF1B2838),
      selectedItemColor: const Color(0xFF4FC3F7),
      unselectedItemColor: Colors.white38,
      items: [
        BottomNavigationBarItem(
          icon: Badge(
            label: Text('${provider.unreadMessages.length}'),
            isLabelVisible: provider.unreadMessages.isNotEmpty,
            child: const Icon(Icons.mail),
          ),
          label: 'Inbox',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.search),
          label: 'Clubs',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_search),
          label: 'Players',
        ),
        BottomNavigationBarItem(
          icon: Badge(
            label: Text('${provider.myPlayers.length}'),
            isLabelVisible: provider.myPlayers.isNotEmpty,
            child: const Icon(Icons.group),
          ),
          label: 'My Players',
        ),
      ],
    );
  }

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return const InboxPage();
      case 1:
        return const ClubsScreen();
      case 2:
        return const PlayersScreen();
      case 3:
        return const MyPlayersScreen();
      default:
        return const InboxPage();
    }
  }

  Future<void> _saveGame(BuildContext context) async {
    final provider = Provider.of<GameProvider>(context, listen: false);
    final saveService = SaveService();
    await saveService.saveGame(provider.exportSaveData());
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Game saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _quitGame(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E3A5F),
        title: const Text('Quit Game?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Make sure you saved before quitting.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const MainMenuScreen()),
                (route) => false,
              );
            },
            child: const Text('Quit', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final bool isSelected;
  final VoidCallback onTap;

  const _SideNavItem({
    required this.icon,
    required this.label,
    this.badge = 0,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? const Color(0xFF4FC3F7).withValues(alpha: 0.1)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isSelected ? const Color(0xFF4FC3F7) : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? const Color(0xFF4FC3F7) : Colors.white54,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ),
              if (badge > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4FC3F7).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(
                      color: Color(0xFF4FC3F7),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GameProvider>(context);
    final messages = provider.messages.reversed.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Inbox (${provider.unreadMessages.length} unread)',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Text(
                    'No messages yet.\nAdvance weeks to receive offers!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                  ),
                )
              : ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return _MessageTile(message: msg);
                  },
                ),
        ),
      ],
    );
  }
}

class _MessageTile extends StatelessWidget {
  final GameMessage message;

  const _MessageTile({required this.message});

  Color _getTypeColor() {
    switch (message.type) {
      case MessageType.offer:
        return Colors.amber;
      case MessageType.acceptance:
        return Colors.green;
      case MessageType.rejection:
        return Colors.red;
      case MessageType.negotiation:
        return Colors.orange;
      case MessageType.contractOffer:
        return Colors.purple;
      case MessageType.info:
        return const Color(0xFF4FC3F7);
    }
  }

  IconData _getTypeIcon() {
    switch (message.type) {
      case MessageType.offer:
        return Icons.local_offer;
      case MessageType.acceptance:
        return Icons.check_circle;
      case MessageType.rejection:
        return Icons.cancel;
      case MessageType.negotiation:
        return Icons.handshake;
      case MessageType.contractOffer:
        return Icons.description;
      case MessageType.info:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: message.isRead
          ? const Color(0xFF1B2838)
          : const Color(0xFF1E3A5F),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getTypeColor().withValues(alpha: 0.2),
          child: Icon(_getTypeIcon(), color: _getTypeColor(), size: 20),
        ),
        title: Text(
          message.subject,
          style: TextStyle(
            color: Colors.white,
            fontWeight: message.isRead ? FontWeight.normal : FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          'From: ${message.from} | Week ${message.weekReceived}',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
        ),
        trailing: message.requiresAction == true
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ACTION',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MessageDetailScreen(message: message),
            ),
          );
        },
      ),
    );
  }
}
