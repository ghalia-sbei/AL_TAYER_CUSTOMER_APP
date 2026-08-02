import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/widgets/faq_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FaqsView extends StatefulWidget {
  const FaqsView({super.key});

  @override
  State<FaqsView> createState() => _FaqsViewState();
}

class _FaqsViewState extends State<FaqsView> {
  static const _faqs = [
    _FaqItem(
      question: 'شو بيصير إذا تعدلت شروط الاستخدام وما عاد ناسبتني؟',
      answer:
          'شروط الاستخدام هي العقد القانوني والتشغيلي يلي ينظم العمل على منصة Move It. في حال تم تعديل الشروط (مثل نسب العمولات أو سياسات التوصيل) وما كانت بتناسبك، فالنظام رح يطلب منك الموافقة عليها للاستمرار باستخدام التطبيق. إذا فضلت عدم الموافقة، يمكنك بكل بساطة طلب حذف حسابك نهائياً من داخل الإعدادات لتنتهي العلاقة التعاقدية وتسوية أي ذمم مالية معلقة.',
    ),
    _FaqItem(
      question: 'كيف بتنحسب تكلفة الشحن والتوصيل بالتطبيق؟',
      answer:
          'يتم احتساب التكلفة بناءً على عدة عوامل مثل المسافة، وقت التنفيذ، نوع المركبة، وأي رسوم إضافية مرتبطة بالخدمة. يتم عرض السعر المتوقع قبل تأكيد الطلب.',
    ),
    _FaqItem(
      question:
          'شو بيصير إذا السائق ما قدر يسلّم البضاعة لأن المستلم غايب أو رفض الاستلام؟',
      answer:
          'في حال تعذّر التسليم بسبب غياب المستلم أو رفضه الاستلام، يتواصل السائق معك عبر التطبيق لاتخاذ الإجراء المناسب، وقد تُطبَّق رسوم إضافية حسب سياسة المنصة وحالة الطلب.',
    ),
  ];

  int? _expandedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'الأسئلة الشائعة',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            itemCount: _faqs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final faq = _faqs[index];
              return FaqCard(
                question: faq.question,
                answer: faq.answer,
                isExpanded: _expandedIndex == index,
                onTap: () {
                  setState(() {
                    _expandedIndex =
                        _expandedIndex == index ? null : index;
                  });
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FaqItem {
  const _FaqItem({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;
}
