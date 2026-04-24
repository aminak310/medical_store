import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/medicine_model.dart';
import '../services/medicine_service.dart';

class EditMedicineScreen extends StatefulWidget {
  const EditMedicineScreen({super.key});

  @override
  State<EditMedicineScreen> createState() => _EditMedicineScreenState();
}

class _EditMedicineScreenState extends State<EditMedicineScreen>
    with SingleTickerProviderStateMixin {
  late Medicine _med;

  final _nameController    = TextEditingController();
  final _companyController = TextEditingController();
  final _priceController   = TextEditingController();
  final _qtyController     = TextEditingController();

  bool    _isLoading    = false;
  bool    _initialized  = false;
  String? _errorMessage;

  late AnimationController _animController;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  // ── Colors ────────────────────────────────────────────────
  static const _tealDark    = Color(0xFF085041);
  static const _tealMid     = Color(0xFF0F6E56);
  static const _tealLight   = Color(0xFF5DCAA5);
  static const _tealPale    = Color(0xFFE1F5EE);
  static const _tealBorder  = Color(0xFF9FE1CB);
  static const _amberPale   = Color(0xFFFAEEDA);
  static const _amberMid    = Color(0xFF854F0B);
  static const _errorBg     = Color(0xFFFCEBEB);
  static const _errorBorder = Color(0xFFF7C1C1);
  static const _errorText   = Color(0xFFA32D2D);
  static const _errorDot    = Color(0xFFE24B4A);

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
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _med = ModalRoute.of(context)!.settings.arguments as Medicine;
      _nameController.text    = _med.name;
      _companyController.text = _med.company;
      _priceController.text   = _med.price.toString();
      _qtyController.text     = _med.quantity.toString();
      _initialized = true;
      _animController.forward();
    }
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

  // ── Update ────────────────────────────────────────────────
  Future<void> _update() async {
    final name    = _nameController.text.trim();
    final company = _companyController.text.trim();
    final price   = _priceController.text.trim();
    final qty     = _qtyController.text.trim();

    if (name.isEmpty || company.isEmpty || price.isEmpty || qty.isEmpty) {
      setState(() => _errorMessage = 'Please fill all fields');
      return;
    }
    if (_med.id == null) return;

    setState(() { _isLoading = true; _errorMessage = null; });

    try {
      final updated = Medicine(
        id:       _med.id!,
        name:     name,
        company:  company,
        price:    price,
        quantity: qty,
      );
      await MedicineService.updateMedicine(updated);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _errorMessage = 'Update failed. Try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Delete ────────────────────────────────────────────────
  Future<void> _delete() async {
    if (_med.id == null) return;
    setState(() => _isLoading = true);
    try {
      await MedicineService.deleteMedicine(_med.id!);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _errorMessage = 'Delete failed. Try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Delete confirm dialog ─────────────────────────────────
  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: _errorBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: _errorBorder, width: 1.5),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: _errorDot, size: 24,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Delete medicine?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _tealDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'This will permanently remove ${_med.name} from your store.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: _tealLight),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: _tealBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: _tealMid, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _delete();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _errorDot,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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
            'Edit medicine',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFFE1F5EE),
            ),
          ),
          Text(
            'Update medicine details',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF9FE1CB),
              height: 1.2,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: _isLoading ? null : _showDeleteDialog,
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: Color(0xFFF09595),
            size: 22,
          ),
          tooltip: 'Delete medicine',
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildMedicineBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _tealBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 46, height: 46,
            decoration: const BoxDecoration(
              color: _tealMid, shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _med.name.isNotEmpty
                    ? _med.name[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: _tealPale,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _med.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _tealDark,
                  ),
                ),
                Text(
                  'ID: ${_med.id ?? '—'} • ${_med.company}',
                  style: const TextStyle(
                    fontSize: 11, color: _tealLight,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _tealPale,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _tealBorder, width: 0.5),
            ),
            child: Text(
              'Qty: ${_med.quantity}',
              style: const TextStyle(
                fontSize: 11,
                color: _tealDark,
                fontWeight: FontWeight.w500,
              ),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF0FBF7), width: 0.5),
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
                hintStyle: const TextStyle(color: _tealBorder, fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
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
              children: [
                // Medicine banner
                _buildMedicineBanner(),
                const SizedBox(height: 10),

                _buildErrorBanner(),

                // Basic info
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

                // Price & stock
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

                // Update button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _update,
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
                        Icon(Icons.check_rounded,
                            color: _tealPale, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Update medicine',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _tealPale,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Delete button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : _showDeleteDialog,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _errorBorder, width: 0.5),
                      backgroundColor: _errorBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.delete_outline_rounded,
                            color: _errorText, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Delete medicine',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _errorText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}