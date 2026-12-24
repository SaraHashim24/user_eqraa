import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:user_eqraa/core/resources/app_colors.dart';
import 'package:user_eqraa/models/library_notification.dart';
import 'package:user_eqraa/pages/profile_page.dart';
import 'package:user_eqraa/providers/auth_provider.dart';
import 'package:user_eqraa/services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final labels = [
      'home'.tr(),
      'explore'.tr(),
      'orders'.tr(),
      'favorites'.tr(),
      'account'.tr(),
    ];
    final pages = <Widget>[
      _HomeContent(
        onBrowse: () => setState(() => _currentIndex = 1),
        onRequests: () => setState(() => _currentIndex = 2),
      ),
      _EmptySection(title: labels[1]),
      _EmptySection(title: labels[2]),
      _EmptySection(title: labels[3]),
      ProfilePage(
        onOpenHistory: () => setState(() => _currentIndex = 2),
        onOpenFavorites: () => setState(() => _currentIndex = 3),
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: labels[0],
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: labels[1],
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: labels[2],
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: labels[3],
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: labels[4],
          ),
        ],
      ),
    );
  }
}

// بيانات تجريبية إلى حين ربط الـ API
class _Book {
  const _Book(
    this.title,
    this.author,
    this.category,
    this.price,
    this.color, {
    this.available = true,
  });

  final String title, author, category;
  final int price;
  final Color color;
  final bool available;
}

const _featured = [
  _Book(
    'Tales of the Oasis',
    'Dr. Tariq Al-Mansoor',
    'Literature',
    15,
    AppColors.literatureBook,
  ),
  _Book(
    'Houses of Damascus',
    'Lina Haddad',
    'Architecture',
    22,
    AppColors.architectureBook,
  ),
];
const _popular = [
  _Book(
    'Botanical Atlas',
    'Dr. Noura Al-Salem',
    'Science',
    18,
    AppColors.scienceBook,
  ),
  _Book(
    'Star Orbits',
    'Kareem Al-Hassan',
    'Astronomy',
    20,
    AppColors.astronomyBook,
    available: false,
  ),
];
const _recent = [
  _Book(
    'Modern Ceramic Craft',
    'Salma Al-Dosari',
    'Arts',
    14,
    AppColors.artsBook,
  ),
  _Book(
    'History of Type & Print',
    'Waleed Al-Zahrani',
    'Design',
    16,
    AppColors.designBook,
  ),
];
const _categories = [
  'All Books',
  'Literature',
  'Architecture',
  'Science',
  'Arts',
  'Design',
];

class _HomeContent extends StatefulWidget {
  const _HomeContent({required this.onBrowse, required this.onRequests});

  final VoidCallback onBrowse, onRequests;

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  String _category = 'All Books';
  String _query = '';
  final Set<String> _favorites = {'Tales of the Oasis', 'Star Orbits'};

