================================================================================
RRMS - ROOM RENTAL MANAGEMENT SYSTEM (ỨNG DỤNG QUẢN LÝ PHÒNG TRỌ)
================================================================================

1. THÔNG TIN ĐỒ ÁN
--------------------------------------------------------------------------------
- Tên hệ thống    : RRMS - Room Rental Management System
                    (Ứng dụng Quản lý Phòng trọ dành cho Chủ trọ & Người thuê)
- Môn học / Nhóm  : Capstone Project 1 - CMU-SE 450 - Team C1SE.68
- Đơn vị đào tạo  : Trường Đào tạo Quốc tế - Đại học Duy Tân
                    (International School - Duy Tan University)
- GVHD            : ThS. Nguyễn Chiến Thắng
- Thành viên nhóm : Nguyễn Minh Duy (Leader)
                    Nguyễn Minh Chiến
                    Nguyễn Lê Huy Hoàng
                    Nguyễn Lê Trọng Bằng
- Email liên hệ   : duyminh0935@gmail.com
- Phiên bản       : 1.0.4+7 (Android package: com.nguyenminhduy.rrms)
- Kho mã nguồn    : https://github.com/DuyMinh3010/room-rental-management-system
- Google Play     : https://play.google.com/store/apps/details?id=com.nguyenminhduy.rrms
                    (Kênh Thử nghiệm khép kín / Closed Testing)


2. GIỚI THIỆU CHỨC NĂNG & CÔNG NGHỆ SỬ DỤNG
--------------------------------------------------------------------------------
2.1. Công nghệ chính
- Frontend (Mobile) : Flutter (Dart SDK >= 3.9.0 < 4.0.0; kiểm thử trên Flutter
                      3.47.2, Dart 3.13.2), Material 3.
- Backend / Cloud   : Firebase Authentication (Email/Mật khẩu & Google Sign-In),
                      Cloud Firestore (giao dịch Transaction & Security Rules),
                      Firebase Cloud Functions (Node.js 22 - tùy chọn gói Blaze).
- Tiện ích          : Xuất & in hóa đơn PDF hỗ trợ tiếng Việt (pdf, printing,
                      font DejaVuSans.ttf), chụp/nén ảnh CCCD (image_picker, image).

2.2. Hai vai trò trong cùng một ứng dụng
- Chủ trọ (Landlord):
  + Quản lý danh sách phòng (tìm kiếm, lọc trạng thái Trống / Đang cho thuê /
    Đang sửa, thanh truy cập nhanh Người thuê - Dịch vụ - Bảo trì).
  + Quản lý người thuê (hồ sơ, chụp/chọn ảnh CCCD 2 mặt, chống trùng Email /
    Số điện thoại / CCCD, chuyển phòng).
  + Quản lý dịch vụ (theo chỉ số, theo phòng, theo người) và nhập chỉ số điện/nước.
  + Quản lý hợp đồng thuê phòng (chỉ phòng Trống mới được lập hợp đồng, mỗi phòng
    có duy nhất 1 Trưởng phòng, chốt chỉ số ban đầu, sắp xếp theo ngày/phòng).
  + Phát hành hóa đơn, xác nhận thanh toán, xuất/chia sẻ hóa đơn PDF, thông báo.
  + Quản lý yêu cầu bảo trì và mã mời dãy trọ cố định (Invite Code).
- Người thuê (Tenant):
  + Tham gia phòng bằng Mã mời dãy trọ (đối chiếu tự động theo Email).
  + Xác nhận chuyển phòng, xem tổng quan phòng, hợp đồng, dịch vụ và chỉ số.
  + Xem hóa đơn hàng tháng và gửi báo đã thanh toán đến chủ trọ.
  + Gửi / hủy và theo dõi tiến độ yêu cầu bảo trì.
  + Chuyển đổi hoặc nâng cấp tài khoản thành Chủ trọ.


