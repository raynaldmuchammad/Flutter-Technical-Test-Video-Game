import 'package:equatable/equatable.dart';
import '../../domain/entities/game_detail.dart';

enum GameDetailStatus { initial, loading, success, failure }

class GameDetailState extends Equatable {
  final GameDetailStatus status;
  final GameDetail? gameDetail;
  final String? errorMessage;

  const GameDetailState({
    this.status = GameDetailStatus.initial,
    this.gameDetail,
    this.errorMessage,
  });

  GameDetailState copyWith({
    GameDetailStatus? status,
    GameDetail? gameDetail,
    String? errorMessage,
  }) {
    return GameDetailState(
      status: status ?? this.status,
      gameDetail: gameDetail ?? this.gameDetail,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, gameDetail, errorMessage];
}
