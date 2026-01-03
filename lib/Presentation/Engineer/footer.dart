import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

// use same provider you already created in header file
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

class WebFooter extends ConsumerWidget {
  const WebFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final isDark = mode == ThemeMode.dark;

    final bg = isDark ? const Color(0xFF0B1020) : Colors.white;
    final border = isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0);
    final text1 = isDark ? Colors.white : const Color(0xFF0F172A);
    final text2 = isDark ? Colors.white70 : const Color(0xFF64748B);

    return Container(
      width: double.infinity,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: border)),
      ),
      child: LayoutBuilder(
        builder: (ctx, c) {
          final isCompact = c.maxWidth < 900;

          final left = _leftBlock(text1, text2, isDark);
          final right = _rightBlock(context, text2, isDark);

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                left,
                const SizedBox(height: 10),
                right,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: left),
              right,
            ],
          );
        },
      ),
    );
  }

  Widget _leftBlock(Color text1, Color text2, bool isDark) {
    return Row(
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            Text(
              "FIOT DATA MASTER",
              style: TextStyle(color: text1, fontWeight: FontWeight.w900, fontSize: 13.5),
            ),
          ],
        ),
        Spacer(),
        Text(
          "© ${DateTime.now().year} Rax Tech International",
          style: TextStyle(color: text2, fontWeight: FontWeight.w700, fontSize: 12.5),
        ),
        Spacer(),
        Text(
          "",
          style: TextStyle(color: text2, fontWeight: FontWeight.w700, fontSize: 12.5),
        ),
      ],
    );
  }

  Widget _rightBlock(BuildContext context, Color text2, bool isDark) {
    return Wrap(
      spacing: 10,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _footerLink(
          label: "Privacy",
          textColor: text2,
          onTap: () {
            // Navigator.pushNamed(context, Routes.privacy);
          },
        ),
        _dot(text2),
        _footerLink(
          label: "Terms",
          textColor: text2,
          onTap: () {
            // Navigator.pushNamed(context, Routes.terms);
          },
        ),
        _dot(text2),
        _footerLink(
          label: "Help",
          textColor: text2,
          onTap: () {
            // Navigator.pushNamed(context, Routes.help);
          },
        ),
        const SizedBox(width: 6),

        // small "scroll to top" button
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // If you have a ScrollController, call controller.animateTo(0,...)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Scroll to top")),
            );
          },
          child: Container(
            width: 38,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0)),
            ),
            child: Icon(
              Icons.keyboard_arrow_up_rounded,
              color: isDark ? Colors.white70 : Colors.black54,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  static Widget _dot(Color c) => Text("•", style: TextStyle(color: c, fontWeight: FontWeight.w900));

  static Widget _footerLink({
    required String label,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }

  static Widget _pill({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFFF1B04C)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12.2,
              color: isDark ? Colors.white70 : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}
