import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'models/spending.dart';
import 'providers/expense_provider.dart';
import 'services/firebase_service.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// =============================================================================
// LOCALIZATION (English + Arabic)
// =============================================================================

const Map<String, Map<String, String>> kStrings = {
  'en': {
    'home': 'Home',
    'trends': 'Trends',
    'goals': 'Goals',
    'settings': 'Settings',
    'totalSpent': 'Total spent this month',
    'addTo': 'Add to',
    'amount': 'Amount',
    'noteOptional': 'Note (optional)',
    'saveExpense': 'Save expense',
    'enterValidAmount': 'Enter a valid amount',
    'newCategory': 'New category',
    'name': 'Name',
    'icon': 'Icon',
    'addCategory': 'Add category',
    'enterCategoryName': 'Enter a category name',
    'categoryHint': 'e.g. Groceries',
    'highestSpending': 'Highest spending',
    'spendingByCategory': 'Spending by category',
    'noCategories': 'No categories yet',
    'monthlyOverall': 'Monthly overall',
    'perCategory': 'Per category',
    'setGoal': 'Set goal',
    'saveGoal': 'Save goal',
    'targetAmount': 'Target amount',
    'overallGoalTitle': 'Overall monthly goal',
    'goalFor': 'Goal',
    'darkMode': 'Dark mode',
    'language': 'Language',
    'currency': 'Currency',
    'appearance': 'Appearance',
    'preferences': 'Preferences',
    'expenses': 'Expenses',
    'noExpenses': 'No expenses yet',
    'expenseDeleted': 'Expense deleted',
    'undo': 'Undo',
    'vsLastMonth': 'vs last month',
    'avgPerDay': 'Average per day',
    'biggestExpense': 'Biggest expense',
    'biggestIncrease': 'Biggest increase',
    'insights': 'Insights',
    'lastSixMonths': 'Last 6 months',
    'monthlySummary': 'Monthly summary',
    'totalSpentMonth': 'Total spent',
    'noData': 'No spending recorded this month',
    'thisMonth': 'This month',
    'cat_food': 'Food',
    'cat_transport': 'Transport',
    'cat_bills': 'Bills',
    'cat_fun': 'Fun',
  },
  'ar': {
    'home': 'الرئيسية',
    'trends': 'الاتجاهات',
    'goals': 'الأهداف',
    'settings': 'الإعدادات',
    'totalSpent': 'إجمالي المصروفات هذا الشهر',
    'addTo': 'إضافة إلى',
    'amount': 'المبلغ',
    'noteOptional': 'ملاحظة (اختياري)',
    'saveExpense': 'حفظ المصروف',
    'enterValidAmount': 'أدخل مبلغًا صحيحًا',
    'newCategory': 'فئة جديدة',
    'name': 'الاسم',
    'icon': 'الأيقونة',
    'addCategory': 'إضافة فئة',
    'enterCategoryName': 'أدخل اسم الفئة',
    'categoryHint': 'مثال: بقالة',
    'highestSpending': 'الأعلى إنفاقًا',
    'spendingByCategory': 'المصروفات حسب الفئة',
    'noCategories': 'لا توجد فئات بعد',
    'monthlyOverall': 'الإجمالي الشهري',
    'perCategory': 'لكل فئة',
    'setGoal': 'حدد هدفًا',
    'saveGoal': 'حفظ الهدف',
    'targetAmount': 'المبلغ المستهدف',
    'overallGoalTitle': 'الهدف الشهري الإجمالي',
    'goalFor': 'هدف',
    'darkMode': 'الوضع الداكن',
    'language': 'اللغة',
    'currency': 'العملة',
    'appearance': 'المظهر',
    'preferences': 'التفضيلات',
    'expenses': 'المصروفات',
    'noExpenses': 'لا توجد مصروفات بعد',
    'expenseDeleted': 'تم حذف المصروف',
    'undo': 'تراجع',
    'vsLastMonth': 'مقارنة بالشهر الماضي',
    'avgPerDay': 'المتوسط اليومي',
    'biggestExpense': 'أكبر مصروف',
    'biggestIncrease': 'أكبر زيادة',
    'insights': 'رؤى',
    'lastSixMonths': 'آخر 6 أشهر',
    'monthlySummary': 'الملخص الشهري',
    'totalSpentMonth': 'إجمالي المصروفات',
    'noData': 'لا توجد مصروفات مسجلة هذا الشهر',
    'thisMonth': 'هذا الشهر',
    'cat_food': 'الطعام',
    'cat_transport': 'المواصلات',
    'cat_bills': 'الفواتير',
    'cat_fun': 'ترفيه',
  },
};

