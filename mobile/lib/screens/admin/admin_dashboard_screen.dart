import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/api_constants.dart';
import '../../constants/app_strings.dart';
import '../../constants/theme_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _users = [];
  List<dynamic> _properties = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final usersRes = await _api.get(ApiConstants.adminUsers);
      final propsRes = await _api.get(ApiConstants.adminProperties);

      setState(() {
        final uData = usersRes['data'];
        _users = (uData is Map && uData['data'] is List) ? uData['data'] : (uData is List ? uData : []);
        final pData = propsRes['data'];
        _properties = (pData is Map && pData['data'] is List) ? pData['data'] : (pData is List ? pData : []);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _toggleUser(int id, bool newActive) async {
    final res = await _api.put(
      ApiConstants.adminToggleUser(id),
      {'is_active': newActive},
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message']?.toString() ?? 'Updated'),
        backgroundColor: res['success'] == true ? AppColors.primary : AppColors.accentRose,
      ),
    );
    if (res['success'] == true) {
      _loadData();
    }
  }

  Future<void> _toggleFeatured(int id, bool newFeatured) async {
    final res = await _api.put(
      ApiConstants.adminUpdateProperty(id),
      {'is_featured': newFeatured},
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message']?.toString() ?? 'Updated'),
        backgroundColor: res['success'] == true ? AppColors.primary : AppColors.accentRose,
      ),
    );
    if (res['success'] == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final locale = Provider.of<LocaleProvider>(context).locale;
    final user = auth.user;

    // Permission check: Admin only!
    if (!auth.isAuthenticated || user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(AppStrings.t(locale, 'admin_dashboard'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.security, size: 56, color: AppColors.accentRose),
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

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.t(locale, 'admin_dashboard')),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
          ],
          bottom: TabBar(
            labelColor: AppColors.primary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: '${AppStrings.t(locale, 'properties')} (${_properties.length})'),
              Tab(text: '${AppStrings.t(locale, 'users')} (${_users.length})'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : TabBarView(
                    children: [
                      // Properties Tab (Feature / Unfeature)
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _properties.length,
                        itemBuilder: (context, idx) {
                          final p = _properties[idx] as Map<String, dynamic>;
                          final isFeatured = p['is_featured'] == true || p['is_featured'] == 1;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p['title']?.toString() ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${p['price_per_month']}/mo • ${p['khan_district']} • ${isFeatured ? AppStrings.t(locale, 'featured') : AppStrings.t(locale, 'standard')}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isFeatured ? Colors.amber.shade800 : AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => _toggleFeatured(p['id'] as int, !isFeatured),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isFeatured ? Colors.grey.shade200 : Colors.amber.shade600,
                                    foregroundColor: isFeatured ? Colors.black87 : Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    minimumSize: Size.zero,
                                  ),
                                  child: Text(
                                    isFeatured ? AppStrings.t(locale, 'unfeature') : AppStrings.t(locale, 'make_featured'),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      // Users Tab (Suspend / Activate)
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _users.length,
                        itemBuilder: (context, idx) {
                          final u = _users[idx] as Map<String, dynamic>;
                          final isActive = u['is_active'] == true || u['is_active'] == 1;
                          final isAdmin = u['role'] == 'admin';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        u['name']?.toString() ?? '',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                      Text(
                                        '${u['email']} • ${(u['role'] ?? '').toString().toUpperCase()}',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        isActive ? AppStrings.t(locale, 'active') : AppStrings.t(locale, 'suspended'),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isActive ? AppColors.primary : AppColors.accentRose,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isAdmin)
                                  Text(AppStrings.t(locale, 'protected'), style: const TextStyle(fontSize: 11, color: AppColors.textMuted))
                                else
                                  ElevatedButton(
                                    onPressed: () => _toggleUser(u['id'] as int, !isActive),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isActive ? AppColors.accentRose : AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      minimumSize: Size.zero,
                                    ),
                                    child: Text(
                                      isActive ? AppStrings.t(locale, 'suspend') : AppStrings.t(locale, 'activate'),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
      ),
    );
  }
}
