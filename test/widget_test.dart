import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tenant_property_app/main.dart';
import 'package:tenant_property_app/models/property.dart';
import 'package:tenant_property_app/state/tenant_app_state.dart';

void main() {
  testWidgets(
      'Tenant app renders all 5 main screens and submits an owner inquiry',
      (WidgetTester tester) async {
    final state = TenantAppState();

    await tester.pumpWidget(TenantPropertyApp(appState: state));
    await tester.pumpAndSettle();

    // 1. Home Screen
    expect(find.text('Home and Room Rentals'), findsOneWidget);
    expect(find.text('Available Properties'), findsOneWidget);

    // 2. Map Screen
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Homes in Austin, TX'), findsOneWidget);
    expect(find.text('Directions'), findsWidgets);

    // 3. Search & Filter Screen
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Search & Filter'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Zilker');
    await tester.pumpAndSettle();
    expect(find.text('1 Property Found'), findsOneWidget);

    // 4. Property Details Screen
    await tester.tap(find.text('Sunlit Craftsman Home Near Zilker').last);
    await tester.pumpAndSettle();
    expect(find.text('About This Property'), findsOneWidget);
    expect(find.text('Location & Directions'), findsOneWidget);

    // 5. Owner Contact Screen
    await tester.tap(find.text('Contact Owner'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule a Viewing'), findsOneWidget);
    expect(find.text('Send Message to Owner'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your Full Name'),
      'Alex Rivera',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '5125550199',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'alex@example.com',
    );

    final submitBtn = find.text('Send Inquiry & Request Tour');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Inquiry Sent!'), findsOneWidget);
    expect(state.inquiries.length, 1);
    expect(state.inquiries.first.tenantName, 'Alex Rivera');
  });

  test('PropertyFilter accurately filters by type, price, beds, and amenities',
      () {
    final state = TenantAppState();
    const filter = PropertyFilter(
      selectedTypes: {PropertyType.house, PropertyType.villa},
      minPrice: 3000,
      maxPrice: 5000,
      minBedrooms: 3,
      petFriendlyOnly: true,
    );

    final matches = filter.apply(state.availableProperties);
    expect(matches, isNotEmpty);
    for (final p in matches) {
      expect(
        p.type == PropertyType.house || p.type == PropertyType.villa,
        isTrue,
      );
      expect(p.monthlyRent, inInclusiveRange(3000, 5000));
      expect(p.bedrooms, greaterThanOrEqualTo(3));
      expect(p.isPetFriendly, isTrue);
    }
  });
}