  List<_Book> _filter(List<_Book> books) => books
      .where(
        (b) =>
            (_category == 'All Books' || b.category == _category) &&
            '${b.title} ${b.author} ${b.category}'.toLowerCase().contains(
              _query.trim().toLowerCase(),
            ),
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().user?.name ?? '';
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : 'Good evening';
    final featured = _filter(_featured);
    final popular = _filter(_popular);
    final recent = _filter(_recent);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    // المحتوى إنجليزي كما في التصميم، لذلك الاتجاه LTR
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/images/logo.jpg',
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Eqraa Library',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      Text(
                        name.isEmpty ? greeting : '$greeting, $name',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.outlined(
                  onPressed: widget.onRequests,
                  icon: const Badge(
                    label: Text('2'),
                    child: Icon(Icons.shopping_bag_outlined),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.outlined(
                  onPressed: _showNotifications,
                  icon: const Badge(child: Icon(Icons.notifications_none)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search by title, author, or category...',
                prefixIcon: Icon(Icons.search),
                suffixIcon: Icon(Icons.tune),
              ),
            ),
            _header('Browse Categories', 'See All'),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final c in _categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _category == c ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ),
                ],
              ),
            ),
            if (featured.isEmpty && popular.isEmpty && recent.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No books found')),
              ),
            if (featured.isNotEmpty) ...[
              _header('Featured Books', 'Curated Picks'),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final book in featured)
                      SizedBox(width: 290, child: _wideCard(book)),
                  ],
                ),
              ),
            ],
            if (popular.isNotEmpty) ...[
              _header('Popular Books', 'View More'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < 2; i++)
                    Expanded(
                      child: i < popular.length
                          ? _gridCard(popular[i])
                          : const SizedBox(),
                    ),
                ],
              ),
            ],
            if (recent.isNotEmpty) ...[
              _header('Recently Added', 'Browse All'),
              for (final book in recent) _wideCard(book),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showNotifications() => showDialog<void>(
    context: context,
    builder: (_) => const _NotificationsDialog(),
  );

  Widget _header(String title, String action) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
        TextButton(onPressed: widget.onBrowse, child: Text(action)),
      ],
    ),
  );

  // غلاف مؤقت: استبدله بـ Image.asset أو Image.network لاحقًا
  Widget _cover(_Book book, double width, double height) => Container(
    width: width,
    height: height,
    padding: const EdgeInsets.all(6),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: book.color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      book.title,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 11),
    ),
  );

  Widget _heart(_Book book) {
    final liked = _favorites.contains(book.title);
    return IconButton.filledTonal(
      visualDensity: VisualDensity.compact,
      onPressed: () => setState(
        () =>
            liked ? _favorites.remove(book.title) : _favorites.add(book.title),
      ),
      icon: Icon(
        liked ? Icons.favorite : Icons.favorite_border,
        size: 18,
        color: AppColors.primary,
      ),
    );
  }

  Widget _priceRow(_Book book) => Row(
    children: [
      Expanded(child: Text('${book.price} SAR')),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: book.available
              ? AppColors.availableBackground
              : AppColors.borrowedBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          book.available ? 'Available' : 'Borrowed',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: book.available
                ? AppColors.availableForeground
                : AppColors.borrowedForeground,
          ),
        ),
      ),
    ],
  );

  Widget _info(_Book book) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        book.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      Text(
        book.author,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
      const SizedBox(height: 8),
      _priceRow(book),
    ],
  );

  Widget _wideCard(_Book book) => Card(
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          _cover(book, 60, 90),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        book.category,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    _heart(book),
                  ],
                ),
                _info(book),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _gridCard(_Book book) => Card(
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _cover(book, double.infinity, 150),
              Positioned(top: 2, right: 2, child: _heart(book)),
            ],
          ),
          const SizedBox(height: 8),
          Text(book.category, style: const TextStyle(fontSize: 11)),
          _info(book),
        ],
      ),
    ),
  );
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.library_books_outlined,
                size: 48,
                color: colors.primary,
              ),
              const SizedBox(height: 14),
              Text(
                'feature_not_connected'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsDialog extends StatefulWidget {
  const _NotificationsDialog();

  @override
  State<_NotificationsDialog> createState() => _NotificationsDialogState();
}

class _NotificationsDialogState extends State<_NotificationsDialog> {
  late Future<List<LibraryNotification>> _notifications;
  String? _actionError;

  @override
  void initState() {
    super.initState();
    _notifications = context.read<AuthProvider>().getNotifications();
  }

  void _reload() {
    setState(() {
      _actionError = null;
      _notifications = context.read<AuthProvider>().getNotifications();
    });
  }

  Future<void> _perform(Future<void> Function() action) async {
    try {
      await action();
      if (mounted) _reload();
    } on ApiException catch (error) {
      if (mounted) setState(() => _actionError = error.message);
    } on StateError catch (error) {
      if (mounted) setState(() => _actionError = error.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text('notifications'.tr())),
          IconButton(
            tooltip: 'mark_all_read'.tr(),
            onPressed: () => _perform(auth.markAllNotificationsRead),
            icon: const Icon(Icons.done_all),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        height: 360,
        child: Column(
          children: [
            if (_actionError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _actionError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Expanded(
              child: FutureBuilder<List<LibraryNotification>>(
                future: _notifications,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    final message = snapshot.error is ApiException
                        ? (snapshot.error as ApiException).message
                        : 'notifications_failed'.tr();
                    return Center(
                      child: Text(message, textAlign: TextAlign.center),
                    );
                  }
                  final notifications = snapshot.data!;
                  if (notifications.isEmpty) {
                    return Center(child: Text('notifications_empty'.tr()));
                  }
                  return ListView.separated(
                    itemCount: notifications.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          notification.isRead
                              ? Icons.notifications_none
                              : Icons.notifications_active,
                        ),
                        title: Text(notification.message),
                        onTap: notification.isRead
                            ? null
                            : () => _perform(
                                () =>
                                    auth.markNotificationRead(notification.id),
                              ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!notification.isRead)
                              IconButton(
                                tooltip: 'mark_read'.tr(),
                                onPressed: () => _perform(
                                  () => auth.markNotificationRead(
                                    notification.id,
                                  ),
                                ),
                                icon: const Icon(Icons.done),
                              ),
                            IconButton(
                              tooltip: 'delete_notification'.tr(),
                              onPressed: () => _perform(
                                () => auth.deleteNotification(notification.id),
                              ),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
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
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('ok'.tr()),
        ),
      ],
    );
  }
}
