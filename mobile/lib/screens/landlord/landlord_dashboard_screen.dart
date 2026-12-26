import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_strings.dart';
import '../../constants/theme_constants.dart';
import '../../models/property_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/api_service.dart';
import 'edit_property_screen.dart';

class LandlordDashboardScreen extends StatefulWidget {
  const LandlordDashboardScreen({super.key});

  @override
  State<LandlordDashboardScreen> createState() => _LandlordDashboardScreenState();
}

class _LandlordDashboardScreenState extends State<LandlordDashboardScreen> {
  final ApiService _api = ApiService();
  List<PropertyModel> _properties = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _api.get(ApiConstants.myProperties);
      if (res['success'] == true) {
        final raw = res['data'] as List? ?? [];
        setState(() {
          _properties = raw.map((e) => PropertyModel.fromJson(e)).toList();
          _loading = false;
        });
      } else {
        setState(() {
          _error = res['message']?.toString() ?? 'Failed to load properties';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final locale = Provider.of<LocaleProvider>(context).locale;
    final user = auth.user;

    // Permission check: only landlord or admin allowed
    if (!auth.isAuthenticated || user == null || (!user.isLandlord && !user.isAdmin)) {
      return Scaffold(
        appBar: AppBar(title: Text(AppStrings.t(locale, 'landlord_dashboard'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 56, color: AppColors.accentRose),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t(locale, 'access_denied'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.t(locale, 'landlord_dashboard')),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadProperties),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : RefreshIndicator(
                  onRefresh: _loadProperties,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFBAE6FD)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Color(0xFF0369A1), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                AppStrings.t(locale, 'monthly_policy'),
                                style: const TextStyle(fontSize: 12, color: Color(0xFF0C4A6E), fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_properties.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: Text('No properties yet.')),
                        )
                      else
                        ..._properties.map((prop) {
                          final canEdit = prop.canEdit || user.isAdmin;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    prop.primaryImageUrl,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 72,
                                      height: 72,
                                      color: AppColors.border,
                                      child: const Icon(Icons.home),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        prop.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${prop.pricePerMonth.toStringAsFixed(0)}/mo • ${prop.khanDistrict}',
                                        style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: prop.status == 'available' ? AppColors.primaryLight : Colors.grey.shade200,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              prop.status.toUpperCase(),
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: prop.status == 'available' ? AppColors.primaryDark : Colors.grey.shade700,
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          if (canEdit)
                                            ElevatedButton.icon(
                                              onPressed: () async {
                                                final updated = await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) => EditPropertyScreen(property: prop),
                                                  ),
                                                );
                                                if (updated == true) {
                                                  _loadProperties();
                                                }
                                              },
                                              icon: const Icon(Icons.edit, size: 14),
                                              label: Text(AppStrings.t(locale, 'edit'), style: const TextStyle(fontSize: 11)),
                                              style: ElevatedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                minimumSize: Size.zero,
                                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              ),
                                            )
                                          else
                                            Text(
                                              '${AppStrings.t(locale, 'locked_until')} ${prop.nextEditAt ?? ''}',
                                              style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
    );
  }
}
