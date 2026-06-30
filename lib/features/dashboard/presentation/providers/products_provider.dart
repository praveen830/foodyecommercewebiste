import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../admin/data/admin_repository.dart';
import '../../../admin/data/models/product_model.dart';

final productsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(adminRepositoryProvider).getProducts();
});
