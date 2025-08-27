import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui';

import '../../app/app_settings.dart';
import '../../app/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/quote_card.dart';
import '../../shared/theme_background.dart';

// --- Enhanced Data Models ---
class QuickAccessItem {
  const QuickAccessItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.tabIndex,
    this.color,
  });

  final IconData icon;
  final String title;
  final String description;
  final int tabIndex;
  final Color? color;
}

class PhilosopherQuote {
  const PhilosopherQuote({
    required this.text,
    required this.author,
    required this.source,
    this.category,
  });

  final String text;
  final String author;
  final String source;
  final String? category;
}

// --- Responsive Constants ---
class _ResponsiveConstants {
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;

  static double getHorizontalPadding(double width) {
    if (width < mobileBreakpoint) return 16.0;
    if (width < tabletBreakpoint) return 20.0;
    return 24.0;
  }
}

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;
  final VoidCallback? onRefreshQuotes;

  const HomeScreen({
    super.key,
    this.onNavigateToTab,
    this.onRefreshQuotes,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late PageController _pageController;
  int _currentQuoteIndex = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // --- Compact Spacing Constants ---
  static const _smallVerticalSpace = SizedBox(height: 8);
  static const _mediumVerticalSpace = SizedBox(height: 16);
  static const _largeVerticalSpace = SizedBox(height: 20);
  static const _sectionSpacing = SizedBox(height: 24);

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final settings = context.watch<AppSettings>();
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;

    final quickAccessItems = _getQuickAccessItems(t);
    final quotes = _getQuotes(t);

    return ThemeBackground(
      theme: settings.globalTheme,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        semanticChildCount: 5,
        slivers: [
          _buildGreekAppBar(context, t, settings),
          _buildEnhancedWelcomeSection(context, t, screenWidth),
          _sectionSpacing.asSliver(),
          _buildSectionHeader(context, t.quickAccess, Icons.apps_outlined),
          _smallVerticalSpace.asSliver(),
          _buildEnhancedQuickAccessSection(context, quickAccessItems, screenWidth),
          _sectionSpacing.asSliver(),
          _buildSectionHeader(context, t.dailyQuotes, Icons.auto_stories_outlined),
          _smallVerticalSpace.asSliver(),
          _buildSwipeableQuoteSection(context, quotes, screenWidth),
          _sectionSpacing.asSliver(),
          _buildSectionHeader(context, t.discoverMore, Icons.explore_outlined),
          _smallVerticalSpace.asSliver(),
          _buildDiscoverSection(context, t, screenWidth),
          _buildBottomSpacing(screenWidth),
        ],
      ),
    );
  }

  // --- Compact Greek-Style App Bar with Frosted Glass Effect ---
  Widget _buildGreekAppBar(BuildContext context, AppLocalizations t, AppSettings settings) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        title: Hero(
          tag: 'app_title',
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance,
                      size: 20,
                      color: _getGreekAccentColor(settings.globalTheme),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      t.appTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        centerTitle: true,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Theme.of(context).colorScheme.surface.withOpacity(0.3),
                Theme.of(context).colorScheme.surface.withOpacity(0.8),
              ],
              stops: const [0.0, 0.6, 1.0],
            ),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _getGreekAccentColor(settings.globalTheme).withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getGreekAccentColor(GlobalTheme theme) {
    switch (theme) {
      case GlobalTheme.cosmic:
        return AppTheme.colorGold;
      case GlobalTheme.horizon:
        return AppTheme.horizonGolden;
      default:
        return AppTheme.colorGold;
    }
  }

  // --- Compact Welcome Section with Greek Motifs ---
  Widget _buildEnhancedWelcomeSection(BuildContext context, AppLocalizations t, double screenWidth) {
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();
    final horizontalPadding = _ResponsiveConstants.getHorizontalPadding(screenWidth);

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      sliver: SliverToBoxAdapter(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Hero(
            tag: 'welcome_card',
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.colorScheme.primaryContainer.withOpacity(0.2),
                    theme.colorScheme.secondaryContainer.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
                border: Border.all(
                  color: _getGreekAccentColor(settings.globalTheme).withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    spreadRadius: 0,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _getGreekAccentColor(settings.globalTheme).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _getGreekAccentColor(settings.globalTheme).withOpacity(0.3),
                                ),
                              ),
                              child: Icon(
                                Icons.account_balance,
                                color: _getGreekAccentColor(settings.globalTheme),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Χαῖρε! ${t.user}',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: _getGreekAccentColor(settings.globalTheme),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  Text(
                                    'Welcome to the Agora',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          height: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                _getGreekAccentColor(settings.globalTheme).withOpacity(0.3),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Embark on a journey through the wisdom of ages, where ancient philosophy meets modern understanding.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.4,
                            color: theme.colorScheme.onSurface.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Enhanced Quick Access Items ---
  List<QuickAccessItem> _getQuickAccessItems(AppLocalizations t) => [
    const QuickAccessItem(
      icon: Icons.forum_outlined,
      title: 'Agora',
      description: 'Enter the ancient marketplace of ideas where philosophers gather to discuss, debate, and share wisdom.',
      tabIndex: 1,
      color: Color(0xFF4A90E2),
    ),
    const QuickAccessItem(
      icon: Icons.psychology_outlined,
      title: 'Thinkers',
      description: 'Explore the minds and teachings of history\'s greatest philosophers from ancient to modern times.',
      tabIndex: 2,
      color: Color(0xFF7ED321),
    ),
    const QuickAccessItem(
      icon: Icons.timeline_outlined,
      title: 'Timeline',
      description: 'Journey through the chronological evolution of philosophical thought across civilizations.',
      tabIndex: 3,
      color: Color(0xFFFF9500),
    ),
    const QuickAccessItem(
      icon: Icons.auto_awesome_outlined,
      title: 'Euthosophie',
      description: 'Discover my personal philosophical ideology bridging ancient wisdom with contemporary insights.',
      tabIndex: 4,
      color: Color(0xFF9013FE),
    ),
  ];

  List<PhilosopherQuote> _getQuotes(AppLocalizations t) => [
    PhilosopherQuote(
      text: t.sampleQuote,
      author: 'Socrates',
      source: 'Apology',
      category: 'Ethics',
    ),
    PhilosopherQuote(
      text: t.secondQuote,
      author: 'Marcus Aurelius',
      source: 'Meditations',
      category: 'Stoicism',
    ),
    const PhilosopherQuote(
      text: 'We are what we repeatedly do. Excellence, then, is not an act, but a habit.',
      author: 'Aristotle',
      source: 'Nicomachean Ethics',
      category: 'Ethics',
    ),
  ];

  // --- Compact Section Header ---
  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = _ResponsiveConstants.getHorizontalPadding(screenWidth);
    final settings = context.watch<AppSettings>();

    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Semantics(
          header: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _getGreekAccentColor(settings.globalTheme).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _getGreekAccentColor(settings.globalTheme).withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: _getGreekAccentColor(settings.globalTheme),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _getGreekAccentColor(settings.globalTheme),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Compact Quick Access Section ---
  Widget _buildEnhancedQuickAccessSection(BuildContext context, List<QuickAccessItem> items, double screenWidth) {
    final horizontalPadding = _ResponsiveConstants.getHorizontalPadding(screenWidth);

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final item = items[index];
            return Padding(
              padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 12),
              child: _buildQuickAccessItem(context, item),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }

  Widget _buildQuickAccessItem(BuildContext context, QuickAccessItem item) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      label: '${item.title}: ${item.description}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => widget.onNavigateToTab?.call(item.tabIndex),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: item.color?.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: item.color?.withOpacity(0.2) ?? Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: item.color?.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: item.color?.withOpacity(0.3) ?? Colors.transparent,
                    ),
                  ),
                  child: Icon(
                    item.icon,
                    size: 24,
                    color: item.color,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: item.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.3,
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: item.color?.withOpacity(0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Compact Swipeable Quote Section ---
  Widget _buildSwipeableQuoteSection(BuildContext context, List<PhilosopherQuote> quotes, double screenWidth) {
    final horizontalPadding = _ResponsiveConstants.getHorizontalPadding(screenWidth);

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      sliver: SliverToBoxAdapter(
        child: Column(
          children: [
            SizedBox(
              height: 160,
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentQuoteIndex = index;
                  });
                },
                itemCount: quotes.length,
                itemBuilder: (context, index) {
                  final quote = quotes[index];
                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      double value = 1.0;
                      if (_pageController.position.haveDimensions) {
                        value = _pageController.page! - index;
                        value = (1 - (value.abs() * 0.3)).clamp(0.0, 1.0);
                      }

                      return Center(
                        child: SizedBox(
                          height: Curves.easeOut.transform(value) * 160,
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.colorGold.withOpacity(0.1),
                            Colors.transparent,
                            AppTheme.colorGold.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.colorGold.withOpacity(0.3),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            spreadRadius: 0,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.format_quote,
                            size: 24,
                            color: AppTheme.colorGold.withOpacity(0.7),
                          ),
                          const SizedBox(height: 10),
                          Flexible(
                            child: Text(
                              quote.text,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                height: 1.3,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '— ${quote.author}',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.colorGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                quotes.length,
                    (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentQuoteIndex == index ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _currentQuoteIndex == index
                        ? AppTheme.colorGold
                        : AppTheme.colorGold.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Compact Discover Section ---
  Widget _buildDiscoverSection(BuildContext context, AppLocalizations t, double screenWidth) {
    final horizontalPadding = _ResponsiveConstants.getHorizontalPadding(screenWidth);
    final settings = context.watch<AppSettings>();

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      sliver: SliverToBoxAdapter(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                _getGreekAccentColor(settings.globalTheme).withOpacity(0.1),
                Colors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: _getGreekAccentColor(settings.globalTheme).withOpacity(0.3),
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _getGreekAccentColor(settings.globalTheme).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: _getGreekAccentColor(settings.globalTheme),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.chooseIdeology,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _getGreekAccentColor(settings.globalTheme),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                t.ideologyDescription,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => widget.onNavigateToTab?.call(4),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _getGreekAccentColor(settings.globalTheme),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        t.exploreNow,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Responsive Bottom Spacing ---
  Widget _buildBottomSpacing(double screenWidth) {
    final bottomPadding = screenWidth < _ResponsiveConstants.mobileBreakpoint ? 24.0 : 32.0;
    return SliverToBoxAdapter(
      child: SizedBox(height: bottomPadding),
    );
  }
}

// --- Enhanced Extension ---
extension WidgetToSliver on Widget {
  SliverToBoxAdapter asSliver() => SliverToBoxAdapter(child: this);
}