const Map<String, List<String>> kMonths = {
  'en': [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ],
  'ar': [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ],
};

// =============================================================================
// SETTINGS (persisted with shared_preferences)
// =============================================================================

class AppSettings extends ChangeNotifier {
  static const _kDark = 'darkMode';
  static const _kLang = 'language';
  static const _kCurrency = 'currency';

  bool darkMode = false;
  String language = 'en'; // 'en' | 'ar'
  String currency = 'EGP';

  bool get isArabic => language == 'ar';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    darkMode = prefs.getBool(_kDark) ?? false;
    language = prefs.getString(_kLang) ?? 'en';
    currency = prefs.getString(_kCurrency) ?? 'EGP';
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDark, value);
  }

  Future<void> setLanguage(String value) async {
    language = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLang, value);
  }

  Future<void> setCurrency(String value) async {
    currency = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCurrency, value);
  }

  String t(String key) =>
      kStrings[language]?[key] ?? kStrings['en']![key] ?? key;
}

/// One shared instance for the whole app.
final AppSettings settings = AppSettings();

/// Shortcut for translated strings.
String t(String key) => settings.t(key);

String monthName(int month) => kMonths[settings.language]![month - 1];

String monthLabel(DateTime d) => '${monthName(d.month)} ${d.year}';

String shortMonth(DateTime d) {
  final n = monthName(d.month);
  return settings.isArabic ? n : n.substring(0, 3);
}

String dateLabel(DateTime d) => '${d.day} ${monthName(d.month)} ${d.year}';

String fmt(double v) => v.toStringAsFixed(0);

// =============================================================================
// THEME / PALETTE
// =============================================================================

class Palette {
  final Color bg;
  final Color card;
  final Color text;
  final Color muted;
  final Color field;
  final Color border;
  final Color shadow;

  const Palette({
    required this.bg,
    required this.card,
    required this.text,
    required this.muted,
    required this.field,
    required this.border,
    required this.shadow,
  });

  static const light = Palette(
    bg: Color(0xFFF7F8FC),
    card: Colors.white,
    text: Color(0xFF1E293B),
    muted: Color(0xFF94A3B8),
    field: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    shadow: Color(0x0F000000),
  );

  static const dark = Palette(
    bg: Color(0xFF0F172A),
    card: Color(0xFF1E293B),
    text: Color(0xFFF1F5F9),
    muted: Color(0xFF94A3B8),
    field: Color(0xFF0F172A),
    border: Color(0xFF334155),
    shadow: Color(0x00000000),
  );
}

extension PaletteX on BuildContext {
  Palette get pal => Theme.of(this).brightness == Brightness.dark
      ? Palette.dark
      : Palette.light;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Soft background tint for an icon badge, adapted to light/dark mode.
  Color tint(Color c) => c.withValues(alpha: isDark ? 0.22 : 0.14);
}

ThemeData buildTheme(Brightness b) {
  final p = b == Brightness.dark ? Palette.dark : Palette.light;
  return ThemeData(
    brightness: b,
    useMaterial3: true,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF2563EB),
      brightness: b,
    ),
  );
}

// =============================================================================
// MODELS (in-memory for now)
// =============================================================================

extension CategoryLabel on SpendCategory {
  String get displayName => nameKey != null ? t(nameKey!) : name;
}

const List<String> kCurrencies = ['EGP', 'USD', 'EUR', 'SAR'];

// =============================================================================
// APP ROOT
// =============================================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await settings.load();
  runApp(
    ChangeNotifierProvider.value(
      value: settings,
      child: Startup(
        connect: () async {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
          return FirebaseService.connect();
        },
      ),
    ),
  );
}

