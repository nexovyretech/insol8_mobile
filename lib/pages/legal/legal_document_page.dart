import 'package:flutter/material.dart';

import 'package:insol8_mobile/models/legal_document.dart';
import 'package:insol8_mobile/theme/app_colors.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';

class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    // Figma: Work Sans 10 body and 13 bold headings in #171310.
    const text = Color(0xFF171310);
    final bodyStyle = AppTextStyles.caption.copyWith(color: text);
    final headingStyle = AppTextStyles.body.copyWith(
      color: text,
      fontWeight: FontWeight.w700,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 41),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Transform.translate(
                  offset: const Offset(-7, 0),
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 37,
                      height: 37,
                    ),
                    style: IconButton.styleFrom(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 22),
                    color: Colors.black,
                    tooltip: 'Back',
                  ),
                ),
              ),
              const SizedBox(height: 13),
              Expanded(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            document.title,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.heading.copyWith(color: text),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Center(
                          child: Text(
                            'Last updated: ${document.lastUpdated}',
                            textAlign: TextAlign.center,
                            style: bodyStyle,
                          ),
                        ),
                        const SizedBox(height: 18),
                        for (final paragraph in document.introduction) ...[
                          Text(paragraph, style: bodyStyle),
                          const SizedBox(height: 12),
                        ],
                        for (final section in document.sections) ...[
                          Text(section.heading, style: headingStyle),
                          const SizedBox(height: 8),
                          for (final paragraph in section.paragraphs) ...[
                            Text(paragraph, style: bodyStyle),
                            const SizedBox(height: 10),
                          ],
                          for (final group in section.bulletGroups) ...[
                            if (group.label != null) ...[
                              Text(
                                group.label!,
                                style: bodyStyle.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],
                            for (final item in group.items)
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 8,
                                  bottom: 4,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('•  ', style: bodyStyle),
                                    Expanded(
                                      child: Text(item, style: bodyStyle),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 8),
                          ],
                          for (final paragraph
                              in section.closingParagraphs) ...[
                            Text(paragraph, style: bodyStyle),
                            const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
