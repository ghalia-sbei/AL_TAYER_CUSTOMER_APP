import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/text_box.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/vehicle_type_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/repositories/place_order_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class VehiclesGuideView extends StatefulWidget {
  const VehiclesGuideView({super.key});

  @override
  State<VehiclesGuideView> createState() => _VehiclesGuideViewState();
}

class _VehiclesGuideViewState extends State<VehiclesGuideView> {
  static const _tipText =
      'يجب عليك ضمان ان لا يتجاوز الحجم و الوزن الكلي سعة المركبة القصوى';

  final _repository = getIt<PlaceOrderRepository>();

  List<VehicleTypeModel> _vehicles = const [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadVehicleTypes();
  }

  Future<void> _loadVehicleTypes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _repository.getVehicleTypes();
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _isLoading = false;
        _errorMessage = failure.message;
      }),
      (vehicles) => setState(() {
        _isLoading = false;
        _vehicles = vehicles;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'دليل المركبات',
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextBox(
                  type: AppTextBoxType.tip,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'نصيحة : ',
                          style: AppTextStyles.arabicBold14.copyWith(
                            color: AppColors.primary500,
                            height: 1.6,
                          ),
                        ),
                        TextSpan(
                          text: _tipText,
                          style: AppTextStyles.arabicRegular14.copyWith(
                            color: AppColors.primary500,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_errorMessage != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.arabicRegular14.copyWith(
                          color: AppColors.error500,
                        ),
                      ),
                    ),
                  )
                else if (_vehicles.isEmpty)
                  Center(
                    child: Text(
                      'لا توجد مركبات متاحة',
                      style: AppTextStyles.arabicRegular14.copyWith(
                        color: AppColors.gray400,
                      ),
                    ),
                  )
                else
                  _VehiclesGuideTable(
                    rows: _vehicles
                        .map(
                          (v) => _VehicleGuideRow(
                            v.name,
                            _formatDimension(v.maxLengthCm),
                            _formatDimension(v.maxWidthCm),
                            _formatDimension(v.maxHeightCm),
                            _formatDimension(v.maxWeightKg),
                          ),
                        )
                        .toList(),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _formatDimension(num? value) {
    if (value == null) return '-';
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(0);
  }
}

class _VehicleGuideRow {
  const _VehicleGuideRow(
    this.name,
    this.length,
    this.width,
    this.height,
    this.weight,
  );

  final String name;
  final String length;
  final String width;
  final String height;
  final String weight;
}

class _VehiclesGuideTable extends StatelessWidget {
  const _VehiclesGuideTable({required this.rows});

  final List<_VehicleGuideRow> rows;

  static const double _gap = 4;
  static const double _radius = 4;
  static const int _vehicleFlex = 5;
  static const int _dimFlex = 2;
  static const int _weightFlex = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        const SizedBox(height: _gap),
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: _gap),
          _buildDataRow(rows[i]),
        ],
      ],
    );
  }

  Widget _buildHeader() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: _vehicleFlex,
            child: _HeaderCell(text: 'المركبات', radius: _radius),
          ),
          const SizedBox(width: _gap),
          Expanded(
            flex: _dimFlex * 3,
            child: Column(
              children: [
                const Expanded(
                  child: _HeaderCell(
                    text: 'الحجم المقدر للعنصر (cm)',
                    radius: _radius,
                  ),
                ),
                const SizedBox(height: _gap),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const [
                      Expanded(
                        child: _HeaderCell(text: 'الطول', radius: _radius),
                      ),
                      SizedBox(width: _gap),
                      Expanded(
                        child: _HeaderCell(text: 'العرض', radius: _radius),
                      ),
                      SizedBox(width: _gap),
                      Expanded(
                        child: _HeaderCell(text: 'الارتفاع', radius: _radius),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: _gap),
          Expanded(
            flex: _weightFlex,
            child: const _HeaderCell(text: 'الوزن (KG)', radius: _radius),
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(_VehicleGuideRow row) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: _vehicleFlex,
            child: _BodyCell(text: row.name, radius: _radius),
          ),
          const SizedBox(width: _gap),
          Expanded(
            flex: _dimFlex,
            child: _BodyCell(text: row.length, radius: _radius),
          ),
          const SizedBox(width: _gap),
          Expanded(
            flex: _dimFlex,
            child: _BodyCell(text: row.width, radius: _radius),
          ),
          const SizedBox(width: _gap),
          Expanded(
            flex: _dimFlex,
            child: _BodyCell(text: row.height, radius: _radius),
          ),
          const SizedBox(width: _gap),
          Expanded(
            flex: _weightFlex,
            child: _BodyCell(text: row.weight, radius: _radius),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.text, required this.radius});

  final String text;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.accent100,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.arabicBold14.copyWith(
          color: AppColors.accent800,
          height: 1.3,
        ),
      ),
    );
  }
}

class _BodyCell extends StatelessWidget {
  const _BodyCell({required this.text, required this.radius});

  final String text;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.arabicRegular12.copyWith(
          color: AppColors.primary800,
          height: 1.3,
        ),
      ),
    );
  }
}
