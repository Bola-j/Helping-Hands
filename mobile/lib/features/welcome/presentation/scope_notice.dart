import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';

class ScopeNotice extends StatelessWidget {
  const ScopeNotice({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    return AppCard(
      padding: const EdgeInsets.all(20),
      backgroundColor: AppColors.white,
      child: Row(
        textDirection: textDirection,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset('assets/icons/scope-shield.svg'),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: AppColors.ink,
                fontFamily: 'DMSans',
                fontFamilyFallback: ['NotoSansArabic'],
                fontSize: 14,
                height: 21 / 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
