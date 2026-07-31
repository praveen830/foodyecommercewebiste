import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/services/database_service.dart';

class FavoritesNotifier extends Notifier<List<String>> {
  StreamSubscription? _wishlistSub;

  @override
  List<String> build() {
    final user = ref.watch(currentUserProvider);
    
    _wishlistSub?.cancel();
    
    if (user != null) {
      final dbService = ref.watch(databaseServiceProvider);
      _wishlistSub = dbService.getWishlist(user.uid).listen((items) {
        Future.microtask(() => state = items);
      });
      return [];
    } else {
      return [];
    }
  }

  Future<void> toggleFavorite(String productId) async {
    final user = ref.read(currentUserProvider);
    final isFav = state.contains(productId);
    
    if (user != null) {
      await ref.read(databaseServiceProvider).toggleWishlist(user.uid, productId, !isFav);
    } else {
      if (isFav) {
        state = state.where((id) => id != productId).toList();
      } else {
        state = [...state, productId];
      }
    }
  }

  bool isFavorite(String productId) {
    return state.contains(productId);
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<String>>(() {
  return FavoritesNotifier();
});
