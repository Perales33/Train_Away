import 'package:flutter/material.dart';
import 'package:train_away/domain/models/oferta.dart';
import 'package:go_router/go_router.dart';

class OfertTile extends StatelessWidget{
  const OfertTile({required this.oferta});

  final Oferta oferta;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text('${oferta.fecha.day}/${oferta.fecha.month}/${oferta.fecha.year}'),
      subtitle: Text('${oferta.precio.toStringAsFixed(2)} € por persona'),
      onTap: () => context.pop(oferta.fecha),
    );
  }
}