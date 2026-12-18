import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:insol8_mobile/theme/app_spacing.dart';
import 'package:insol8_mobile/theme/app_text_styles.dart';

/// Six code boxes, 46 x 56 each, with the digit in Sora 24 bold.
class VerificationCodeInput extends StatelessWidget {
  const VerificationCodeInput({
    super.key,
    required this.controllers,
    required this.focusNodes,
    required this.onChanged,
  }) : assert(controllers.length == focusNodes.length);

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final void Function(int index, String value) onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < controllers.length; index++) ...[
          Expanded(
            child: SizedBox(
              height: AppSpacing.fieldHeight,
              child: TextField(
                controller: controllers[index],
                focusNode: focusNodes[index],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                textAlignVertical: TextAlignVertical.center,
                maxLength: 1,
                expands: true,
                maxLines: null,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTextStyles.title.copyWith(color: Colors.black),
                decoration: const InputDecoration(
                  counterText: '',
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) => onChanged(index, value),
              ),
            ),
          ),
          if (index != controllers.length - 1) const SizedBox(width: 4),
        ],
      ],
    );
  }
}
