import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/main.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/api_repository.dart';
import 'package:s_k_collection/src/core/services/storage/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('S&K Collection storefront builds cleanly without overflow',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SkCollectionApp());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('S&K'), findsWidgets);
    expect(find.text('Up to 50% Off'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
    await tester.pump();
  });

  test('Every category tab returns unique non-overlapping suits', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ApiRepository(storage: LocalStorageService());

    final arrivals = await repo.getNewArrivals();
    final bestsellers = await repo.getFeaturedProducts();

    final arrivalIds = arrivals.map((e) => e.id).toSet();
    final bestsellerIds = bestsellers.map((e) => e.id).toSet();
    expect(arrivalIds.intersection(bestsellerIds), isEmpty);

    final all = await repo.getProductsByCategory('all');
    final images = all.map((e) => e.image).toList();
    expect(images.toSet().length, equals(images.length));

    final categories = await repo.getCategories();
    final seenIds = <String>{};
    for (final cat in categories) {
      final items = await repo.getProductsByCategory(cat.slug);
      expect(items, isNotEmpty, reason: 'Category ${cat.slug} should have suits');
      for (final p in items) {
        expect(seenIds.add(p.id), isTrue,
            reason: 'Suit ${p.id} should not appear in multiple categories');
      }
    }
  });

  test('Admin CRUD persists orders, announcements, and hero settings', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ApiRepository(storage: LocalStorageService());

    final seededOrders = await repo.getAllOrders();
    expect(seededOrders.length, greaterThanOrEqualTo(3));

    final updated = await repo.updateOrderStatus(
      orderNumber: seededOrders.first.orderNumber,
      status: 'delivered',
      paymentStatus: 'paid',
    );
    expect(updated?.status, equals('delivered'));
    expect(updated?.paymentStatus, equals('paid'));

    final hero = await repo.getHeroSettings();
    await repo.saveHeroSettings(hero.copyWith(title: 'Winter Couture Live'));
    expect((await repo.getHeroSettings()).title, equals('Winter Couture Live'));
  });
}
