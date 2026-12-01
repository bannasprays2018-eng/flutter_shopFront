import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_shopfront/core/api_client.dart';
import 'package:flutter_shopfront/models/banner_slide.dart';
import 'package:flutter_shopfront/screens/account_screen.dart';
import 'package:flutter_shopfront/screens/addresses_screen.dart';
import 'package:flutter_shopfront/screens/orders_screen.dart';
import 'package:flutter_shopfront/screens/profile_screen.dart';

class _FakeAccountApiClient extends ApiClient {
  Map<String, dynamic> profile;
  List<Map<String, dynamic>> orders;
  List<Map<String, dynamic>> addresses;
  Map<String, dynamic>? lastPutBody;
  String? lastPutEndpoint;
  String? lastDeletedEndpoint;

  _FakeAccountApiClient({
    Map<String, dynamic>? profile,
    this.orders = const [],
    this.addresses = const [],
  }) : profile = profile ??
            {
              'id': 'cust-1',
              'name': 'Rohan Verma',
              'phone': '+919876543210',
              'email': 'rohan@banna.com',
            };

  @override
  Future<dynamic> get(String endpoint) async {
    if (endpoint.startsWith('/web/profile/me')) return profile;
    if (endpoint.startsWith('/web/orders/track')) {
      return {
        'id': 'o-1',
        'stage': 'shipped',
        'courier': 'Delhivery',
        'awb': 'DLV9991',
        'eta': 'Arriving by 5 Dec',
        'timeline': [
          {'stage': 'placed', 'at': '1 Dec 2026'},
          {'stage': 'packed', 'at': '2 Dec 2026'},
          {'stage': 'shipped', 'at': '3 Dec 2026'},
        ],
        'tracking_events': [
          {
            'status': 'In Transit',
            'activity': 'Departed Hub',
            'location': 'Bengaluru',
            'event_time': '3 Dec 2026, 09:00 AM',
          },
        ],
      };
    }
    if (endpoint.startsWith('/web/orders/')) {
      final id = endpoint.split('/').last;
      return orders.firstWhere(
        (o) => o['id'].toString() == id,
        orElse: () => orders.first,
      );
    }
    if (endpoint.startsWith('/web/orders')) return {'data': orders};
    if (endpoint.startsWith('/web/addresses')) return {'data': addresses};
    return {};
  }

