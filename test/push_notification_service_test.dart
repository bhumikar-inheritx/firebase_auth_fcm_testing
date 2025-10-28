// import 'package:firebase_auth_demo/services/local_notification.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:mockito/annotations.dart';
// import 'package:mockito/mockito.dart';
//
// import 'mocks.mocks.dart';
//
// // Generate mock for FirebaseMessaging
// @GenerateMocks([FirebaseMessaging])
// void main() {
//   // Initialize Flutter test binding (no platform channels needed)
//   TestWidgetsFlutterBinding.ensureInitialized();
//
//   late MockFirebaseMessaging mockFirebaseMessaging;
//   late PushNotificationService service;
//
//   setUpAll(() async {
//     // Stub LocalNotificationService methods to no-op during tests
//     await PushNotificationService.init();
//   });
//
//   setUp(() {
//     mockFirebaseMessaging = MockFirebaseMessaging();
//     when(
//       mockFirebaseMessaging.getToken(),
//     ).thenAnswer((_) async => 'mockToken123');
//     service = PushNotificationService(firebaseMessaging: mockFirebaseMessaging);
//   });
//
//   group('PushNotificationService', () {
//     test('initialize should request permission and get token', () async {
//       // Arrange
//       when(
//         mockFirebaseMessaging.requestPermission(
//           alert: anyNamed('alert'),
//           badge: anyNamed('badge'),
//           sound: anyNamed('sound'),
//         ),
//       ).thenAnswer(
//         (_) async => const NotificationSettings(
//           authorizationStatus: AuthorizationStatus.authorized,
//           alert: AppleNotificationSetting.enabled,
//           badge: AppleNotificationSetting.enabled,
//           sound: AppleNotificationSetting.enabled,
//           announcement: AppleNotificationSetting.enabled,
//           carPlay: AppleNotificationSetting.disabled,
//           criticalAlert: AppleNotificationSetting.disabled,
//           lockScreen: AppleNotificationSetting.enabled,
//           notificationCenter: AppleNotificationSetting.enabled,
//           showPreviews: AppleShowPreviewSetting.always,
//           timeSensitive: AppleNotificationSetting.enabled,
//           providesAppNotificationSettings: AppleNotificationSetting.enabled,
//         ),
//       );
//
//       when(
//         mockFirebaseMessaging.getToken(),
//       ).thenAnswer((_) async => 'mockToken123');
//
//       // Act
//       await service.initialize();
//
//       // Assert
//       verify(
//         mockFirebaseMessaging.requestPermission(
//           alert: true,
//           badge: true,
//           sound: true,
//         ),
//       ).called(1);
//
//       verify(mockFirebaseMessaging.getToken()).called(1);
//     });
//
//     test('showNotification executes without throwing error', () async {
//       // Act + Assert
//       await expectLater(
//         PushNotificationService.showNotification(
//           title: 'Mock title',
//           body: 'Mock body',
//         ),
//         completes,
//       );
//     });
//   });
// }