class Startup extends StatefulWidget {
  final Future<FirebaseService> Function() connect;
  const Startup({super.key, required this.connect});
  @override
  State<Startup> createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  late Future<FirebaseService> connection = _connect();
  Future<FirebaseService> _connect() =>
      widget.connect().timeout(const Duration(seconds: 20));
  @override
  Widget build(BuildContext context) => FutureBuilder<FirebaseService>(
    future: connection,
    builder: (context, result) {
      if (result.hasData) {
        return ChangeNotifierProvider(
          create: (_) => ExpenseProvider(result.requireData),
          child: const MasroufiApp(),
        );
      }
      if (result.hasError) {
        debugPrint('Firebase startup failed: ${result.error}');
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ConnectionStatus(
          failed: result.hasError,
          retry: () => setState(() => connection = _connect()),
        ),
      );
    },
  );
}

class ConnectionStatus extends StatelessWidget {
  final bool failed;
  final VoidCallback retry;
  const ConnectionStatus({
    super.key,
    required this.failed,
    required this.retry,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: failed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  settings.isArabic
                      ? 'تعذر تحميل البيانات. تحقق من الاتصال وحاول مرة أخرى.'
                      : 'Could not load data. Check your connection and try again.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: retry,
                  child: Text(settings.isArabic ? 'إعادة المحاولة' : 'Retry'),
                ),
              ],
            )
          : const CircularProgressIndicator(),
    ),
  );
}

class MasroufiApp extends StatelessWidget {
  const MasroufiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, _) {
        return MaterialApp(
          title: 'Masroufi',
          debugShowCheckedModeBanner: false,
          themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          builder: (context, child) => Directionality(
            textDirection: settings.isArabic
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: child!,
          ),
          home: const MainNavigation(),
        );
      },
    );
  }
}

// =============================================================================
// MAIN NAVIGATION
// =============================================================================

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    // Rebuild this whole subtree when language / currency / theme change.
    return Consumer<AppSettings>(
      builder: (context, settings, _) {
        final p = context.pal;
        final data = context.watch<ExpenseProvider>();
        if (data.failed || !data.ready) {
          return ConnectionStatus(failed: data.failed, retry: data.retry);
        }
        final screens = [
          HomeScreen(
            categories: data.categories,
            totalThisMonth: data.totalThisMonth,
            onAddExpense: data.addExpense,
            onAddCategory: data.addCategory,
          ),
          TrendsScreen(categories: data.categories),
          GoalsScreen(
            categories: data.categories,
            overallGoal: data.overallGoal,
            totalThisMonth: data.totalThisMonth,
            onSetOverallGoal: data.setOverallGoal,
            onSetCategoryGoal: data.setCategoryGoal,
          ),
        ];

        return Scaffold(
          body: SafeArea(child: screens[_currentIndex]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) => setState(() => _currentIndex = i),
            backgroundColor: p.card,
            indicatorColor: context.tint(const Color(0xFF2563EB)),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.grid_view_outlined),
                selectedIcon: const Icon(Icons.grid_view_rounded),
                label: t('home'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.bar_chart_outlined),
                selectedIcon: const Icon(Icons.bar_chart_rounded),
                label: t('trends'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.flag_outlined),
                selectedIcon: const Icon(Icons.flag_rounded),
                label: t('goals'),
              ),
            ],
          ),
        );
      },
    );
  }
}

// =============================================================================
// SHARED WIDGETS
// =============================================================================

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 34,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.tint(color),
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}

class BarData {
  final String label;
  final double value;
  final Color color;
  final bool dim;
  final VoidCallback? onTap;

  BarData({
    required this.label,
    required this.value,
    required this.color,
    this.dim = false,
    this.onTap,
  });
}

