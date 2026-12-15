import 'package:train_away/domain/models/oferta.dart';

abstract class OfertsRepository {
  Stream<Oferta> ofertas();
}