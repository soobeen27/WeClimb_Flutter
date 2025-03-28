import 'package:flutter/material.dart';
import 'package:flutter_holo_date_picker/flutter_holo_date_picker.dart';

class YearMonthPickerButton extends StatefulWidget {
  final DateTime? initialDate; // ✅ 외부에서 초기값 받을 수 있음
  final void Function(DateTime)? onChanged;

  const YearMonthPickerButton({super.key, this.initialDate, this.onChanged});

  @override
  State<YearMonthPickerButton> createState() => _YearMonthPickerButtonState();
}

class _YearMonthPickerButtonState extends State<YearMonthPickerButton> {
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate ?? DateTime.now();
  }

  Future<void> _pickDate() async {
    final datePicked = await DatePicker.showSimpleDatePicker(
      context,
      dateFormat: "yyyy-MM",
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      looping: true,
      titleText: '날짜 선택',
      cancelText: '취소',
      confirmText: '확인',
    );

    if (datePicked != null) {
      setState(() {
        selectedDate = datePicked;
      });
      widget.onChanged?.call(datePicked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = "${selectedDate.year}년 ${selectedDate.month}월";

    return GestureDetector(
      onTap: _pickDate,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
