import 'package:flutter/material.dart';

class DSRadii {
  const DSRadii({required this.s, required this.m, required this.l});

  final BorderRadius s;
  final BorderRadius m;
  final BorderRadius l;

  static const DSRadii base = DSRadii(
    s: BorderRadius.all(Radius.circular(10)),
    m: BorderRadius.all(Radius.circular(14)),
    l: BorderRadius.all(Radius.circular(18)),
  );
}
