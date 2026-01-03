// submenu.dart
// Hover submenu for Reports showing 5 report options

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ReportsSubmenu extends StatelessWidget {
  final Function(int) onSelect;

  const ReportsSubmenu({
    super.key,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.assessment,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Reports',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),

          // Menu Items
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildMenuItem(
                  icon: Icons.fact_check_outlined,
                  color: const Color(0xFF3B82F6),
                  title: 'Device Registration Status',
                  subtitle: 'Track device approvals',
                  route: 61,
                ),
                _buildMenuItem(
                  icon: Icons.shopping_cart_outlined,
                  color: const Color(0xFF3B82F6),
                  title: 'Order Status Report',
                  subtitle: 'Monitor order fulfillment',
                  route: 62,
                ),
                _buildMenuItem(
                  icon: Icons.calendar_month_outlined,
                  color: const Color(0xFF3B82F6),
                  title: 'Subscription Report',
                  subtitle: 'View subscription status',
                  route: 63,
                ),
                _buildMenuItem(
                  icon: Icons.inventory_2_outlined,
                  color: const Color(0xFF3B82F6),
                  title: 'Stock Report',
                  subtitle: 'Check inventory levels',
                  route: 64,
                ),
                _buildMenuItem(
                  icon: Icons.monitor_heart_outlined,
                  color: const Color(0xFF3B82F6),
                  title: 'Device Monitoring',
                  subtitle: 'Live device status',
                  route: 65,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required int route,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSelect(route),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: color.withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
