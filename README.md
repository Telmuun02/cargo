# Карго

Гадаадаас ирж буй ачааг бүртгэж, явцыг нь хянах Flutter апп. Хэрэглэгч ачаагаа бүртгүүлж хянана, админ жинлэж, төлөвийг нь урагшлуулна.

## Ажиллуулах

Flutter 3.47 (Dart 3.13) ба Android төхөөрөмж хэрэгтэй.

```
flutter pub get
flutter run
```

Тест, шалгалт, APK:

```
flutter test
flutter analyze
flutter build apk --release
```

## Туршилтын бүртгэл

| Роль | Утас | Нууц үг |
|---|---|---|
| Админ | `99990000` | `cargo2026` |
| Хэрэглэгч | `99112233` | `123456` |

Аппаас бүртгүүлсэн хүн үргэлж «Хэрэглэгч» ролетой.

## Хавтасны бүтэц

```
lib/
  main.dart        эхлэл: Firebase, SQLite бэлдэх
  app.dart         CargoApp, provider-ууд
  core/            router, theme, validator, үнэ, төлөвийн дүрэм, хайлт, формат
  models/          AppUser, Parcel, StatusHistory, Role, ParcelStatus
  data/
    firebase/      Firebase Auth, Firestore-той харилцах хэсэг
    local/         SQLite (users, parcels, status_history)
  provider/        AuthProvider, ParcelProvider
  screens/         хуудсууд: нэвтрэх, хэрэглэгч, админ
  widgets/         дахин ашиглах хэсгүүд: карт, жагсаалт, форм
firestore.rules    Security Rules
test/              unit, widget тест
```

## Дэлгэцийн зураг

| Нэвтрэх | Бүртгүүлэх | Миний ачаа |
| --- | --- | --- |
| <img src="screenshots/login.png" width="240"> | <img src="screenshots/register.png" width="240"> | <img src="screenshots/user_home.png" width="240"> |

| Ачаа нэмэх | Дэлгэрэнгүй, түүх | Админ: бүх ачаа |
| --- | --- | --- |
| <img src="screenshots/add_parcel.png" width="240"> | <img src="screenshots/parcel_detail.png" width="240"> | <img src="screenshots/admin_home.png" width="240"> |

## Хийж амжаагүй зүйл

- iOS хувилбар хийгээгүй.
- Нууц үг сэргээх боломжгүй.
