import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_expense_screen.dart';
import '../expense.dart';
import 'all_expenses_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Expense> expenses = [];
  final DateTime _dashboardMonth = DateTime.now();
  bool isLoading = true;
  String? loadError;
  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  String get userId {
    return FirebaseAuth.instance.currentUser!.uid;
  }

  Future<void> loadExpenses() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        if (!mounted) return;
        setState(() {
          loadError = 'Oturumun sona ermiş. Lütfen yeniden giriş yap.';
          isLoading = false;
        });
        return;
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('expenses')
          .get();

      final loadedExpenses = snapshot.docs.map((doc) {
        return Expense.fromMap(doc.data(), id: doc.id);
      }).toList();

      loadedExpenses.sort((a, b) => b.date.compareTo(a.date));

      if (!mounted) return;
      setState(() {
        expenses
          ..clear()
          ..addAll(loadedExpenses);
        isLoading = false;
      });
    } on FirebaseException catch (_) {
      if (!mounted) return;
      setState(() {
        loadError =
            'Harcamalar yüklenemedi. Bağlantını kontrol edip tekrar dene.';
        isLoading = false;
      });
    }
  }

  Iterable<Expense> get _dashboardExpenses =>
      expensesForMonth(expenses, _dashboardMonth);

  double get totalExpense => sumExpenses(_dashboardExpenses);

  String get _dashboardMonthLabel {
    const monthNames = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return '${monthNames[_dashboardMonth.month - 1]} ${_dashboardMonth.year}';
  }

  // ==========================================
  // KATEGORİLER
  // ==========================================

  final List<Map<String, dynamic>> categories = [
    {'name': 'Yeme & İçme', 'icon': '🍔', 'color': Color(0xFFFFE8DD)},
    {'name': 'Market', 'icon': '🛒', 'color': Color(0xFFE0F5EC)},
    {'name': 'Ulaşım', 'icon': '🚗', 'color': Color(0xFFE0F0FF)},
    {'name': 'Alışveriş', 'icon': '🛍️', 'color': Color(0xFFFFF0D6)},
    {'name': 'Eğitim', 'icon': '📚', 'color': Color(0xFFEDE7FF)},
    {'name': 'Eğlence', 'icon': '🎮', 'color': Color(0xFFFFE4EE)},
    {'name': 'Sağlık', 'icon': '❤️', 'color': Color(0xFFE0F5EC)},
    {'name': 'Kira', 'icon': '🏠', 'color': Color(0xFFFFF0D6)},
    {'name': 'Faturalar', 'icon': '📄', 'color': Color(0xFFE0F0FF)},
    {'name': 'Kredi', 'icon': '💳', 'color': Color(0xFFEDE7FF)},
    {'name': 'Diğer', 'icon': '•••', 'color': Color(0xFFF0F2F7)},
  ];

  double categoryTotal(String categoryName) {
    return sumExpenses(
      _dashboardExpenses.where((expense) => expense.category == categoryName),
    );
  }

  String categoryIcon(String category) {
    switch (category) {
      case 'Yeme & İçme':
        return '🍔';
      case 'Market':
        return '🛒';
      case 'Ulaşım':
        return '🚗';
      case 'Alışveriş':
        return '🛍️';
      case 'Eğitim':
        return '📚';
      case 'Eğlence':
        return '🎮';
      case 'Sağlık':
        return '❤️';
      case 'Kira':
        return '🏠';
      case 'Faturalar':
        return '📄';
      case 'Kredi':
        return '💳';
      default:
        return '📦';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(),
                ),
              if (loadError != null)
                Card(
                  child: ListTile(
                    title: Text(loadError!),
                    trailing: TextButton(
                      onPressed: loadExpenses,
                      child: const Text('Tekrar dene'),
                    ),
                  ),
                ),
              // ==========================================
              // TOPLAM + KEDİ KARTI
              // ==========================================
              Container(
                width: double.infinity,
                height: 190,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0ECFF),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bu Ayki Toplam Harcaman',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '${totalExpense.toStringAsFixed(2)} ₺',
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '📅  $_dashboardMonthLabel',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // KEDİ
                    Positioned(
                      right: -5,
                      bottom: -22,
                      child: Image.asset(
                        'assets/images/cat.png',
                        width: 160,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ==========================================
              // KATEGORİLER
              // ==========================================
              const Text(
                'Kategoriler',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 14),

              SizedBox(
                height: 125,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];

                    return Container(
                      width: 105,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: category['color'],
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            category['icon'],
                            style: const TextStyle(fontSize: 26),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            category['name'],
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            '${categoryTotal(category['name']).toStringAsFixed(0)} ₺',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              // ==========================================
              // SON HARCAMALAR
              // ==========================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Son Harcamalar',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AllExpensesScreen(),
                        ),
                      );
                    },

                    child: Text(
                      'Tümünü Gör  ›',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.deepPurple.shade300,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (expenses.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      'Henüz harcama eklemedin 🌱',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),

              // ==========================================
              // TEK PARÇA DEFTER - SON HARCAMALAR
              // ==========================================
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFCF5),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),

                  child: Stack(
                    children: [
                      // ==========================================
                      // DEFTERİN SOL PEMBE ÇİZGİSİ
                      // ==========================================
                      Positioned(
                        left: 48,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 1.5,
                          color: const Color(0xFFF2AFC2),
                        ),
                      ),

                      // ==========================================
                      // HARCAMALAR
                      // ==========================================
                      Padding(
                        padding: const EdgeInsets.only(left: 0),
                        child: Column(
                          children: List.generate(expenses.length > 5 ? 5 : expenses.length, (
                            index,
                          ) {
                            final expense = expenses[index];

                            final day = expense.date.day.toString().padLeft(
                              2,
                              '0',
                            );

                            final month = expense.date.month.toString().padLeft(
                              2,
                              '0',
                            );

                            final hour = expense.date.hour.toString().padLeft(
                              2,
                              '0',
                            );

                            final minute = expense.date.minute
                                .toString()
                                .padLeft(2, '0');

                            return InkWell(
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  builder: (context) {
                                    return SafeArea(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // ==========================
                                          // DÜZENLE
                                          // ==========================
                                          ListTile(
                                            leading: const Text(
                                              '✏️',
                                              style: TextStyle(fontSize: 24),
                                            ),
                                            title: const Text('Düzenle'),

                                            onTap: () async {
                                              Navigator.pop(context);

                                              final updatedExpense =
                                                  await Navigator.push<Expense>(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          AddExpenseScreen(
                                                            expense: expense,
                                                          ),
                                                    ),
                                                  );

                                              if (updatedExpense != null) {
                                                await FirebaseFirestore.instance
                                                    .collection('users')
                                                    .doc(userId)
                                                    .collection('expenses')
                                                    .doc(expense.id)
                                                    .update(
                                                      updatedExpense.toMap(),
                                                    );

                                                setState(() {
                                                  expenses[index] = Expense(
                                                    id: expense.id,
                                                    title: updatedExpense.title,
                                                    amount:
                                                        updatedExpense.amount,
                                                    date: updatedExpense.date,
                                                    category:
                                                        updatedExpense.category,
                                                  );

                                                  expenses.sort(
                                                    (a, b) => b.date.compareTo(
                                                      a.date,
                                                    ),
                                                  );
                                                });
                                              }
                                            },
                                          ),

                                          // ==========================
                                          // SİL
                                          // ==========================
                                          ListTile(
                                            leading: const Text(
                                              '🗑️',
                                              style: TextStyle(fontSize: 24),
                                            ),
                                            title: const Text('Sil'),

                                            onTap: () async {
                                              Navigator.pop(context);

                                              final shouldDelete = await showDialog<bool>(
                                                context: context,
                                                builder: (context) {
                                                  return AlertDialog(
                                                    backgroundColor:
                                                        const Color(0xFFFFF9FB),

                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            28,
                                                          ),
                                                    ),

                                                    contentPadding:
                                                        const EdgeInsets.fromLTRB(
                                                          24,
                                                          28,
                                                          24,
                                                          12,
                                                        ),

                                                    content: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          width: 64,
                                                          height: 64,

                                                          decoration: BoxDecoration(
                                                            color: const Color(
                                                              0xFFFFE4EE,
                                                            ),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  22,
                                                                ),
                                                          ),

                                                          child: const Center(
                                                            child: Text(
                                                              '🗑️',
                                                              style: TextStyle(
                                                                fontSize: 30,
                                                              ),
                                                            ),
                                                          ),
                                                        ),

                                                        const SizedBox(
                                                          height: 18,
                                                        ),

                                                        const Text(
                                                          'Harcamayı Sil?',
                                                          style: TextStyle(
                                                            fontSize: 21,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),

                                                        const SizedBox(
                                                          height: 10,
                                                        ),

                                                        const Text(
                                                          'Bu harcamayı silmek istediğine\n'
                                                          'emin misin?',
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: TextStyle(
                                                            fontSize: 15,
                                                            color: Colors.grey,
                                                            height: 1.4,
                                                          ),
                                                        ),

                                                        const SizedBox(
                                                          height: 24,
                                                        ),

                                                        Row(
                                                          children: [
                                                            // VAZGEÇ
                                                            Expanded(
                                                              child: OutlinedButton(
                                                                onPressed: () {
                                                                  Navigator.pop(
                                                                    context,
                                                                    false,
                                                                  );
                                                                },

                                                                style: OutlinedButton.styleFrom(
                                                                  foregroundColor:
                                                                      const Color(
                                                                        0xFF7561D8,
                                                                      ),
                                                                  side: const BorderSide(
                                                                    color: Color(
                                                                      0xFFDCD6F7,
                                                                    ),
                                                                  ),
                                                                  padding:
                                                                      const EdgeInsets.symmetric(
                                                                        vertical:
                                                                            14,
                                                                      ),
                                                                  shape: RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          18,
                                                                        ),
                                                                  ),
                                                                ),

                                                                child: const Text(
                                                                  'Vazgeç',
                                                                  style: TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),

                                                            const SizedBox(
                                                              width: 12,
                                                            ),

                                                            // SİL
                                                            Expanded(
                                                              child: ElevatedButton(
                                                                onPressed: () {
                                                                  Navigator.pop(
                                                                    context,
                                                                    true,
                                                                  );
                                                                },

                                                                style: ElevatedButton.styleFrom(
                                                                  backgroundColor:
                                                                      const Color(
                                                                        0xFFFFD6E5,
                                                                      ),
                                                                  foregroundColor:
                                                                      const Color(
                                                                        0xFF8E405C,
                                                                      ),
                                                                  elevation: 0,
                                                                  padding:
                                                                      const EdgeInsets.symmetric(
                                                                        vertical:
                                                                            14,
                                                                      ),
                                                                  shape: RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          18,
                                                                        ),
                                                                  ),
                                                                ),

                                                                child: const Text(
                                                                  'Sil',
                                                                  style: TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              );

                                              if (shouldDelete == true) {
                                                await FirebaseFirestore.instance
                                                    .collection('users')
                                                    .doc(userId)
                                                    .collection('expenses')
                                                    .doc(expense.id)
                                                    .delete();

                                                setState(() {
                                                  expenses.removeAt(index);
                                                });
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },

                              child: Container(
                                height: 70,

                                decoration: BoxDecoration(
                                  border:
                                      index <
                                          (expenses.length > 5
                                              ? 4
                                              : expenses.length - 1)
                                      ? const Border(
                                          bottom: BorderSide(
                                            color: Color(0xFFE9E2D9),
                                            width: 1,
                                          ),
                                        )
                                      : null,
                                ),

                                child: Row(
                                  children: [
                                    // ==================================
                                    // DEFTER DELİĞİ
                                    // ==================================
                                    SizedBox(
                                      width: 58,

                                      child: Center(
                                        child: Container(
                                          width: 18,
                                          height: 18,

                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF6E4EA),
                                            shape: BoxShape.circle,

                                            border: Border.all(
                                              color: const Color(0xFFE5A9BD),
                                              width: 1.2,
                                            ),

                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.06,
                                                ),
                                                blurRadius: 2,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                          ),

                                          child: Container(
                                            margin: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFFFFCF5),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // ==================================
                                    // İKON
                                    // ==================================
                                    Container(
                                      width: 43,
                                      height: 43,

                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0ECFF),
                                        borderRadius: BorderRadius.circular(14),
                                      ),

                                      child: Center(
                                        child: Text(
                                          categoryIcon(expense.category),
                                          style: const TextStyle(fontSize: 21),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    // ==================================
                                    // BİLGİLER
                                    // ==================================
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,

                                        children: [
                                          Text(
                                            expense.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,

                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),

                                          const SizedBox(height: 3),

                                          Text(
                                            '${expense.category}  •  '
                                            '$day.$month.${expense.date.year}  '
                                            '$hour:$minute',

                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 8),

                                    // ==================================
                                    // TUTAR
                                    // ==================================
                                    Padding(
                                      padding: const EdgeInsets.only(right: 14),

                                      child: Text(
                                        '${expense.amount.toStringAsFixed(2)} ₺',

                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF5D5475),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ==========================================
              // HARCAMA EKLE
              // ==========================================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final expense = await Navigator.push<Expense>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddExpenseScreen(),
                      ),
                    );

                    if (expense != null) {
                      final docRef = await FirebaseFirestore.instance
                          .collection('users')
                          .doc(userId)
                          .collection('expenses')
                          .add(expense.toMap());

                      setState(() {
                        expenses.add(
                          Expense(
                            id: docRef.id,
                            title: expense.title,
                            amount: expense.amount,
                            date: expense.date,
                            category: expense.category,
                          ),
                        );
                        expenses.sort((a, b) => b.date.compareTo(a.date));
                      });
                    }
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7561D8),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),

                  child: const Text(
                    '＋  Harcama Ekle',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
