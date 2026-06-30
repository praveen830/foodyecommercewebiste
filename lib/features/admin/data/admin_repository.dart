import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/category_model.dart';
import 'models/subcategory_model.dart';
import 'models/product_model.dart';
import 'models/banner_model.dart';
import 'models/hero_image_model.dart';
import 'models/store_settings_model.dart';
import 'models/address_model.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});

class AdminRepository {
  final DatabaseReference _db = FirebaseDatabase.instance.ref().child('store');

  // --- Categories ---
  Stream<List<CategoryModel>> getCategories() {
    return _db.child('categories').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      return data.entries.map((e) => CategoryModel.fromMap(e.value, e.key)).toList();
    });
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
    return _db.child('subcategories').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      return data.entries.map((e) => SubCategoryModel.fromMap(e.value, e.key)).toList();
    });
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
    return _db.child('products').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      return data.entries.map((e) => ProductModel.fromMap(e.value, e.key)).toList();
    });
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
    return _db.child('banners').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      return data.entries.map((e) => BannerModel.fromMap(e.value, e.key)).toList();
    });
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
    return _db.child('heroImages').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      final list = data.entries.map((e) => HeroImageModel.fromMap(e.value, e.key)).toList();
      list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      return list;
    });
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
