# Карго

Гадаадаас ирж буй ачааг бүртгэж, явцыг нь хянах Flutter апп. Хэрэглэгч ачаагаа бүртгүүлж хянана, админ жинлэж, төлөвийг нь урагшлуулна.

## Оюутан ба тариф

- Оюутны код: `24b1num2608`
- Тариф: 2500 + 100 × 8 = **3300₮/кг**, доод үнэ 3000₮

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

## Админы туршилтын бүртгэл

| Утас | Нууц үг |
|---|---|
| `99990000` | `cargo2026` |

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

## Өгөгдөл хадгалалт

- **Firestore** үндсэн сан. Роль, эзэмшил, үнэ, төлөвийн дарааллыг Security Rules шалгана. Төлөв ба түүхийг нэг transaction-д бичнэ.
- **SQLite** утсан дээрх хуулбар. Серверээс ирсэн өгөгдлийг хадгалж, интернэтгүй үед харуулна. Гарахад цэвэрлэгдэнэ.
- Нууц үгийг Firebase Authentication hash хийж хадгална. Апп нууц үг хадгалахгүй. Утсыг дотооддоо `<утас>@cargo.app` имэйл болгож ашиглана.

## Ашигласан сангууд

| Сан | Шалтгаан |
|---|---|
| `provider`, `go_router` | Төлөв удирдлага, навигаци |
| `firebase_core`, `firebase_auth`, `cloud_firestore` | Нэвтрэлт, үндсэн сан |
| `sqflite` | Утсан дээрх хуулбар |
| `fake_cloud_firestore`, `firebase_auth_mocks`, `sqflite_common_ffi` | Зөвхөн тестэд: Firebase, утасгүйгээр ажиллуулах |

## AI хэрэгсэл

Claude Code ашигласан: модель, repository, provider, дэлгэцүүд, Security Rules, тест, README-ийн код, бичвэрийг бичихэд.

## Дэлгэцийн зураг

Нэмэгдэнэ.

## Хийж амжаагүй зүйл

- Зөвхөн Android дээр тохируулсан, iOS байхгүй.
- Нууц үг сэргээх боломжгүй.
- Интернэтгүй үед зөвхөн харах боломжтой, ачаа нэмэх, засах боломжгүй.
