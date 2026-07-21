import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/text_box.dart';
import 'package:flutter/material.dart';

class PasswordInstructions {
  PasswordInstructions._();

  static const String title = 'تعليمات كلمة المرور:';

  static const List<String> rules = [
    '1- لا تقل عن 8 خانات ولا تزيد عن 32 خانة.',
    '2- يجب أن تحتوي على حرف كبير واحد على الأقل [A-Z].',
    '3- يجب أن تحتوي على حرف صغير واحد على الأقل [a-z].',
    '4- يجب أن تحتوي على رقم واحد على الأقل [0-9].',
    '5- يجب أن تحتوي على رمز خاص واحد على الأقل لحماية الحساب من هجمات التخمين والقاموس (مثل: @, \$, !, %, *, ., &, ?).',
    '6- يجب ألا تحتوي كلمة المرور على أي مسافات فارغة.',
  ];
}

class PasswordInstructionsBox extends StatelessWidget {
  const PasswordInstructionsBox({super.key});

  @override
  Widget build(BuildContext context) {
    return AppTextBox(
      type: AppTextBoxType.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            PasswordInstructions.title,
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicRegular14.copyWith(height: 1.6),
          ),
          const SizedBox(height: 4),
          ...PasswordInstructions.rules.map(
            (rule) => Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                rule,
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicRegular14.copyWith(height: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
