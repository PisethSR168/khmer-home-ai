import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_strings.dart';
import '../../constants/theme_constants.dart';
import '../../models/property_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/api_service.dart';

class EditPropertyScreen extends StatefulWidget {
  final PropertyModel property;
  const EditPropertyScreen({super.key, required this.property});

  @override
  State<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _depositCtrl;
  late final TextEditingController _districtCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _descCtrl;
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.property.title);
    _priceCtrl = TextEditingController(text: widget.property.pricePerMonth.toStringAsFixed(0));
    _depositCtrl = TextEditingController(text: (widget.property.depositAmount ?? 0).toStringAsFixed(0));
    _districtCtrl = TextEditingController(text: widget.property.khanDistrict);
    _streetCtrl = TextEditingController(text: widget.property.streetAddress);
    _descCtrl = TextEditingController(text: widget.property.description);
    _status = widget.property.status;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _depositCtrl.dispose();
    _districtCtrl.dispose();
    _streetCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final res = await _api.put(
        ApiConstants.updateProperty(widget.property.id),
        {
          'title': _titleCtrl.text.trim(),
          'price_per_month': double.tryParse(_priceCtrl.text.trim()) ?? widget.property.pricePerMonth,
          'deposit_amount': double.tryParse(_depositCtrl.text.trim()) ?? 0,
          'khan_district': _districtCtrl.text.trim(),
          'street_address': _streetCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'status': _status,
        },
      );

      if (!mounted) return;
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message']?.toString() ?? 'Updated!'), backgroundColor: AppColors.primary),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message']?.toString() ?? 'Update failed'), backgroundColor: AppColors.accentRose),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.accentRose),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = Provider.of<LocaleProvider>(context).locale;

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.t(locale, 'edit_property'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Text(
                AppStrings.t(locale, 'monthly_policy'),
                style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleCtrl,
              decoration: InputDecoration(labelText: AppStrings.t(locale, 'title'), border: const OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: AppStrings.t(locale, 'price_month'), border: const OutlineInputBorder()),
                    validator: (v) => (v == null || double.tryParse(v) == null) ? 'Invalid' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _depositCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: AppStrings.t(locale, 'deposit'), border: const OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: ['available', 'rented', 'hidden'].contains(_status) ? _status : 'available',
              decoration: InputDecoration(labelText: AppStrings.t(locale, 'status'), border: const OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'available', child: Text('Available')),
                DropdownMenuItem(value: 'rented', child: Text('Rented')),
                DropdownMenuItem(value: 'hidden', child: Text('Hidden')),
              ],
              onChanged: (v) => setState(() => _status = v ?? 'available'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _districtCtrl,
              decoration: InputDecoration(labelText: AppStrings.t(locale, 'district'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _streetCtrl,
              decoration: InputDecoration(labelText: AppStrings.t(locale, 'street'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 5,
              decoration: InputDecoration(labelText: AppStrings.t(locale, 'description'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(AppStrings.t(locale, 'save_changes')),
            ),
          ],
        ),
      ),
    );
  }
}
