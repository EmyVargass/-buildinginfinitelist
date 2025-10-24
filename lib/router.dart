import 'package:go_router/go_router.dart';
import '../pokemon_cards/view/view.dart';
import '../pokemon_cards/view/card_detail_page.dart';

final GoRouter router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const CardsPage(),
    ),
    GoRoute(
      path: '/card/:cardId',
      builder: (context, state) {
        final cardId = state.pathParameters['cardId']!;
        return CardDetailPage(cardId: cardId);
      },
    ),
  ],
);