import 'package:flutter/material.dart';

class CampoAuth extends StatelessWidget {
  const CampoAuth({
    super.key,
    required this.controller,
    required this.rotulo,
    required this.icone,
    this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.sufixo,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String rotulo;
  final IconData icone;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final Widget? sufixo;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    const corMelancia = Color.fromARGB(255, 252, 108, 133);

    OutlineInputBorder borda(Color cor) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: cor),
    );

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      enabled: enabled,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: rotulo,
        labelStyle: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        prefixIcon: Icon(icone, color: corMelancia, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 40),
        suffixIcon: sufixo,
        filled: true,
        fillColor: Colors.grey.shade50,
        floatingLabelStyle: const TextStyle(color: corMelancia),
        border: borda(Colors.grey.shade200),
        enabledBorder: borda(Colors.grey.shade200),
        focusedBorder: borda(corMelancia),
      ),
    );
  }
}