3. CẤU TRÚC THƯ MỤC MÃ NGUỒN
--------------------------------------------------------------------------------
room-rental-management-system/
|-- lib/                         # Mã nguồn chính của ứng dụng Flutter
|   |-- main.dart                # Điểm khởi chạy ứng dụng, Firebase & giao diện
|   |-- firebase_options.dart    # Cấu hình Firebase cho nền tảng Android
|   |-- models/                  # Mô hình dữ liệu (Record, định dạng hiển thị)
|   |-- screens/                 # Các màn hình Chủ trọ, Người thuê, Đăng nhập
|   |-- services/                # AppStore, SparkCommands, Billing, GoogleAuth, PDF
|   |-- utils/                   # Bộ kiểm tra hợp lệ & chống trùng (validators.dart)
|   |-- widgets/                 # Widget dùng chung, Bottom Bar, Form, QR preview
|-- android/                     # Cấu hình dự án Android (Gradle Kotlin DSL)
|   |-- app/build.gradle.kts     # Cấu hình package, SDK, signingConfigs
|   |-- app/google-services.json # Tệp cấu hình Firebase Android (quan-li-phong)
|-- assets/                      # Font tiếng Việt DejaVuSans.ttf & hình ảnh/logo
|-- firebase/                    # Bản sao firestore.rules & storage.rules
|-- functions/                   # Firebase Cloud Functions (Node.js 22 - tùy chọn)
|-- test/                        # Unit Test & Widget Test (flutter test)
|-- firestore.rules              # Quy tắc bảo mật Cloud Firestore
|-- firestore.indexes.json       # Chỉ mục truy vấn Cloud Firestore
|-- firebase.json                # Cấu hình Firebase CLI & FlutterFire
|-- pubspec.yaml                 # Khai báo phiên bản & thư viện Flutter
|-- index.html                   # Trang giới thiệu và hướng dẫn cài đặt RRMS
|-- README.md                    # Mô tả kiến trúc dữ liệu & phân quyền Firestore
|-- HUONG_DAN_DEMO.md            # Kịch bản demo chức năng chi tiết
|-- readme.txt                   # Hướng dẫn cài đặt, cấu hình và triển khai (tệp này)


4. YÊU CẦU MÔI TRƯỜNG & CÁC BƯỚC CÀI ĐẶT
--------------------------------------------------------------------------------
4.1. Công cụ cần cài đặt trên máy
- Git                      : https://git-scm.com/downloads
- Flutter SDK (>= 3.9.0)   : https://docs.flutter.dev/get-started/install
                             (Đã kiểm thử ổn định trên Flutter 3.47.2 / Dart 3.13.2)
- Java JDK 17 trở lên      : Yêu cầu bởi Android Gradle Plugin 9.1.0 & Gradle 9.3.1
                             (Có sẵn trong Android Studio hoặc cài Temurin JDK 17/21)
- Android Studio / VS Code :
  + Cài Android SDK (Android API 24 trở lên) và Android SDK Command-line Tools.
  + Tạo máy ảo Android (Android Emulator / LDPlayer) hoặc dùng điện thoại Android
    đã bật chế độ USB Debugging.
  + Nếu dùng VS Code: cài thêm extension "Flutter" và "Dart".
