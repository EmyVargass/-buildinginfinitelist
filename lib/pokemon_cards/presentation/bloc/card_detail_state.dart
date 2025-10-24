part of 'card_detail_bloc.dart';

enum CardDetailStatus { initial, loading, success, failure }

final class CardDetailState extends Equatable {
  const CardDetailState({
    this.status = CardDetailStatus.initial,
    this.card,
    this.errorMessage,
  });

  final CardDetailStatus status;
  final PokemonCard? card;
  final String? errorMessage;

  CardDetailState copyWith({
    CardDetailStatus? status,
    PokemonCard? card,
    String? errorMessage,
  }) {
    return CardDetailState(
      status: status ?? this.status,
      card: card ?? this.card,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, card, errorMessage];
}