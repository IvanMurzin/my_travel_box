import 'package:flutter/material.dart';
import 'package:my_travel_box/core/types/decimal.dart';

import '../utils/ds_moneys.dart';

class DSAmountText extends StatelessWidget {
  const DSAmountText({
    super.key,
    required this.amount,
    this.currencyCode,
    this.style,
    this.textAlign,
  });

  final Decimal amount;
  final String? currencyCode;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        DSMoneys.format(amount, currencyCode: currencyCode),
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
      ),
    );
  }
}
