import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'mapa_atendimento.dart';
import 'snackbar_mensagem.dart';
import '../utils/resumir_endereco.dart';

class EnderecoAtendimento extends StatelessWidget {
  final String endereco;
  final GeoPoint? localizacao;

  const EnderecoAtendimento({
    super.key,
    required this.endereco,
    required this.localizacao,
  });

  void _abrirMapa(BuildContext context) {
    final coordenadas = localizacao;

    if (coordenadas == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        snackBarErro('Este atendimento não tem localização cadastrada.'),
      );
      return;
    }

    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 440,
          height: MediaQuery.sizeOf(context).height * 0.65,
          // Mantém os avisos no modal, sem repeti-los na tela atrás dele.
          child: ScaffoldMessenger(
            child: MapaAtendimento(
              latitude: coordenadas.latitude,
              longitude: coordenadas.longitude,
              endereco: endereco,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _abrirMapa(context),

      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F7),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFF2DCE4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 18,
              color: const Color(0xFFFC6C85),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    resumirEndereco(endereco),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF392B36),
                      fontSize: 13,
                    ),
                  ),
                  if (localizacao == null) ...[
                    const SizedBox(height: 4),
                    const Text(
                      'Localização não confirmada',
                      style: TextStyle(color: Color(0xFF8D7882), fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            if (localizacao != null) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFFB94D68),
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
