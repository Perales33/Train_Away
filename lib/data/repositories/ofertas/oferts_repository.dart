import 'package:train_away/domain/models/oferta.dart';

// Contrato para obtener ofertas de forma progresiva.
abstract class OfertsRepository {
  Stream<Oferta> ofertas();
}