class SimpleBarChart extends StatelessWidget {
  final List<BarData> bars;
  const SimpleBarChart({super.key, required this.bars});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final maxValue = bars.fold<double>(0, (m, b) => b.value > m ? b.value : m);

    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: bars.map((b) {
          final fraction = maxValue == 0 ? 0.0 : b.value / maxValue;
          return Expanded(
            child: GestureDetector(
              onTap: b.onTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      fmt(b.value),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: b.dim ? p.muted : b.color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 90 * fraction.clamp(0.04, 1.0),
                      decoration: BoxDecoration(
                        color: b.dim
                            ? b.color.withValues(alpha: 0.35)
                            : b.color,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      b.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: p.muted),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// =============================================================================
// HOME SCREEN
// =============================================================================

class HomeScreen extends StatelessWidget {
  final List<SpendCategory> categories;
  final double totalThisMonth;
  final void Function(SpendCategory, double, String?) onAddExpense;
  final void Function(String, IconChoice) onAddCategory;

  const HomeScreen({
    super.key,
    required this.categories,
    required this.totalThisMonth,
    required this.onAddExpense,
    required this.onAddCategory,
  });

  void _openAddExpenseSheet(BuildContext context, SpendCategory category) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final p = sheetContext.pal;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconBadge(
                      icon: category.icon,
                      color: category.color,
                      size: 30,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${t('addTo')} ${category.displayName}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  t('amount'),
                  style: TextStyle(fontSize: 11, color: p.muted),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: amountController,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '0',
                    hintStyle: TextStyle(color: p.muted),
                    suffixText: '  ${settings.currency}',
                    suffixStyle: TextStyle(
                      fontSize: 13,
                      color: p.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: p.field,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: noteController,
                    style: TextStyle(fontSize: 13, color: p.text),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: t('noteOptional'),
                      hintStyle: TextStyle(color: p.muted),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      final amount = double.tryParse(amountController.text);
                      if (amount == null || amount <= 0) {
                        ScaffoldMessenger.of(sheetContext).showSnackBar(
                          SnackBar(content: Text(t('enterValidAmount'))),
                        );
                        return;
                      }
                      final note = noteController.text.trim();
                      onAddExpense(
                        category,
                        amount,
                        note.isEmpty ? null : note,
                      );
                      Navigator.pop(sheetContext);
                    },
                    child: Text(
                      t('saveExpense'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAddCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    IconChoice selected = kIconChoices.first;

    showDialog(
      context: context,
      builder: (dialogContext) {
        final p = dialogContext.pal;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: p.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('newCategory'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t('name'),
                      style: TextStyle(fontSize: 11, color: p.muted),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      decoration: BoxDecoration(
                        color: p.field,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        controller: nameController,
                        autofocus: true,
                        style: TextStyle(fontSize: 14, color: p.text),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: t('categoryHint'),
                          hintStyle: TextStyle(color: p.muted),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t('icon'),
                      style: TextStyle(fontSize: 11, color: p.muted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: kIconChoices.map((choice) {
                        final isSelected = choice == selected;
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setDialogState(() => selected = choice),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: context.tint(choice.color),
                              borderRadius: BorderRadius.circular(12),
                              border: isSelected
                                  ? Border.all(color: choice.color, width: 2)
                                  : null,
                            ),
                            child: Icon(
                              choice.icon,
                              color: choice.color,
                              size: 18,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          final name = nameController.text.trim();
                          if (name.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(t('enterCategoryName'))),
                            );
                            return;
                          }
                          onAddCategory(name, selected);
                          Navigator.pop(dialogContext);
                        },
                        child: Text(
                          t('addCategory'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openDetails(BuildContext context, SpendCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryDetailScreen(category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final now = DateTime.now();
    final monthText = monthLabel(now);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings.isArabic ? monthText : monthText.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: settings.isArabic ? 0 : 0.7,
                        color: p.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t('totalSpent'),
                      style: TextStyle(fontSize: 12, color: p.text),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          fmt(totalThisMonth),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: p.text,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          settings.currency,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: p.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
                icon: Icon(Icons.settings_outlined, color: p.muted),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              itemCount: categories.length + 1,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                if (index == categories.length) {
                  return _AddCategoryCard(
                    onTap: () => _openAddCategoryDialog(context),
                  );
                }
                final category = categories[index];
                return _CategoryCard(
                  category: category,
                  total: category.totalForMonth(now),
                  onTap: () => _openAddExpenseSheet(context, category),
                  onDetails: () => _openDetails(context, category),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final SpendCategory category;
  final double total;
  final VoidCallback onTap;
  final VoidCallback onDetails;

  const _CategoryCard({
    required this.category,
    required this.total,
    required this.onTap,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onDetails,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconBadge(icon: category.icon, color: category.color),
                    const Spacer(),
                    GestureDetector(
                      onTap: onDetails,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.history_rounded,
                          size: 18,
                          color: p.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  category.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      fmt(total),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      settings.currency,
                      style: TextStyle(fontSize: 10, color: p.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddCategoryCard extends StatelessWidget {
  final VoidCallback onTap;
  const _AddCategoryCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: CustomPaint(
        painter: _DashedBorderPainter(color: p.border),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, color: p.muted, size: 18),
              const SizedBox(height: 4),
              Text(
                t('addCategory'),
                style: TextStyle(fontSize: 11, color: p.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(16),
    );

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color;
}

// =============================================================================
// CATEGORY DETAIL SCREEN (pushed with Navigator)
// =============================================================================

class CategoryDetailScreen extends StatefulWidget {
  final SpendCategory category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  void _delete(Expense e) {
    final provider = context.read<ExpenseProvider>();
    provider.deleteExpense(e);

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(t('expenseDeleted')),
        action: SnackBarAction(
          label: t('undo'),
          onPressed: () {
            provider.undoDelete(e);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, _) {
        final p = context.pal;
        final provider = context.watch<ExpenseProvider>();
        if (provider.failed || !provider.ready) {
          return ConnectionStatus(
            failed: provider.failed,
            retry: provider.retry,
          );
        }
        final cat = provider.categories
            .where((c) => c.id == widget.category.id)
            .firstOrNull;
        if (cat == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(t('noCategories'))),
          );
        }
        final items = [...cat.expenses]
          ..sort((a, b) => b.date.compareTo(a.date));
        final monthTotal = cat.totalForMonth(DateTime.now());

        return Scaffold(
          appBar: AppBar(
            title: Text(
              cat.displayName,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
            backgroundColor: p.bg,
            foregroundColor: p.text,
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              children: [
                AppCard(
                  child: Row(
                    children: [
                      IconBadge(icon: cat.icon, color: cat.color, size: 44),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('thisMonth'),
                              style: TextStyle(fontSize: 11, color: p.muted),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${fmt(monthTotal)} ${settings.currency}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: p.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    t('expenses'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.muted,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Text(
                            t('noExpenses'),
                            style: TextStyle(color: p.muted),
                          ),
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final e = items[i];
                            return Dismissible(
                              key: ValueKey(e.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _delete(e),
                              background: Container(
                                alignment: AlignmentDirectional.centerEnd,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDC2626),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.white,
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: p.card,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            e.note ?? cat.displayName,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: p.text,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            dateLabel(e.date),
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: p.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '-${fmt(e.amount)} ${settings.currency}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: p.text,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// TRENDS SCREEN (monthly summary + graphs + insights)
// =============================================================================

class TrendsScreen extends StatefulWidget {
  final List<SpendCategory> categories;
  const TrendsScreen({super.key, required this.categories});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _month = DateTime(n.year, n.month);
  }

  DateTime? get _earliestMonth {
    DateTime? earliest;
    for (final c in widget.categories) {
      for (final e in c.expenses) {
        if (earliest == null || e.date.isBefore(earliest)) earliest = e.date;
      }
    }
    return earliest == null ? null : DateTime(earliest.year, earliest.month);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final now = DateTime.now();
    final cats = widget.categories;
    final cur = _month;
    final prev = DateTime(cur.year, cur.month - 1);
    final isCurrent = sameMonth(cur, now);
    final earliest = _earliestMonth;
    final canGoBack = earliest != null && earliest.isBefore(cur);

    double monthTotal(DateTime m) =>
        cats.fold<double>(0, (s, c) => s + c.totalForMonth(m));

    final total = monthTotal(cur);
    final prevTotal = monthTotal(prev);
    final double? change = prevTotal == 0
        ? null
        : (total - prevTotal) / prevTotal * 100;

    // per-category totals for the selected month, sorted high -> low
    final ranked =
        cats
            .map((c) => MapEntry(c, c.totalForMonth(cur)))
            .where((e) => e.value > 0)
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final top = ranked.isEmpty ? null : ranked.first;

    // biggest single expense this month
    SpendCategory? bigCat;
    Expense? bigExpense;
    for (final c in cats) {
      for (final e in c.expenses) {
        if (sameMonth(e.date, cur) &&
            (bigExpense == null || e.amount > bigExpense.amount)) {
          bigExpense = e;
          bigCat = c;
        }
      }
    }

    // category with the biggest increase vs previous month
    SpendCategory? incCat;
    double incAmount = 0;
    for (final c in cats) {
      final diff = c.totalForMonth(cur) - c.totalForMonth(prev);
      if (diff > incAmount) {
        incAmount = diff;
        incCat = c;
      }
    }

    final daysCount = isCurrent
        ? now.day
        : DateTime(cur.year, cur.month + 1, 0).day;
    final avgPerDay = total / daysCount;

    final last6 = [
      for (var i = 5; i >= 0; i--) DateTime(now.year, now.month - i),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Text(
          t('trends'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: p.text,
          ),
        ),
        const SizedBox(height: 12),

        // ---- month selector ----
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: canGoBack ? () => setState(() => _month = prev) : null,
              icon: const Icon(Icons.chevron_left),
              color: p.text,
            ),
            Text(
              monthLabel(cur),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
            IconButton(
              onPressed: isCurrent
                  ? null
                  : () => setState(
                      () => _month = DateTime(cur.year, cur.month + 1),
                    ),
              icon: const Icon(Icons.chevron_right),
              color: p.text,
            ),
          ],
        ),
        const SizedBox(height: 8),

        // ---- monthly summary ----
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('monthlySummary'),
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    fmt(total),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    settings.currency,
                    style: const TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
              if (change != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      change >= 0
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${change.abs().toStringAsFixed(0)}% ${t('vsLastMonth')}',
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (top != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: top.key.color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(top.key.icon, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('highestSpending'),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${top.key.displayName} · ${fmt(top.value)} ${settings.currency}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // ---- category chart ----
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('spendingByCategory'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 16),
              if (cats.isEmpty)
                SizedBox(
                  height: 140,
                  child: Center(
                    child: Text(
                      t('noCategories'),
                      style: TextStyle(color: p.muted),
                    ),
                  ),
                )
              else if (total == 0)
                SizedBox(
                  height: 140,
                  child: Center(
                    child: Text(t('noData'), style: TextStyle(color: p.muted)),
                  ),
                )
              else
                SimpleBarChart(
                  bars: cats
                      .map(
                        (c) => BarData(
                          label: c.displayName,
                          value: c.totalForMonth(cur),
                          color: c.color,
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- last 6 months chart ----
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('lastSixMonths'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 16),
              SimpleBarChart(
                bars: last6
                    .map(
                      (m) => BarData(
                        label: shortMonth(m),
                        value: monthTotal(m),
                        color: const Color(0xFF2563EB),
                        dim: !sameMonth(m, cur),
                        onTap: () => setState(() => _month = m),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- insights ----
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('insights'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: 12),
              _InsightRow(
                icon: Icons.calendar_today_outlined,
                color: const Color(0xFF2563EB),
                title: t('avgPerDay'),
                value: '${fmt(avgPerDay)} ${settings.currency}',
              ),
              if (bigExpense != null && bigCat != null) ...[
                const SizedBox(height: 12),
                _InsightRow(
                  icon: Icons.local_fire_department_outlined,
                  color: const Color(0xFFD97706),
                  title: t('biggestExpense'),
                  subtitle: bigExpense.note == null
                      ? bigCat.displayName
                      : '${bigCat.displayName} · ${bigExpense.note}',
                  value: '${fmt(bigExpense.amount)} ${settings.currency}',
                ),
              ],
              if (incCat != null && prevTotal > 0) ...[
                const SizedBox(height: 12),
                _InsightRow(
                  icon: Icons.trending_up_rounded,
                  color: const Color(0xFFDC2626),
                  title: t('biggestIncrease'),
                  subtitle: incCat.displayName,
                  value: '+${fmt(incAmount)} ${settings.currency}',
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InsightRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final String value;

  const _InsightRow({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Row(
      children: [
        IconBadge(icon: icon, color: color, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: p.text,
                ),
              ),
              if (subtitle != null)
                Text(subtitle!, style: TextStyle(fontSize: 11, color: p.muted)),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: p.text,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// GOALS SCREEN
// =============================================================================

class GoalsScreen extends StatelessWidget {
  final List<SpendCategory> categories;
  final double? overallGoal;
  final double totalThisMonth;
  final void Function(double) onSetOverallGoal;
  final void Function(SpendCategory, double) onSetCategoryGoal;

  const GoalsScreen({
    super.key,
    required this.categories,
    required this.overallGoal,
    required this.totalThisMonth,
    required this.onSetOverallGoal,
    required this.onSetCategoryGoal,
  });

  void _openGoalDialog(
    BuildContext context, {
    required String title,
    required double? currentValue,
    required void Function(double) onSave,
  }) {
    final controller = TextEditingController(
      text: currentValue == null ? '' : fmt(currentValue),
    );
    showDialog(
      context: context,
      builder: (dialogContext) {
        final p = dialogContext.pal;
        return Dialog(
          backgroundColor: p.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  t('targetAmount'),
                  style: TextStyle(fontSize: 11, color: p.muted),
                ),
                const SizedBox(height: 4),
                Container(
                  decoration: BoxDecoration(
                    color: p.field,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: TextStyle(fontSize: 14, color: p.text),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: '2000',
                      hintStyle: TextStyle(color: p.muted),
                      suffixText: settings.currency,
                      suffixStyle: TextStyle(color: p.muted),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      final value = double.tryParse(controller.text);
                      if (value == null || value <= 0) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(content: Text(t('enterValidAmount'))),
                        );
                        return;
                      }
                      onSave(value);
                      Navigator.pop(dialogContext);
                    },
                    child: Text(
                      t('saveGoal'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _progressColor(double fraction) {
    if (fraction >= 1.0) return const Color(0xFFDC2626); // exceeded
    if (fraction >= 0.85) return const Color(0xFFD97706); // close to limit
    return const Color(0xFF2563EB);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        Text(
          t('goals'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: p.text,
          ),
        ),
        const SizedBox(height: 16),
        _GoalCard(
          title: t('monthlyOverall'),
          current: totalThisMonth,
          target: overallGoal,
          color: overallGoal == null
              ? p.muted
              : _progressColor(totalThisMonth / overallGoal!),
          onTap: () => _openGoalDialog(
            context,
            title: t('overallGoalTitle'),
            currentValue: overallGoal,
            onSave: onSetOverallGoal,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          t('perCategory'),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: p.muted,
          ),
        ),
        const SizedBox(height: 10),
        ...categories.map((c) {
          final spent = c.totalForMonth(now);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _GoalCard(
              title: c.displayName,
              current: spent,
              target: c.goalTarget,
              color: c.goalTarget == null
                  ? p.muted
                  : _progressColor(spent / c.goalTarget!),
              icon: c.icon,
              iconColor: c.color,
              onTap: () => _openGoalDialog(
                context,
                title: '${t('goalFor')}: ${c.displayName}',
                currentValue: c.goalTarget,
                onSave: (value) => onSetCategoryGoal(c, value),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  final String title;
  final double current;
  final double? target;
  final Color color;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _GoalCard({
    required this.title,
    required this.current,
    required this.target,
    required this.color,
    required this.onTap,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final fraction = target == null || target == 0
        ? 0.0
        : (current / target!).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: p.shadow, blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (icon != null) ...[
                      IconBadge(icon: icon!, color: iconColor!, size: 28),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.text,
                        ),
                      ),
                    ),
                    Text(
                      target == null
                          ? t('setGoal')
                          : '${fmt(current)} / ${fmt(target!)} ${settings.currency}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: target == null ? const Color(0xFF2563EB) : color,
                      ),
                    ),
                  ],
                ),
                if (target != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: fraction,
                      minHeight: 6,
                      backgroundColor: p.border,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// SETTINGS SCREEN (pushed with Navigator, persisted with shared_preferences)
// =============================================================================

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: context.pal.muted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, _) {
        final p = context.pal;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              t('settings'),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
            backgroundColor: p.bg,
            foregroundColor: p.text,
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              _sectionTitle(context, t('appearance')),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(Icons.dark_mode_outlined, color: p.muted),
                  title: Text(
                    t('darkMode'),
                    style: TextStyle(fontSize: 14, color: p.text),
                  ),
                  value: settings.darkMode,
                  onChanged: settings.setDarkMode,
                ),
              ),
              const SizedBox(height: 12),
              _sectionTitle(context, t('preferences')),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('language'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'en', label: Text('English')),
                          ButtonSegment(value: 'ar', label: Text('العربية')),
                        ],
                        selected: {settings.language},
                        onSelectionChanged: (s) =>
                            settings.setLanguage(s.first),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      t('currency'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: kCurrencies.map((c) {
                        return ChoiceChip(
                          label: Text(c),
                          selected: settings.currency == c,
                          onSelected: (_) => settings.setCurrency(c),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
