import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/club.dart';
import 'club_detail_screen.dart';

class ClubsScreen extends StatefulWidget {
  const ClubsScreen({super.key});

  @override
  State<ClubsScreen> createState() => _ClubsScreenState();
}

class _ClubsScreenState extends State<ClubsScreen> {
  String _searchQuery = '';
  String _selectedContinent = 'All';

  final _continents = [
    'All',
    'Europe',
    'South America',
    'Africa',
    'Asia',
    'North America',
    'Oceania',
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GameProvider>(context);
    var clubs = provider.searchClubs(_searchQuery);

    if (_selectedContinent != 'All') {
      clubs = clubs.where((c) => c.continent == _selectedContinent).toList();
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search clubs, countries, leagues...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
              filled: true,
              fillColor: const Color(0xFF1E3A5F),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF4FC3F7)),
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _continents.length,
            itemBuilder: (context, index) {
              final continent = _continents[index];
              final isSelected = continent == _selectedContinent;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(
                    continent,
                    style: TextStyle(
                      color: isSelected ? const Color(0xFF0D1B2A) : Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) =>
                      setState(() => _selectedContinent = continent),
                  selectedColor: const Color(0xFF4FC3F7),
                  backgroundColor: const Color(0xFF1E3A5F),
                  checkmarkColor: const Color(0xFF0D1B2A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                '${clubs.length} clubs found',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: ListView.builder(
            itemCount: clubs.length,
            itemBuilder: (context, index) {
              final club = clubs[index];
              return _ClubTile(club: club);
            },
          ),
        ),
      ],
    );
  }
}

class _ClubTile extends StatelessWidget {
  final Club club;

  const _ClubTile({required this.club});

  String _getFlagEmoji(String country) {
    final flags = {
      'Spain': '\u{1F1EA}\u{1F1F8}',
      'England': '\u{1F3F4}\u{E0067}\u{E0062}\u{E0065}\u{E006E}\u{E0067}\u{E007F}',
      'Germany': '\u{1F1E9}\u{1F1EA}',
      'Italy': '\u{1F1EE}\u{1F1F9}',
      'France': '\u{1F1EB}\u{1F1F7}',
      'Netherlands': '\u{1F1F3}\u{1F1F1}',
      'Portugal': '\u{1F1F5}\u{1F1F9}',
      'Scotland': '\u{1F3F4}\u{E0067}\u{E0062}\u{E0073}\u{E0063}\u{E0074}\u{E007F}',
      'Turkey': '\u{1F1F9}\u{1F1F7}',
      'Austria': '\u{1F1E6}\u{1F1F9}',
      'Croatia': '\u{1F1ED}\u{1F1F7}',
      'Ukraine': '\u{1F1FA}\u{1F1E6}',
      'Russia': '\u{1F1F7}\u{1F1FA}',
      'Greece': '\u{1F1EC}\u{1F1F7}',
      'Denmark': '\u{1F1E9}\u{1F1F0}',
      'Sweden': '\u{1F1F8}\u{1F1EA}',
      'Belgium': '\u{1F1E7}\u{1F1EA}',
      'Switzerland': '\u{1F1E8}\u{1F1ED}',
      'Argentina': '\u{1F1E6}\u{1F1F7}',
      'Brazil': '\u{1F1E7}\u{1F1F7}',
      'Uruguay': '\u{1F1FA}\u{1F1FE}',
      'Chile': '\u{1F1E8}\u{1F1F1}',
      'Peru': '\u{1F1F5}\u{1F1EA}',
      'Colombia': '\u{1F1E8}\u{1F1F4}',
      'Paraguay': '\u{1F1F5}\u{1F1FE}',
      'Ecuador': '\u{1F1EA}\u{1F1E8}',
      'Bolivia': '\u{1F1E7}\u{1F1F4}',
      'Egypt': '\u{1F1EA}\u{1F1EC}',
      'Morocco': '\u{1F1F2}\u{1F1E6}',
      'Tunisia': '\u{1F1F9}\u{1F1F3}',
      'South Africa': '\u{1F1FF}\u{1F1E6}',
      'DR Congo': '\u{1F1E8}\u{1F1E9}',
      'Tanzania': '\u{1F1F9}\u{1F1FF}',
      'Nigeria': '\u{1F1F3}\u{1F1EC}',
      'Ghana': '\u{1F1EC}\u{1F1ED}',
      'Guinea': '\u{1F1EC}\u{1F1F3}',
      'Angola': '\u{1F1E6}\u{1F1F4}',
      'Saudi Arabia': '\u{1F1F8}\u{1F1E6}',
      'Iran': '\u{1F1EE}\u{1F1F7}',
      'South Korea': '\u{1F1F0}\u{1F1F7}',
      'Japan': '\u{1F1EF}\u{1F1F5}',
      'China': '\u{1F1E8}\u{1F1F3}',
      'India': '\u{1F1EE}\u{1F1F3}',
      'Thailand': '\u{1F1F9}\u{1F1ED}',
      'Malaysia': '\u{1F1F2}\u{1F1FE}',
      'Qatar': '\u{1F1F6}\u{1F1E6}',
      'UAE': '\u{1F1E6}\u{1F1EA}',
      'Uzbekistan': '\u{1F1FA}\u{1F1FF}',
      'Mexico': '\u{1F1F2}\u{1F1FD}',
      'Costa Rica': '\u{1F1E8}\u{1F1F7}',
      'Guatemala': '\u{1F1EC}\u{1F1F9}',
      'Honduras': '\u{1F1ED}\u{1F1F3}',
      'El Salvador': '\u{1F1F8}\u{1F1FB}',
      'New Zealand': '\u{1F1F3}\u{1F1FF}',
      'New Caledonia': '\u{1F1F3}\u{1F1E8}',
    };
    return flags[country] ?? '\u{26BD}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: const Color(0xFF1B2838),
      child: ListTile(
        leading: Text(
          _getFlagEmoji(club.country),
          style: const TextStyle(fontSize: 28),
        ),
        title: Text(
          club.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          '${club.league} | ${club.country}',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 12,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                5,
                (i) => Icon(
                  Icons.star,
                  size: 12,
                  color: i < (club.reputation / 20).round()
                      ? Colors.amber
                      : Colors.white12,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              club.budgetFormatted,
              style: const TextStyle(
                color: Color(0xFF4FC3F7),
                fontSize: 12,
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClubDetailScreen(club: club),
            ),
          );
        },
      ),
    );
  }
}
