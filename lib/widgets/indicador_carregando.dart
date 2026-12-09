import 'package:flutter/material.dart';

Widget indicadorCarregando(Color cor) => SizedBox(
  width: 20,
  height: 20,
  child: CircularProgressIndicator(color: cor, strokeWidth: 2.5),
);
