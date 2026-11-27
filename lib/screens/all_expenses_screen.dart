import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'add_expense_screen.dart';
import '../expense.dart';

class AllExpensesScreen extends StatefulWidget {
  const AllExpensesScreen({super.key});

  @override
  State<AllExpensesScreen> createState() => _AllExpensesScreenState();
}

class _AllExpensesScreenState extends State<AllExpensesScreen> {
  final List<Expense> expenses = [];

  DateTime? startDate;
  DateTime? endDate;

  bool isLoading = true;
  String? loadError;

  String get userId {
    return FirebaseAuth.instance.currentUser!.uid;
  }

  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  // ==========================================
  // TÜM HARCAMALARI FIREBASE'DEN AL
  // ==========================================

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

  // ==========================================
  // KATEGORİ İKONU
  // ==========================================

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

  // ==========================================
  // TARİHE GÖRE FİLTRELENMİŞ HARCAMALAR
  // ==========================================

  List<Expense> get filteredExpenses {
    return expenses.where((expense) {
      if (startDate != null) {
        final start = DateTime(
          startDate!.year,
          startDate!.month,
          startDate!.day,
        );

        if (expense.date.isBefore(start)) {
          return false;
        }
      }

      if (endDate != null) {
        final end = DateTime(
          endDate!.year,
          endDate!.month,
          endDate!.day,
          23,
          59,
          59,
        );

        if (expense.date.isAfter(end)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // ==========================================
  // BAŞLANGIÇ TARİHİ SEÇ
  // ==========================================

  Future<void> selectStartDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('tr', 'TR'),
    );

    if (pickedDate != null) {
      setState(() {
        startDate = pickedDate;

        if (endDate != null && endDate!.isBefore(startDate!)) {
          endDate = null;
        }
      });
    }
  }

  // ==========================================
  // BİTİŞ TARİHİ SEÇ
  // ==========================================

  Future<void> selectEndDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: endDate ?? startDate ?? DateTime.now(),
      firstDate: startDate ?? DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('tr', 'TR'),
    );

    if (pickedDate != null) {
      setState(() {
        endDate = pickedDate;
      });
    }
  }

  // ==========================================
  // FİLTREYİ TEMİZLE
  // ==========================================

  void clearFilter() {
    setState(() {
      startDate = null;
      endDate = null;
    });
  }

  // ==========================================
  // TARİHİ GÖSTER
  // ==========================================

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  // ==========================================
  // HARCAMAYI DÜZENLE
  // ==========================================

  Future<void> editExpense(Expense expense, int index) async {
    final updatedExpense = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(expense: expense),
      ),
    );

