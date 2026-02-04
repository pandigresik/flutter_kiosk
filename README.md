# Aplikasi Kiosk Android untuk Sistem Antrian dengan Bluetooth Printer

Aplikasi Flutter untuk kiosk Android yang memungkinkan pencetakan nomor antrian menggunakan printer Bluetooth dengan mode hybrid (layanan lokal, antrian online) dan state management menggunakan Riverpod.

## Fitur

### Mode Hybrid Kiosk
- **Layanan Lokal**: Daftar layanan diambil dari database lokal SQLite untuk performa lebih cepat
- **Antrian Online**: Proses pembuatan antrian selalu dilakukan secara online ke server
- **Sinkronisasi Layanan**: Sinkronisasi data layanan dari server ke database lokal
- **Status Koneksi**: Indikator status koneksi online/offline yang jelas

### Pencetakan Tiket
- **Bluetooth Printer**: Cetak tiket antrian menggunakan printer thermal Bluetooth dengan package `flutter_bluetooth_printer: ^2.20.0`
- **QR Code**: Generate QR code untuk monitoring antrian via HP
- **UI Responsif**: Grid layout untuk pemilihan layanan yang mudah digunakan

### State Management
- **Riverpod**: State management yang modern dan reaktif
- **Database Lokal**: SQLite untuk menyimpan data layanan dan pengaturan
- **API Service**: Komunikasi dengan server backend sistem antrian

## Persyaratan Sistem

- Android 5.0 (API Level 21) atau lebih tinggi
- Bluetooth dengan dukungan printer thermal
- Koneksi internet untuk mode online
- Izin Device Admin untuk mode kiosk

## Instalasi

### 1. Clone Repository
```bash
git clone <repository-url>
cd flutter_kiosk
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Build Aplikasi
```bash
chmod +x build.sh
./build.sh
```

### 4. Install di Perangkat
```bash
flutter install --release
```

## Konfigurasi

### Server URL
Ubah URL server di `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://your-server-url:8080';
```

### Sinkronisasi Data
Dari menu settings, pilih "Sinkronisasi Data" untuk sinkronisasi data layanan dari server ke database lokal.

## Struktur Proyek

```
flutter_kiosk/
├── lib/
│   ├── main.dart                    # Entry point dengan ProviderScope
│   ├── models/                   # Model data
│   │   ├── service.dart
│   │   └── queue.dart
│   ├── services/                  # Logika bisnis
│   │   ├── api_service.dart         # Komunikasi dengan server
│   │   ├── bluetooth_printer_service.dart # Koneksi printer Bluetooth
│   │   ├── database_service.dart      # Database lokal SQLite
│   │   └── kiosk_service.dart      # Kontrol mode kiosk
│   ├── screens/                  # UI screens
│   │   ├── kiosk_screen.dart       # UI utama dengan ConsumerWidget
│   │   ├── online_kiosk_screen.dart # Mode online
│   │   ├── offline_kiosk_screen.dart # Mode offline
│   │   └── settings_screen.dart     # Pengaturan
│   ├── widgets/                  # Reusable widgets
│   │   ├── service_button.dart       # Tombol layanan
│   │   ├── printer_settings_dialog.dart # Dialog printer
│   │   └── consumer_widget.dart    # Widget base untuk Riverpod
│   └── providers/                 # State providers
│       └── service_provider.dart     # Provider untuk layanan
├── android/                     # Konfigurasi Android
│   └── app/src/main/
│       ├── AndroidManifest.xml      # Permissions dan kiosk mode
│       ├── kotlin/com/example/antrian_kiosk/
│       │   ├── MainActivity.kt      # Activity utama
│       │   └── DeviceAdminReceiver.kt # Device admin
│       └── res/xml/
│           └── device_admin.xml     # Policies device admin
├── assets/                      # Assets
│   ├── fonts/                   # Font Inter
│   ├── images/                  # Icon aplikasi
│   └── icons/                   # Icon UI
├── .github/                    # GitHub Actions workflows
│   └── workflows/
│       ├── build.yml              # Build pipeline
│       ├── ci.yml                # CI/CD pipeline
│       ├── release.yml            # Release pipeline
│       └── README.md             # Dokumentasi workflows
├── pubspec.yaml                 # Dependencies Flutter
├── build.sh                     # Build script
└── README.md                    # Dokumentasi
```

## Dependencies Utama

- `flutter_bluetooth_printer: ^2.20.0` - Koneksi printer Bluetooth
- `flutter_riverpod: ^2.4.9` - State management
- `http: ^1.1.0` - Komunikasi HTTP
- `shared_preferences: ^2.2.2` - Penyimpanan pengaturan
- `qr_flutter: ^4.1.0` - Generate QR code
- `permission_handler: ^11.0.1` - Izin Bluetooth
- `sqflite: ^2.3.0` - Database lokal
- `path_provider: ^2.1.1` - Akses file system
- `connectivity_plus: ^5.0.2` - Cek koneksi internet

## Penggunaan

1. **Nyalakan perangkat** dan buka aplikasi
2. **Sinkronisasi Awal**:
   - Jika ini adalah pertama kali menggunakan aplikasi, lakukan sinkronisasi layanan dari server
   - Tekan tombol sinkronisasi (ikon sync) untuk mengambil data layanan terbaru
3. **Pemilihan Layanan**:
   - Daftar layanan akan ditampilkan dari database lokal untuk performa lebih cepat
   - Pilih layanan yang diinginkan dari grid yang tersedia
4. **Pembuatan Antrian**:
   - Sistem akan membuat antrian secara online ke server
   - Nomor antrian akan ditampilkan dengan QR code
5. **Pencetakan Tiket**:
   - Cetak tiket menggunakan printer Bluetooth
   - Scan QR code untuk monitoring antrian via HP
6. **Pengaturan**:
   - Akses menu settings untuk mengubah URL server
   - Test koneksi dan sinkronisasi layanan dari menu settings

## Troubleshooting

### Printer tidak terhubung
- Pastikan Bluetooth aktif di perangkat
- Cek apakah printer sudah dipasangkan
- Restart aplikasi dan coba koneksi ulang

### Tidak bisa keluar dari mode kiosk
- Buka pengaturan perangkat
- Cari "Device Admin Apps"
- Nonaktifkan aplikasi sebagai Device Admin

### Server tidak terhubung
- Cek koneksi internet
- Pastikan URL server benar
- Restart aplikasi

## Build & Deployment

### Build Script
```bash
chmod +x build.sh
./build.sh
```

### GitHub Actions Workflows
- **CI Pipeline**: Testing, code analysis, dan security scanning
- **Build Pipeline**: Build APK dan App Bundle otomatis
- **Release Pipeline**: Deployment ke Google Play Store
- **Manual Deployment**: Pilihan track deployment (internal/alpha/beta/production)

### Cara Setup CI/CD
1. Add `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY` ke GitHub Secrets
2. (Opsional) Add `SLACK_WEBHOOK_URL` untuk notifikasi
3. Push ke branch main/develop untuk trigger build otomatis
4. Create release untuk deployment ke production

Lihat [`.github/workflows/README.md`](.github/workflows/README.md) untuk detail lengkap.

### Konfigurasi Android
- Target API 35 untuk memenuhi persyaratan Google Play (Agustus 2025)
- Permissions yang tepat untuk Bluetooth dan fitur lainnya
- Gradle configuration yang optimal

## Lisensi

Aplikasi ini dikembangkan untuk sistem antrian rumah sakit/klinik dengan dukungan penuh untuk mode kiosk dan pencetakan tiket Bluetooth.