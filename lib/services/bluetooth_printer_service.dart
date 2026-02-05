import 'package:permission_handler/permission_handler.dart';
import '../models/queue.dart';

// Mock classes to avoid dependency issues
class BluetoothDevice {
  final String name;
  final String address;

  BluetoothDevice({required this.name, required this.address});
}

class BluetoothPrinterService {
  bool _isConnected = false;
  List<BluetoothDevice> _devices = [];

  bool get isConnected => _isConnected;
  List<BluetoothDevice> get devices => _devices;

  Future<bool> requestPermissions() async {
    // Request Bluetooth permissions
    final bluetoothStatus = await Permission.bluetooth.request();
    final bluetoothScanStatus = await Permission.bluetoothScan.request();
    final bluetoothConnectStatus = await Permission.bluetoothConnect.request();
    final locationStatus = await Permission.location.request();

    return bluetoothStatus.isGranted &&
           bluetoothScanStatus.isGranted &&
           bluetoothConnectStatus.isGranted &&
           locationStatus.isGranted;
  }

  Future<List<BluetoothDevice>> scanDevices() async {
    try {
      // Simulate scanning for devices
      _devices = [
        BluetoothDevice(name: 'Mock Printer 1', address: 'AA:BB:CC:DD:EE:FF'),
        BluetoothDevice(name: 'Mock Printer 2', address: '11:22:33:44:55:66'),
      ];

      return _devices;
    } catch (e) {
      throw Exception('Error scanning devices: $e');
    }
  }

  Future<bool> connect(BluetoothDevice device) async {
    try {
      // Simulate connecting to device
      _isConnected = true;
      return _isConnected;
    } catch (e) {
      throw Exception('Gagal menghubungkan ke printer: $e');
    }
  }

  Future<void> disconnect() async {
    try {
      _isConnected = false;
    } catch (e) {
      throw Exception('Gagal memutuskan koneksi printer: $e');
    }
  }

  Future<void> printQueueTicket(Queue queue) async {
    try {
      if (!_isConnected) {
        throw Exception('Printer tidak terhubung');
      }

      // Build ticket content
      final ticketContent = _buildTicketContent(queue);

      // Simulate printing
      print(ticketContent);

    } catch (e) {
      throw Exception('Gagal mencetak tiket: $e');
    }
  }

  Future<void> printTest() async {
    try {
      if (!_isConnected) {
        throw Exception('Printer tidak terhubung');
      }

      final testContent = '''
================================
        TEST PRINTER
================================
Ini adalah tes printer
untuk memastikan printer
berfungsi dengan baik.

Tanggal: ${DateTime.now().toString().substring(0, 10)}
Waktu: ${DateTime.now().toString().substring(11, 19)}
================================
      ''';

      // Simulate printing
      print(testContent);

    } catch (e) {
      throw Exception('Gagal mencetak tes: $e');
    }
  }

  String _buildTicketContent(Queue queue) {
    final now = DateTime.now();
    final dateStr = '${now.day}-${now.month}-${now.year}';
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return '''
================================
         SISTEM ANTRIAN
================================

NOMOR ANTRIAN
${queue.number}

LAYANAN
${queue.serviceName}

${queue.counterName != null ? 'LOKET : ${queue.counterName}' : ''}

================================
Tanggal : $dateStr
Waktu   : $timeStr
================================

Silakan menunggu nomor Anda
dipanggil pada layar display.

Terima kasih atas kesabaran Anda.
================================
''';
  }
}