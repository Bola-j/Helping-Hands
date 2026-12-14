import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'welcome_content.dart';
import 'welcome_footer.dart';
import 'welcome_header.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final needsScrolling =
                MediaQuery.textScalerOf(context).scale(16) > 24;
            final padding = const EdgeInsets.fromLTRB(16, 16, 16, 24);
            if (needsScrolling) {
              return SingleChildScrollView(
                child: Padding(
                  padding: padding,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      WelcomeHeader(),
                      SizedBox(height: 24),
                      WelcomeContent(),
                      SizedBox(height: 24),
                      WelcomeFooter(),
                    ],
                  ),
                ),
              );
            }
            return Padding(
              padding: padding,
              child: const Column(
                children: [
                  WelcomeHeader(),
                  Expanded(child: WelcomeContentViewport()),
                  WelcomeFooter(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class WelcomeContentViewport extends StatelessWidget {
  const WelcomeContentViewport({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: const Center(child: WelcomeContent()),
        ),
      ),
    );
  }
}
