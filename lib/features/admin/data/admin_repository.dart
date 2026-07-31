import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/category_model.dart';
import 'models/subcategory_model.dart';
import 'models/product_model.dart';
import 'models/banner_model.dart';
import 'models/hero_image_model.dart';
import 'models/store_settings_model.dart';
import 'models/address_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  final user = ref.watch(currentUserProvider);
  // If user is logged in and is an admin, they get their own store scope.
  // Wait, we need to know if they are an admin.
  // If they are not an admin, they should get a null storeId so they see all products.
  final userModel = ref.watch(userModelProvider).value;
  final isAdmin = userModel?.role == 'Admin';
  
  if (isAdmin && user != null) {
    return AdminRepository(storeId: user.uid);
  }
  return AdminRepository(storeId: null); // Normal users see all stores combined
});

class AdminRepository {
  final String? storeId;
  final DatabaseReference _rootDb = FirebaseDatabase.instance.ref();

  AdminRepository({this.storeId});

  DatabaseReference get _db {
    if (storeId == null) throw Exception('Admin permissions required for this operation');
    return _rootDb.child('stores').child(storeId!);
  }

  // --- Categories ---
  Stream<List<CategoryModel>> getCategories() {
    if (storeId != null) {
      return _db.child('categories').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        return data.entries.map((e) => CategoryModel.fromMap(e.value, e.key)).toList();
      });
    } else {
      return _rootDb.child('stores').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        List<CategoryModel> all = [];
        data.forEach((sId, storeData) {
          final items = storeData['categories'] as Map<dynamic, dynamic>?;
          if (items != null) {
            items.forEach((k, v) => all.add(CategoryModel.fromMap(v, k)));
          }
        });
        return all;
      });
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    final ref = _db.child('categories').push();
    await ref.set(category.toMap());
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _db.child('categories').child(category.id).update(category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    await _db.child('categories').child(id).remove();
  }

  // --- SubCategories ---
  Stream<List<SubCategoryModel>> getSubCategories() {
    if (storeId != null) {
      return _db.child('subcategories').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        return data.entries.map((e) => SubCategoryModel.fromMap(e.value, e.key)).toList();
      });
    } else {
      return _rootDb.child('stores').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        List<SubCategoryModel> all = [];
        data.forEach((sId, storeData) {
          final items = storeData['subcategories'] as Map<dynamic, dynamic>?;
          if (items != null) {
            items.forEach((k, v) => all.add(SubCategoryModel.fromMap(v, k)));
          }
        });
        return all;
      });
    }
  }

  Future<void> addSubCategory(SubCategoryModel subcategory) async {
    final ref = _db.child('subcategories').push();
    await ref.set(subcategory.toMap());
  }

  Future<void> updateSubCategory(SubCategoryModel subcategory) async {
    await _db.child('subcategories').child(subcategory.id).update(subcategory.toMap());
  }

  Future<void> deleteSubCategory(String id) async {
    await _db.child('subcategories').child(id).remove();
  }

  // --- Products ---
  Stream<List<ProductModel>> getProducts() {
    if (storeId != null) {
      return _db.child('products').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        return data.entries.map((e) => ProductModel.fromMap(e.value, e.key)).toList();
      });
    } else {
      return _rootDb.child('stores').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        List<ProductModel> all = [];
        data.forEach((sId, storeData) {
          final items = storeData['products'] as Map<dynamic, dynamic>?;
          if (items != null) {
            items.forEach((k, v) => all.add(ProductModel.fromMap(v, k)));
          }
        });
        return all;
      });
    }
  }

  Stream<List<ProductModel>> getFeaturedProducts() {
    return getProducts().map((products) => products.where((p) => p.isFeatured).toList());
  }

  Stream<List<ProductModel>> getTrendingProducts() {
    return getProducts().map((products) => products.where((p) => p.isTrending).toList());
  }

  Stream<List<ProductModel>> getProductsByCategory(String categoryId) {
    return getProducts().map((products) => products.where((p) => p.categoryId == categoryId).toList());
  }

  Stream<List<ProductModel>> getProductsBySubCategory(String subCategoryId) {
    return getProducts().map((products) => products.where((p) => p.subCategoryId == subCategoryId).toList());
  }

  Future<void> addProduct(ProductModel product) async {
    final ref = _db.child('products').push();
    await ref.set(product.toMap());
  }

  Future<void> updateProduct(ProductModel product) async {
    await _db.child('products').child(product.id).update(product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _db.child('products').child(id).remove();
  }

  // --- Banners ---
  Stream<List<BannerModel>> getBanners() {
    if (storeId != null) {
      return _db.child('banners').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        return data.entries.map((e) => BannerModel.fromMap(e.value, e.key)).toList();
      });
    } else {
      return _rootDb.child('stores').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        List<BannerModel> all = [];
        data.forEach((sId, storeData) {
          final items = storeData['banners'] as Map<dynamic, dynamic>?;
          if (items != null) {
            items.forEach((k, v) => all.add(BannerModel.fromMap(v, k)));
          }
        });
        return all;
      });
    }
  }

  Future<void> addBanner(BannerModel banner) async {
    final ref = _db.child('banners').push();
    await ref.set(banner.toMap());
  }

  Future<void> updateBanner(BannerModel banner) async {
    await _db.child('banners').child(banner.id).update(banner.toMap());
  }

  Future<void> deleteBanner(String id) async {
    await _db.child('banners').child(id).remove();
  }

  // --- Hero Images ---
  Stream<List<HeroImageModel>> getHeroImages() {
    if (storeId != null) {
      return _db.child('heroImages').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        final list = data.entries.map((e) => HeroImageModel.fromMap(e.value, e.key)).toList();
        list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        return list;
      });
    } else {
      return _rootDb.child('stores').onValue.map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        List<HeroImageModel> all = [];
        data.forEach((sId, storeData) {
          final items = storeData['heroImages'] as Map<dynamic, dynamic>?;
          if (items != null) {
            items.forEach((k, v) => all.add(HeroImageModel.fromMap(v, k)));
          }
        });
        all.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        return all;
      });
    }
  }

  Future<void> addHeroImage(HeroImageModel heroImage) async {
    final ref = _db.child('heroImages').push();
    await ref.set(heroImage.toMap());
  }

  Future<void> updateHeroImage(HeroImageModel heroImage) async {
    await _db.child('heroImages').child(heroImage.id).update(heroImage.toMap());
  }

  Future<void> deleteHeroImage(String id) async {
    await _db.child('heroImages').child(id).remove();
  }

  // --- Settings ---
  Stream<StoreSettingsModel?> getStoreSettings() {
    if (storeId == null) return Stream.value(null);
    return _db.child('settings').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return null;
      return StoreSettingsModel.fromMap(data);
    });
  }

  Future<void> saveStoreSettings(StoreSettingsModel settings) async {
    await _db.child('settings').set(settings.toMap());
  }

  // --- Address ---
  Stream<AddressModel?> getStoreAddress() {
    if (storeId == null) return Stream.value(null);
    return _db.child('address').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return null;
      return AddressModel.fromMap(data);
    });
  }

  Future<void> saveStoreAddress(AddressModel address) async {
    await _db.child('address').set(address.toMap());
  }
}
