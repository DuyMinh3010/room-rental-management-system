// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:capstone1/firebase_options.dart';
import 'package:capstone1/screens/login_page.dart';
import 'package:capstone1/screens/register_page.dart';
import 'package:capstone1/screens/room_page.dart';
import 'package:capstone1/services/google_auth_service.dart';
import 'package:capstone1/widgets/common.dart';

void main() {
  testWidgets('login page renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('RRMS'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsWidgets);
    expect(find.text('Đăng nhập với vai trò'), findsOneWidget);
    expect(find.text('Chủ trọ'), findsOneWidget);
    expect(find.text('Người thuê'), findsOneWidget);
  });

  testWidgets('login role can be selected before entering credentials', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.tap(find.text('Chủ trọ'));
    await tester.pump();

    expect(find.text('Vui lòng chọn Chủ trọ hoặc Người thuê'), findsNothing);
  });

  testWidgets('login requires selecting a role', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pump();

    expect(find.text('Vui lòng chọn Chủ trọ hoặc Người thuê'), findsOneWidget);
  });

  testWidgets('login validation is shown under each field', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('Mã mời dãy trọ (tùy chọn)'), findsNothing);
    await tester.tap(find.text('Người thuê'));
    await tester.pump();
    expect(find.text('Mã mời dãy trọ (tùy chọn)'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập email'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
  });

  testWidgets('register page renders role selection and requires a role', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    expect(find.text('Chủ trọ'), findsOneWidget);
    expect(find.text('Người thuê'), findsOneWidget);
    expect(
      find.textContaining('Số điện thoại', findRichText: true),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Tạo tài khoản'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Tạo tài khoản'));
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, 500));
    await tester.pump();

    expect(find.text('Vui lòng chọn Chủ trọ hoặc Người thuê'), findsOneWidget);
  });

  testWidgets('register role selection clears role error and shows hint', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    await tester.tap(find.text('Chủ trọ'));
    await tester.pump();

    expect(find.text('Vui lòng chọn Chủ trọ hoặc Người thuê'), findsNothing);
    expect(
      find.text(
        'Tài khoản Chủ trọ có quyền quản lý phòng, hợp đồng, hóa đơn và khách thuê.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Người thuê'));
    await tester.pump();

    expect(
      find.text(
        'Nhập mã mời từ chủ trọ để tự động đối chiếu email và vào đúng phòng ngay khi tạo tài khoản.',
      ),
      findsOneWidget,
    );
    expect(find.text('Mã mời vào phòng (tùy chọn)'), findsOneWidget);
  });

  testWidgets('register invite code validator enforces 6-8 alphanumeric chars', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    await tester.tap(find.text('Người thuê'));
    await tester.pump();

    final inviteField = find.widgetWithText(
      TextFormField,
      'VD: A7K92P (có thể nhập sau khi đăng nhập)',
    );
    await tester.enterText(inviteField, 'AB12');
    await tester.pump();
    expect(find.text('Mã mời gồm 6–8 ký tự chữ và số'), findsOneWidget);

    await tester.enterText(inviteField, '  abc123  ');
    await tester.pump();
    expect(find.text('Mã mời gồm 6–8 ký tự chữ và số'), findsNothing);

    await tester.enterText(inviteField, 'ABCD1234');
    await tester.pump();
    expect(find.text('Mã mời gồm 6–8 ký tự chữ và số'), findsNothing);
  });

  test('Firebase Android appId and Google serverClientId match RRMS release', () {
    expect(
      DefaultFirebaseOptions.android.appId,
      '1:744238998639:android:7a7c166eaa2f089246d99a',
    );
    expect(
      GoogleAuthService.serverClientId,
      '744238998639-krci5o2vka5gnjfiagmkdv23ismp461q.apps.googleusercontent.com',
    );
  });

  testWidgets('RrmsBottomBar renders only 4 tabs', (WidgetTester tester) async {
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: RrmsBottomBar(
            selectedIndex: 0,
            onTap: (index) => tapped = index,
          ),
        ),
      ),
    );

    expect(find.text('Phòng'), findsOneWidget);
    expect(find.text('Hóa đơn'), findsOneWidget);
    expect(find.text('Hợp đồng'), findsOneWidget);
    expect(find.text('Tài khoản'), findsOneWidget);
    expect(find.text('Người thuê'), findsNothing);
    expect(find.text('Dịch vụ'), findsNothing);
    expect(find.text('Bảo trì'), findsNothing);

    await tester.tap(find.text('Hóa đơn'));
    expect(tapped, 1);
    await tester.tap(find.text('Hợp đồng'));
    expect(tapped, 2);
    await tester.tap(find.text('Tài khoản'));
    expect(tapped, 3);
  });

  testWidgets('RoomQuickTaskbar navigates to Tenants, Services, Maintenance', (
    WidgetTester tester,
  ) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RoomQuickTaskbar(
            onOpenTenants: () => tapped.add('tenants'),
            onOpenServices: () => tapped.add('services'),
            onOpenMaintenance: () => tapped.add('maintenance'),
          ),
        ),
      ),
    );

    expect(find.text('Người thuê'), findsOneWidget);
    expect(find.text('Dịch vụ'), findsOneWidget);
    expect(find.text('Bảo trì'), findsOneWidget);

    await tester.tap(find.text('Người thuê'));
    await tester.tap(find.text('Dịch vụ'));
    await tester.tap(find.text('Bảo trì'));
    expect(tapped, ['tenants', 'services', 'maintenance']);
  });

  test('errorText converts technical errors to friendly Vietnamese', () {
    expect(isInternalTechnicalError(FlutterError('setState() callback argument returned a Future.')), isTrue);
    expect(isInternalTechnicalError(AssertionError('failed assertion')), isTrue);
    expect(isInternalTechnicalError(StateError('No element')), isTrue);
    expect(
      isInternalTechnicalError(
        StateError('Mã mời không tồn tại hoặc không chính xác'),
      ),
      isFalse,
    );

    expect(
      errorText(StateError('Mã mời không tồn tại hoặc không chính xác')),
      'Mã mời không tồn tại hoặc không chính xác',
    );
    expect(
      errorText(TimeoutException('Future not completed')),
      'Kết nối quá thời gian chờ. Vui lòng kiểm tra mạng và thử lại.',
    );
    expect(
      errorText(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
          message: 'Unable to resolve host firestore.googleapis.com',
        ),
      ),
      'Không kết nối được máy chủ. Vui lòng kiểm tra Internet và thử lại.',
    );
    expect(
      errorText(
        PlatformException(code: 'network_error', message: 'ApiException: 7'),
      ),
      'Lỗi kết nối mạng. Vui lòng kiểm tra Internet và thử lại.',
    );
    expect(
      errorText(Exception('SocketException: Failed host lookup')),
      'Không có kết nối mạng. Vui lòng kiểm tra Internet và thử lại.',
    );
  });

  testWidgets('showError and message suppress FlutterError and AssertionError on SnackBar', (
    WidgetTester tester,
  ) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    showError(
      capturedContext,
      FlutterError('setState() callback argument returned a Future.'),
    );
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);

    showError(capturedContext, AssertionError('some assertion'));
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);

    message(
      capturedContext,
      'FlutterError: setState() callback argument returned a Future.',
    );
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);

    showError(
      capturedContext,
      StateError('Mã mời không tồn tại hoặc không chính xác'),
    );
    await tester.pump();
    expect(
      find.text('Mã mời không tồn tại hoặc không chính xác'),
      findsOneWidget,
    );
  });
}
