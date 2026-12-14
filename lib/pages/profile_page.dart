import 'package:flutter/material.dart';
import 'package:user_eqraa/pages/create_account_page.dart';
import 'package:user_eqraa/pages/login_page.dart';
import 'package:user_eqraa/pages/onboarding_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _language = 'English';
  bool _returnReminders = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF8F7F2),
      appBar: AppBar(
        backgroundColor: Color(0xffF8F7F2),
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: const Text(
          'Profile and Settings',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        shape: const Border(bottom: BorderSide(color: Color(0xffE5E3DC))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _buildUserCard(),
          const SizedBox(height: 14),
          _buildCard([
            _buildTile(
              Icons.history,
              'Borrowing History',
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
            const Divider(height: 1, color: Color(0xffE5E3DC)),
            _buildTile(
              Icons.favorite_border,
              'Favorite Books',
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ]),
          const SizedBox(height: 14),
          _buildCard([
            _buildTile(
              Icons.translate,
              'App Language',
              trailing: _buildLanguageSwitch(),
            ),
            const Divider(height: 1, color: Color(0xffE5E3DC)),
            _buildTile(
              Icons.notifications_active_outlined,
              'Return Date Reminders',
              trailing: Icon(
                _returnReminders
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: Color(0xff245C4A),
              ),
              onTap: () {
                setState(() => _returnReminders = !_returnReminders);
              },
            ),
          ]),
          const SizedBox(height: 14),
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xffE5E3DC)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildUserCard() {
    return _buildCard([
      Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: Color(0xff245C4A),
              child: Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sara Al-Qahtani',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '+966 50 482 9103',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateAccountPage(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xffE3EDE8),
                foregroundColor: Color(0xff245C4A),
              ),
              child: const Text('Edit'),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildTile(
    IconData icon,
    String title, {
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: trailing,
      onTap: onTap,
    );
  }

  Widget _buildLanguageSwitch() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xffF0EFEA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['English', 'العربية'].map((language) {
          final selected = _language == language;
          return GestureDetector(
            onTap: () => setState(() => _language = language),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? Color(0xff245C4A) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                language,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      height: 48,
      child: TextButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const OnboardingPage()),
          );
        },
        icon: const Icon(Icons.logout),
        label: const Text('Log Out'),
        style: TextButton.styleFrom(
          backgroundColor: const Color(0xffFFDAD6),
          foregroundColor: const Color(0xff93000A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