- (Tùy chọn - chỉ cần nếu muốn triển khai lại Firestore Rules / Cloud Functions):
  + Node.js >= 22 (https://nodejs.org/)
  + Firebase CLI: npm install -g firebase-tools

4.2. Các bước tải mã nguồn và cài đặt thư viện
Bước 1: Clone mã nguồn từ GitHub (hoặc giải nén file .rar đã clone sẵn):
    git clone https://github.com/DuyMinh3010/room-rental-management-system.git
    cd room-rental-management-system

Bước 2: Kiểm tra môi trường Flutter & Android SDK:
    flutter doctor
    (Đảm bảo các mục Flutter, Android toolchain và IDE không báo lỗi dấu X).

Bước 3: Tải đầy đủ các gói thư viện Flutter theo pubspec.yaml:
    flutter pub get

Bước 4: (Tùy chọn) Nếu cần kiểm tra hoặc triển khai Cloud Functions:
    cd functions
    npm install
    cd ..


5. HƯỚNG DẪN CẤU HÌNH HỆ THỐNG
--------------------------------------------------------------------------------
5.1. Cấu hình Firebase mặc định (chạy ngay được)
Mã nguồn đã được cấu hình sẵn kết nối tới dự án Firebase "quan-li-phong":
- android/app/google-services.json:
    + package_name     : com.nguyenminhduy.rrms
    + mobilesdk_app_id : 1:744238998639:android:7a7c166eaa2f089246d99a
    + Web OAuth Client : 744238998639-krci5o2vka5gnjfiagmkdv23ismp461q.apps.googleusercontent.com
- lib/firebase_options.dart: đã đồng bộ khớp hoàn toàn với google-services.json.
- lib/services/google_auth_service.dart: đã truyền đúng serverClientId.

Lưu ý về Google Sign-In khi chạy chế độ Debug trên máy tính mới:
- Đăng nhập bằng Email/Mật khẩu hoạt động ngay trên mọi máy.
- Chức năng "Đăng nhập bằng Google" yêu cầu mã SHA-1 của keystore đã đăng ký trên
  Firebase Console. Nếu chạy Debug trên máy mới chưa đăng ký SHA-1 debug, lấy mã
  SHA-1 bằng lệnh:
      keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android
  sau đó thêm SHA-1 này vào Firebase Console -> Project Settings -> Your apps
  (com.nguyenminhduy.rrms) -> Add fingerprint.

5.2. Nếu muốn triển khai trên một dự án Firebase mới của riêng bạn
1. Tạo project mới tại https://console.firebase.google.com/
2. Bật Authentication -> Sign-in method: Email/Password và Google.
3. Khởi tạo cơ sở dữ liệu Cloud Firestore.
4. Đăng ký ứng dụng Android với package name "com.nguyenminhduy.rrms", thêm SHA-1
   và tải tệp google-services.json thay vào android/app/google-services.json.
5. Chạy FlutterFire CLI để sinh lại lib/firebase_options.dart:
      dart pub global activate flutterfire_cli
      flutterfire configure
6. Cập nhật hằng số serverClientId (Web Client ID có client_type = 3 trong
   google-services.json) tại tệp lib/services/google_auth_service.dart.
7. Triển khai Firestore Rules & Indexes lên project mới:
      firebase login
      firebase deploy --project <PROJECT_ID> --only firestore:rules,firestore:indexes

5.3. Cấu hình ký số bản Release (CHỈ CẦN khi tự build bản Release .apk / .aab)
Vì lý do bảo mật, tệp khóa ký (upload-keystore.jks) và android/key.properties
không được đưa lên kho mã nguồn công khai (đã được loại trừ trong .gitignore).
- Để chạy chế độ Debug (flutter run), KHÔNG CẦN tạo tệp này.
- Để build bản Release (.apk / .aab), thực hiện:
  1. Tạo tệp keystore (nếu chưa có):
     keytool -genkey -v -keystore android/upload-keystore.jks -storetype JKS ^
       -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  2. Tạo tệp android/key.properties với nội dung:
     storePassword=<MAT_KHAU_KEYSTORE>
     keyPassword=<MAT_KHAU_KEY>
     keyAlias=upload
     storeFile=upload-keystore.jks


6. HƯỚNG DẪN TRIỂN KHAI & CHẠY CHƯƠNG TRÌNH
--------------------------------------------------------------------------------
6.1. Chạy ứng dụng trên máy ảo hoặc điện thoại Android (Chế độ Debug)
1. Khởi động máy ảo Android (Android Emulator / LDPlayer) hoặc cắm điện thoại
   Android qua cáp USB (đã bật USB Debugging).
2. Kiểm tra danh sách thiết bị đang kết nối:
      flutter devices
3. Chạy chương trình:
      flutter run
   Hoặc chỉ định rõ mã thiết bị (ví dụ emulator-5554):
      flutter run -d emulator-5554
   (Lưu ý: Nếu thiết bị/máy ảo đang cài sẵn bản RRMS từ Google Play, cần gỡ cài
   đặt trước bằng lệnh: adb uninstall com.nguyenminhduy.rrms để tránh xung đột
   chữ ký số).

6.2. Kiểm tra phân tích tĩnh & chạy bộ kiểm thử tự động
- Kiểm tra phân tích tĩnh (Static Analysis):
      flutter analyze
- Chạy toàn bộ Unit Test & Widget Test:
      flutter test
- (Tùy chọn) Kiểm tra cú pháp Cloud Functions:
      cd functions && npm run check && cd ..

6.3. Triển khai Backend Firebase (khi có thay đổi Rules / Indexes / Functions)
- Triển khai Firestore Security Rules & Indexes (hoạt động trên gói miễn phí Spark):
      firebase deploy --project quan-li-phong --only firestore:rules,firestore:indexes
- (Tùy chọn - yêu cầu gói Blaze) Triển khai Cloud Functions tự động lập hóa đơn
  định kỳ hằng giờ (billingHourly):
      firebase deploy --project quan-li-phong --only functions

6.4. Đóng gói bản phát hành Release (Android APK & Android App Bundle .aab)
(Yêu cầu đã cấu hình android/key.properties theo Mục 5.3):
- Dọn cache và tải lại thư viện:
      flutter clean
      flutter pub get
- Xuất file cài đặt trực tiếp (.apk):
      flutter build apk --release
      -> Kết quả: build/app/outputs/flutter-apk/app-release.apk
- Xuất file tải lên Google Play Console (.aab):
      flutter build appbundle --release
      -> Kết quả: build/app/outputs/bundle/release/app-release.aab


7. HƯỚNG DẪN SỬ DỤNG & KIỂM THỬ NHANH
--------------------------------------------------------------------------------
7.1. Luồng Chủ trọ (Landlord)
1. Mở ứng dụng -> Chọn "Đăng ký" -> Chọn vai trò "Chủ trọ" -> Nhập Họ tên, SĐT,
   Email, Mật khẩu -> Tạo tài khoản và đăng nhập (hoặc đăng nhập bằng Google).
2. Tại tab "Phòng" -> Bấm "+ Thêm" để tạo phòng mới (tên phòng, giá, diện tích,
   sức chứa, ngày chốt tiền).
3. Bấm thẻ truy cập nhanh "Dịch vụ" -> Tạo các dịch vụ (Điện, Nước, Wifi, Rác).
4. Tại tab "Hợp đồng" -> Bấm "+ Thêm" -> Chọn phòng Trống -> Nhập thông tin
   Trưởng phòng (có kiểm tra chống trùng Email/SĐT/CCCD) và chỉ số điện/nước ban đầu.
5. Tại tab "Phòng" -> Sao chép "Mã mời dãy trọ" (Invite Code) để gửi cho người thuê.
6. Cuối tháng: vào "Dịch vụ" -> "Nhập chỉ số" -> nhập chỉ số mới -> sang tab
   "Hóa đơn" -> phát hành hóa đơn, xuất PDF và xác nhận thu tiền.

7.2. Luồng Người thuê (Tenant)
1. Đăng ký / Đăng nhập với vai trò "Người thuê" bằng đúng Email mà chủ trọ đã
   thêm vào phòng.
2. Nhập "Mã mời dãy trọ" để hệ thống tự động đối chiếu Email và đưa vào đúng phòng.
3. Xem thông tin phòng, hợp đồng, dịch vụ/chỉ số, hóa đơn (bấm "Báo đã thanh toán")
   và gửi yêu cầu bảo trì ngay trong ứng dụng.

* Xem chi tiết kịch bản trình bày từng bước trong tệp HUONG_DAN_DEMO.md.


8. XỬ LÝ SỰ CỐ THƯỜNG GẶP
--------------------------------------------------------------------------------
- Lỗi "INSTALL_FAILED_UPDATE_INCOMPATIBLE":
  Thiết bị đang cài bản RRMS ký bằng khóa khác (từ CH Play). Chạy:
      adb uninstall com.nguyenminhduy.rrms
  sau đó chạy lại "flutter run".
- Lỗi cache đường dẫn SDK / Gradle khi mở trên máy tính khác:
  Chạy:
      flutter clean
      flutter pub get
      flutter run
- Lỗi thiếu khóa ký khi chạy "flutter build apk --release" / "appbundle --release":
  Xem lại Mục 5.3 để tạo android/upload-keystore.jks và android/key.properties,
  hoặc chạy chế độ Debug bằng lệnh "flutter run".

================================================================================
Team C1SE.68 - Capstone Project 1 - International School, Duy Tan University
================================================================================
