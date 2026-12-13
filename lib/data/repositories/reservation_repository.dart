import 'package:train_away/domain/models/reserva.dart';

abstract class ReservationRepository 
{
  Future<int> insertReserva(Reserva reserva);
  Future<List<Reserva>> selectReservas();
  Future<Reserva?> selectReserva(int id);
}