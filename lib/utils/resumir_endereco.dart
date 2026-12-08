String resumirEndereco(String endereco) {
  // As expressões só alteram o final para preservar nomes como "Rua Piauí".
  return endereco
      .replaceFirst(
        RegExp(r',\s*(Brazil|Brasil)\s*$', caseSensitive: false),
        '',
      )
      .replaceFirst(
        RegExp(r'\s*(,|-)\s*Piau[ií]\s*$', caseSensitive: false),
        ' - PI',
      )
      .trim();
}
