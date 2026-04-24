import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/medicine_model.dart';
import '../services/medicine_service.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen>
    with SingleTickerProviderStateMixin {
  final _nameController     = TextEditingController();
  final _companyController  = TextEditingController();
  final _priceController    = TextEditingController();
  final _qtyController      = TextEditingController();

  bool    _isLoading    = false;
  String? _errorMessage;

  late AnimationController _animController;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  // ── Colors ────────────────────────────────────────────────
  static const _tealDark   = Color(0xFF085041);
  static const _tealMid    = Color(0xFF0F6E56);
  static const _tealLight  = Color(0xFF5DCAA5);
  static const _tealPale   = Color(0xFFE1F5EE);
  static const _tealBorder = Color(0xFF9FE1CB);
  static const _amberPale  = Color(0xFFFAEEDA);
  static const _amberMid   = Color(0xFF854F0B);
  static const _errorBg    = Color(0xFFFCEBEB);
  static const _errorBorder= Color(0xFFF7C1C1);
  static const _errorText  = Color(0xFFA32D2D);
  static const _errorDot   = Color(0xFFE24B4A);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _companyController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  Future<void> _saveMedicine() async {
    final name    = _nameController.text.trim();
    final company = _companyController.text.trim();
    final price   = _priceController.text.trim();
    final qty     = _qtyController.text.trim();

    if (name.isEmpty || company.isEmpty || price.isEmpty || qty.isEmpty) {
      setState(() => _errorMessage = 'Please fill all fields');
      return;
    }

    setState(() {
      _isLoading    = true;
      _errorMessage = null;
    });

    try {
      final med = Medicine(
        name:     name,
        company:  company,
        price:    price,
        quantity: qty,
      );

      await MedicineService.addMedicine(med);

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _errorMessage = 'Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Widgets ───────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _tealMid,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF9FE1CB), size: 18),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Add medicine',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFFE1F5EE),
            ),
          ),
          Text(
            'Fill in medicine details',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF9FE1CB),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    if (_errorMessage == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _errorBg,
        border: Border.all(color: _errorBorder, width: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 6, height: 6,
            decoration: const BoxDecoration(
              color: _errorDot, shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _errorMessage!,
            style: const TextStyle(fontSize: 13, color: _errorText),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required List<Widget> fields,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _tealBorder, width: 0.5),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: _tealPale, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 26, height: 26,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, color: iconColor, size: 14),
                ),
                const SizedBox(width: 8),
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _tealMid,
                    letterSpacing: 0.7,
                  ),
                ),
              ],
            ),
          ),
          // Fields
          ...fields,
        ],
      ),
    );
  }

  Widget _buildFieldRow({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    bool isLast = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
          bottom: BorderSide(color: Color(0xFFF0FBF7), width: 0.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: _tealMid),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, color: _tealDark),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: _tealBorder, fontSize: 14,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveMedicine,
        style: ElevatedButton.styleFrom(
          backgroundColor: _tealMid,
          disabledBackgroundColor: _tealMid.withOpacity(0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
          width: 22, height: 22,
          child: CircularProgressIndicator(
            color: Colors.white, strokeWidth: 2.5,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.save_rounded, color: _tealPale, size: 18),
            SizedBox(width: 8),
            Text(
              'Save medicine',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _tealPale,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildErrorBanner(),

                // ── Basic Info section ──────────────────
                _buildSectionCard(
                  icon: Icons.medication_rounded,
                  iconBg: _tealPale,
                  iconColor: _tealMid,
                  label: 'Basic info',
                  fields: [
                    _buildFieldRow(
                      label: 'Name',
                      controller: _nameController,
                      hint: 'e.g. Panadol',
                    ),
                    _buildFieldRow(
                      label: 'Company',
                      controller: _companyController,
                      hint: 'e.g. GSK',
                      isLast: true,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // ── Price & Stock section ───────────────
                _buildSectionCard(
                  icon: Icons.paid_rounded,
                  iconBg: _amberPale,
                  iconColor: _amberMid,
                  label: 'Price & stock',
                  fields: [
                    _buildFieldRow(
                      label: 'Price (Rs)',
                      controller: _priceController,
                      hint: 'e.g. 120',
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                    ),
                    _buildFieldRow(
                      label: 'Quantity',
                      controller: _qtyController,
                      hint: 'e.g. 50',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      isLast: true,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}