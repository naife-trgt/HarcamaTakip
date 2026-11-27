import 'package:flutter/material.dart';
import '../expense.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final amountController = TextEditingController();

  String selectedCategory = 'Diğer';

  double? _parseAmount(String? value) {
    if (value == null) return null;
    final normalized = value.trim().replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  @override
  void initState() {
    super.initState();

    // Eğer düzenlenecek bir harcama geldiyse
    // bilgileri forma doldur.
    if (widget.expense != null) {
      titleController.text = widget.expense!.title;
      amountController.text = widget.expense!.amount.toString();
      selectedCategory = widget.expense!.category;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFCFAFF),
        elevation: 0,
        centerTitle: true,
        title: Text(
          isEditing ? 'Harcama Düzenle' : 'Harcama Ekle',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4A4458),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Harcama bilgileri',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B6378),
                ),
              ),

              const SizedBox(height: 18),

              // HARÇAMA ADI
              TextFormField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Harcama Adı',
                  prefixIcon: const Icon(
                    Icons.edit_outlined,
                    color: Color(0xFF9B8CC4),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: Color(0xFFB8A9D9),
                      width: 1.5,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Harcama adı boş bırakılamaz";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // MİKTAR
              TextFormField(
                controller: amountController,
                decoration: InputDecoration(
                  labelText: 'Miktar',
                  suffixText: '₺',
                  prefixIcon: const Icon(
                    Icons.payments_outlined,
                    color: Color(0xFF9B8CC4),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: Color(0xFFB8A9D9),
                      width: 1.5,
                    ),
                  ),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Miktar boş bırakılamaz";
                  }

                  if (_parseAmount(value) == null) {
                    return "Lütfen geçerli bir sayı gir";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // KATEGORİ
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,

                decoration: InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: const Icon(
                    Icons.category_outlined,
                    color: Color(0xFF9B8CC4),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: Color(0xFFB8A9D9),
                      width: 1.5,
                    ),
                  ),
                ),

                items: const [
                  DropdownMenuItem(
                    value: 'Yeme & İçme',
                    child: Text('🍔  Yeme & İçme'),
                  ),
                  DropdownMenuItem(value: 'Market', child: Text('🛒  Market')),
                  DropdownMenuItem(value: 'Ulaşım', child: Text('🚗  Ulaşım')),
                  DropdownMenuItem(
                    value: 'Alışveriş',
                    child: Text('🛍️  Alışveriş'),
                  ),
                  DropdownMenuItem(value: 'Eğitim', child: Text('📚  Eğitim')),
                  DropdownMenuItem(
                    value: 'Eğlence',
                    child: Text('🎮  Eğlence'),
                  ),
                  DropdownMenuItem(value: 'Sağlık', child: Text('❤️  Sağlık')),
                  DropdownMenuItem(value: 'Kira', child: Text('🏠  Kira')),
                  DropdownMenuItem(
                    value: 'Faturalar',
                    child: Text('📄  Faturalar'),
                  ),
                  DropdownMenuItem(value: 'Kredi', child: Text('💳  Kredi')),
                  DropdownMenuItem(value: 'Diğer', child: Text('📦  Diğer')),
                ],

                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),

              const SizedBox(height: 28),

              // KAYDET BUTONU
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB8A9D9),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),

                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final title = titleController.text.trim();
                      final amount = _parseAmount(amountController.text)!;

                      final expense = Expense(
                        title: title,
                        amount: amount,
                        date: widget.expense?.date ?? DateTime.now(),
                        category: selectedCategory,
                      );

                      Navigator.pop(context, expense);
                    }
                  },

                  child: Text(
                    isEditing ? 'Değişiklikleri Kaydet' : 'Harcamayı Ekle',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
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