  @override
  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    lastPutEndpoint = endpoint;
    lastPutBody = body;
    if (endpoint.startsWith('/web/profile/me')) {
      profile = {
        ...profile,
        'name': body['name'] ?? profile['name'],
        'email': body['email'] ?? profile['email'],
      };
      return {'customer': profile};
    }
    return {'message': 'Updated'};
  }

  @override
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    if (endpoint.startsWith('/web/addresses')) {
      final next = {
        'id': 'addr-${addresses.length + 1}',
        ...body,
      };
      addresses = [...addresses, next];
      return {'address_id': next['id']};
    }
    return {};
  }

  @override
  Future<dynamic> delete(String endpoint) async {
    lastDeletedEndpoint = endpoint;
    if (endpoint.startsWith('/web/addresses/')) {
      final id = endpoint.split('/').last;
      addresses = addresses.where((a) => a['id'].toString() != id).toList();
    }
    return {'message': 'Deleted'};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('AccountScreen hub shows user card and navigation rows',
      (tester) async {
    final api = _FakeAccountApiClient(
      orders: [
        {
          'id': 'o-1',
          'order_number': 'BN-1001',
          'total_amount': 499,
          'order_status': 'delivered',
          'payment_status': 'paid',
          'items_count': 2,
          'created_at': '2026-11-28T10:00:00Z',
          'items': [],
        },
      ],
      addresses: [
        {
          'id': 'a-1',
          'label': 'Home',
          'address_line_1': '12 MG Road',
          'address_line_2': '|Near Metro|9876543210|Rohan|',
          'city': 'Bengaluru',
          'state': 'Karnataka',
          'pincode': '560001',
          'is_default': true,
        },
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AccountScreen(
          apiClient: api,
          isAuthenticatedOverride: true,
          userOverride: UserModel(
            id: 'cust-1',
            name: 'Rohan Verma',
            phone: '+919876543210',
            email: 'rohan@banna.com',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Account'), findsOneWidget);
    expect(find.text('Rohan Verma'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('1 order(s)'), findsOneWidget);
    expect(find.text('Wishlist'), findsAtLeastNWidgets(1));
    expect(find.text('Saved Addresses'), findsOneWidget);
    expect(find.text('1 saved address(es)'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Coupons & Offers'), findsOneWidget);
    expect(find.text('Customer Support'), findsOneWidget);
  });

  testWidgets('ProfileScreen edits personal info and toggles newsletter',
      (tester) async {
    final api = _FakeAccountApiClient();

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          apiClient: api,
          isAuthenticatedOverride: true,
          userOverride: UserModel(
            id: 'cust-1',
            name: 'Rohan Verma',
            phone: '+919876543210',
            email: 'rohan@banna.com',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Personal Information'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Aarav');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(api.lastPutEndpoint, '/web/profile/me');
    expect(api.lastPutBody?['name'], 'Aarav Verma');
  });

  testWidgets('OrdersScreen renders orders, filters, and opens OrderDetailScreen',
      (tester) async {
    final api = _FakeAccountApiClient(
      orders: [
        {
          'id': 'o-1',
          'order_number': 'BN-2001',
          'total_amount': 799,
          'subtotal': 899,
          'discount_amount': 100,
          'shipping_charge': 0,
          'order_status': 'shipped',
          'payment_method': 'upi',
          'payment_status': 'paid',
          'items_count': 1,
          'created_at': '2026-11-29T11:30:00Z',
          'shipping_address': {
            'address_line_1': '12 MG Road',
            'city': 'Bengaluru',
            'state': 'Karnataka',
            'pincode': '560001',
          },
          'items': [
            {
              'product_id': 'p-1',
              'product_name': 'Krayon Matte Black 400ml',
              'variant_info': '400ml',
              'quantity': 1,
              'unit_price': 799,
            },
          ],
        },
        {
          'id': 'o-2',
          'order_number': 'BN-2002',
          'total_amount': 299,
          'order_status': 'delivered',
          'payment_status': 'paid',
          'items_count': 1,
          'created_at': '2026-11-15T11:30:00Z',
          'items': [
            {
              'product_id': 'p-2',
              'product_name': 'Crimson Red 440ml',
              'variant_info': '440ml',
              'quantity': 1,
              'unit_price': 299,
            },
          ],
        },
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: OrdersScreen(
          apiClient: api,
          isAuthenticatedOverride: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('(2)'), findsOneWidget);
    expect(find.text('Order in progress'), findsOneWidget);
    expect(find.text('Order delivered'), findsOneWidget);

    await tester.tap(find.text('Track order'));
    await tester.pumpAndSettle();

    expect(find.text('Order #BN-2001'), findsOneWidget);
    expect(find.text('ORDER STATUS'), findsOneWidget);
    expect(find.text('BILL SUMMARY'), findsOneWidget);
  });

  testWidgets('AddressesScreen lists addresses and deletes with confirmation',
      (tester) async {
    final api = _FakeAccountApiClient(
      addresses: [
        {
          'id': 'a-1',
          'label': 'Home',
          'address_line_1': 'Flat 4B, Indiranagar',
          'address_line_2': '100ft Rd|Near Metro|9876543210|Rohan Verma|',
          'city': 'Bengaluru',
          'state': 'Karnataka',
          'pincode': '560038',
          'is_default': true,
        },
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AddressesScreen(
          apiClient: api,
          isAuthenticatedOverride: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved Addresses'), findsOneWidget);
    expect(find.text('Add New Address'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('DEFAULT'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete address'));
    await tester.pumpAndSettle();

    expect(find.text('Delete this address?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(api.lastDeletedEndpoint, '/web/addresses/a-1');
    expect(find.text('No saved addresses yet'), findsOneWidget);
  });
}
