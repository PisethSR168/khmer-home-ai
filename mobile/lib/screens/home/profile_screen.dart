import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_strings.dart';
import '../../constants/theme_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/flag_icon.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/login_screen.dart';
import '../landlord/landlord_dashboard_screen.dart';
import '../viewing/my_viewings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final locale = localeProvider.locale;
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.t(locale, 'my_profile')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profile Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: auth.isAuthenticated && user != null
                ? Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.primary,
                        backgroundImage: user.avatar != null
                            ? NetworkImage(user.avatar!)
                            : null,
                        child: user.avatar == null
                            ? Text(
                                user.name.substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                user.role.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.border,
                        child: Icon(Icons.person, color: AppColors.textMuted),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Guest User',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Sign in to access your appointments & saved rooms',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                                );
                              },
                              child: const Text(
                                'Sign In / Register &rarr;',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 20),

          // Menu Options
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                // Role-based Permission Control: Landlord Dashboard
                if (auth.isAuthenticated && user != null && (user.isLandlord || user.isAdmin)) ...[
                  _buildMenuItem(
                    icon: Icons.home_work_outlined,
                    title: AppStrings.t(locale, 'landlord_dashboard'),
                    subtitle: AppStrings.t(locale, 'landlord_dashboard_sub'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LandlordDashboardScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.border),
                ],

                // Role-based Permission Control: Admin Dashboard
                if (auth.isAuthenticated && user != null && user.isAdmin) ...[
                  _buildMenuItem(
                    icon: Icons.admin_panel_settings_outlined,
                    title: AppStrings.t(locale, 'admin_dashboard'),
                    subtitle: AppStrings.t(locale, 'admin_dashboard_sub'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 56, color: AppColors.border),
                ],

                _buildMenuItem(
                  icon: Icons.calendar_today_outlined,
                  title: AppStrings.t(locale, 'my_viewings'),
                  subtitle: AppStrings.t(locale, 'my_viewings_sub'),
                  onTap: () {
                    if (auth.isAuthenticated) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyViewingsScreen()),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    }
                  },
                ),
                const Divider(height: 1, indent: 56, color: AppColors.border),
                _buildMenuItem(
                  icon: Icons.electric_bolt_outlined,
                  title: AppStrings.t(locale, 'edc_rates'),
                  subtitle: AppStrings.t(locale, 'edc_rates_sub'),
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 56, color: AppColors.border),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: FlagIcon(locale: locale, width: 22, height: 15),
                  ),
                  title: Text(
                    '${AppStrings.t(locale, 'language')}: ${locale == 'km' ? 'ភាសាខ្មែរ' : 'English'}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  subtitle: Text(
                    AppStrings.t(locale, 'language_sub'),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                  trailing: const Icon(Icons.swap_horiz, size: 18, color: AppColors.primary),
                  onTap: () => localeProvider.toggleLocale(),
                ),
                const Divider(height: 1, indent: 56, color: AppColors.border),
                _buildMenuItem(
                  icon: Icons.help_outline,
                  title: AppStrings.t(locale, 'support'),
                  subtitle: AppStrings.t(locale, 'support_sub'),
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (auth.isAuthenticated)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => auth.logout(),
                icon: const Icon(Icons.logout, color: AppColors.accentRose, size: 18),
                label: Text(AppStrings.t(locale, 'sign_out'), style: const TextStyle(color: AppColors.accentRose)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.accentRose),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
