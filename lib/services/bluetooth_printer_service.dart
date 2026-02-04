import 'package:flutter_bluetooth_printer/flutter_bluetooth_printer.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/queue.dart';

class BluetoothPrinterService {
  BluetoothPrinter? _printer;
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
      _printer = BluetoothPrinter.instance;
      
      if (_printer == null) {
        throw Exception('Bluetooth printer tidak tersedia');
      }
      
      // Check if Bluetooth is available
      final isAvailable = await _printer!.isAvailable;
      if (!isAvailable) {
        throw Exception('Bluetooth tidak tersedia di perangkat ini');
      }
      
      // Enable Bluetooth if not enabled
      final isEnabled = await _printer!.isEnabled;
      if (!isEnabled) {
        final enabled = await _printer!.enable();
        if (!enabled) {
          throw Exception('Gagal mengaktifkan Bluetooth');
        }
      }
      
      // Scan for devices
      _devices = await _printer!.getBondedDevices();
      
      return _devices;
    } catch (e) {
      throw Exception('Error scanning devices: $e');
    }
  }
  
  Future<bool> connect(BluetoothDevice device) async {
    try {
      if (_printer == null) {
        throw Exception('Bluetooth printer tidak diinisialisasi');
      }
      
      final connected = await _printer!.connect(device);
      _isConnected = connected;
      
      return connected;
    } catch (e) {
      throw Exception('Gagal menghubungkan ke printer: $e');
    }
  }
  
  Future<void> disconnect() async {
    try {
      if (_printer != null && _isConnected) {
        await _printer!.disconnect();
        _isConnected = false;
      }
    } catch (e) {
      throw Exception('Gagal memutuskan koneksi printer: $e');
    }
  }
  
  Future<void> printQueueTicket(Queue queue) async {
    try {
      if (_printer == null || !_isConnected) {
        throw Exception('Printer tidak terhubung');
      }
      
      // Build ticket content
      final ticketContent = _buildTicketContent(queue);
      
      // Print the ticket
      await _printer!.printText(ticketContent);
      
    } catch (e) {
      throw Exception('Gagal mencetak tiket: $e');
    }
  }
  
  Future<void> printTest() async {
    try {
      if (_printer == null || !_isConnected) {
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
      
      await _printer!.printText(testContent);
      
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