    if (updatedExpense != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('expenses')
          .doc(expense.id)
          .update(updatedExpense.toMap());

      setState(() {
        final originalIndex = expenses.indexWhere(
          (item) => item.id == expense.id,
        );

        if (originalIndex != -1) {
          expenses[originalIndex] = Expense(
            id: expense.id,
            title: updatedExpense.title,
            amount: updatedExpense.amount,
            date: updatedExpense.date,
            category: updatedExpense.category,
          );
        }

        expenses.sort((a, b) => b.date.compareTo(a.date));
      });
    }
  }

  // ==========================================
  // HARCAMAYI SİL
  // ==========================================

  Future<void> deleteExpense(Expense expense) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFF9FB),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),

          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 12),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,

                decoration: BoxDecoration(
                  color: const Color(0xFFFFE4EE),
                  borderRadius: BorderRadius.circular(22),
                ),

                child: const Center(
                  child: Text('🗑️', style: TextStyle(fontSize: 30)),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Harcamayı Sil?',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                'Bu harcamayı silmek istediğine\n'
                'emin misin?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.4),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context, false);
                      },

                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF7561D8),

                        side: const BorderSide(color: Color(0xFFDCD6F7)),

                        padding: const EdgeInsets.symmetric(vertical: 14),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),

                      child: const Text(
                        'Vazgeç',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, true);
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD6E5),

                        foregroundColor: const Color(0xFF8E405C),

                        elevation: 0,

                        padding: const EdgeInsets.symmetric(vertical: 14),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),

                      child: const Text(
                        'Sil',
                        style: TextStyle(fontWeight: FontWeight.w600),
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
        expenses.removeWhere((item) => item.id == expense.id);
      });
    }
  }

  // ==========================================
  // HARCAMA İŞLEM MENÜSÜ
  // ==========================================

  void showExpenseMenu(Expense expense, int index) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Text('✏️', style: TextStyle(fontSize: 24)),
                title: const Text('Düzenle'),

                onTap: () {
                  Navigator.pop(context);

                  editExpense(expense, index);
                },
              ),

              ListTile(
                leading: const Text('🗑️', style: TextStyle(fontSize: 24)),
                title: const Text('Sil'),

                onTap: () {
                  Navigator.pop(context);

                  deleteExpense(expense);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // EKRAN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final visibleExpenses = filteredExpenses;

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFCFAFF),
        elevation: 0,

        title: const Text(
          'Tüm Harcamalar',
          style: TextStyle(
            color: Color(0xFF25213D),
            fontWeight: FontWeight.bold,
          ),
        ),

        iconTheme: const IconThemeData(color: Color(0xFF25213D)),
      ),

      body: loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(loadError!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: loadExpenses,
                      child: const Text('Tekrar dene'),
                    ),
                  ],
                ),
              ),
            )
          : isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF7561D8)),
            )
          : Column(
              children: [
                // ==================================
                // TARİH FİLTRESİ
                // ==================================
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),

                  child: Container(
                    padding: const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Text('📅', style: TextStyle(fontSize: 22)),

                            const SizedBox(width: 10),

                            const Expanded(
                              child: Text(
                                'Tarihe Göre Filtrele',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                            if (startDate != null || endDate != null)
                              TextButton(
                                onPressed: clearFilter,
                                child: const Text(
                                  'Temizle',
                                  style: TextStyle(color: Color(0xFF7561D8)),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: selectStartDate,

                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF5D5475),

                                  side: const BorderSide(
                                    color: Color(0xFFE4DEF8),
                                  ),

                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),

                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),

                                child: Text(
                                  startDate == null
                                      ? 'Başlangıç'
                                      : formatDate(startDate!),
                                ),
                              ),
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Text('→'),
                            ),

                            Expanded(
                              child: OutlinedButton(
                                onPressed: selectEndDate,

                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF5D5475),

                                  side: const BorderSide(
                                    color: Color(0xFFE4DEF8),
                                  ),

                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),

                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),

                                child: Text(
                                  endDate == null
                                      ? 'Bitiş'
                                      : formatDate(endDate!),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ==================================
                // KAYIT SAYISI
                // ==================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  child: Row(
                    children: [
                      Text(
                        '${visibleExpenses.length} harcama',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ==================================
                // HARCAMA LİSTESİ
                // ==================================
                Expanded(
                  child: visibleExpenses.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('📒', style: TextStyle(fontSize: 45)),

                              const SizedBox(height: 12),

                              Text(
                                startDate != null || endDate != null
                                    ? 'Bu tarih aralığında\n'
                                          'harcama bulunamadı.'
                                    : 'Henüz harcama yok.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),

                          child: Container(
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

                              child: ListView.builder(
                                itemCount: visibleExpenses.length,

                                itemBuilder: (context, index) {
                                  final expense = visibleExpenses[index];

                                  final day = expense.date.day
                                      .toString()
                                      .padLeft(2, '0');

                                  final month = expense.date.month
                                      .toString()
                                      .padLeft(2, '0');

                                  final hour = expense.date.hour
                                      .toString()
                                      .padLeft(2, '0');

                                  final minute = expense.date.minute
                                      .toString()
                                      .padLeft(2, '0');

                                  return InkWell(
                                    onTap: () {
                                      showExpenseMenu(expense, index);
                                    },

                                    child: Container(
                                      height: 70,

                                      decoration: BoxDecoration(
                                        border:
                                            index < visibleExpenses.length - 1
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
                                          SizedBox(
                                            width: 58,

                                            child: Center(
                                              child: Container(
                                                width: 18,
                                                height: 18,

                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFF6E4EA,
                                                  ),
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFFE5A9BD,
                                                    ),
                                                    width: 1.2,
                                                  ),
                                                ),

                                                child: Container(
                                                  margin: const EdgeInsets.all(
                                                    4,
                                                  ),
                                                  decoration:
                                                      const BoxDecoration(
                                                        color: Color(
                                                          0xFFFFFCF5,
                                                        ),
                                                        shape: BoxShape.circle,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),

                                          Container(
                                            width: 1.5,
                                            height: double.infinity,
                                            color: const Color(0xFFF2AFC2),
                                          ),

                                          const SizedBox(width: 10),

                                          Container(
                                            width: 43,
                                            height: 43,

                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF0ECFF),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),

                                            child: Center(
                                              child: Text(
                                                categoryIcon(expense.category),
                                                style: const TextStyle(
                                                  fontSize: 21,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 12),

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
                                                  overflow:
                                                      TextOverflow.ellipsis,

                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),

                                                const SizedBox(height: 3),

                                                Text(
                                                  '${expense.category} • '
                                                  '$day.$month.${expense.date.year} '
                                                  '$hour:$minute',

                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          Padding(
                                            padding: const EdgeInsets.only(
                                              right: 14,
                                            ),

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
                                },
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
