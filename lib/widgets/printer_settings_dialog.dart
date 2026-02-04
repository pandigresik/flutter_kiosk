import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_printer/flutter_bluetooth_printer.dart';
import '../services/bluetooth_printer_service.dart';

class PrinterSettingsDialog extends StatefulWidget {
  final BluetoothPrinterService printerService;
  final VoidCallback onPrinterConnected;

  const PrinterSettingsDialog({
    Key? key,
    required this.printerService,
    required this.onPrinterConnected,
  }) : super(key: key);

  @override
  _PrinterSettingsDialogState createState() => _PrinterSettingsDialogState();
}

class _PrinterSettingsDialogState extends State<PrinterSettingsDialog> {
  bool isScanning = false;
  List<BluetoothDevice> devices = [];
  BluetoothDevice? selectedDevice;
  bool isConnecting = false;

  @override
  void initState() {
    super.initState();
    _scanDevices();
  }

  Future<void> _scanDevices() async {
    setState(() {
      isScanning = true;
    });

    try {
      final scannedDevices = await widget.printerService.scanDevices();
      setState(() {
        devices = scannedDevices;
        isScanning = false;
      });
    } catch (e) {
      setState(() {
        isScanning = false;
      });
      _showError('Gagal memindai perangkat: $e');
    }
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    setState(() {
      isConnecting = true;
      selectedDevice = device;
    });

    try {
      final connected = await widget.printerService.connect(device);
      if (connected) {
        widget.onPrinterConnected();
        Navigator.of(context).pop();
      } else {
        _showError('Gagal menghubungkan ke printer');
      }
    } catch (e) {
      _showError('Gagal menghubungkan: $e');
    } finally {
      setState(() {
        isConnecting = false;
      });
    }
  }

  Future<void> _testPrinter() async {
    if (!widget.printerService.isConnected) {
      _showError('Printer tidak terhubung');
      return;
    }

    try {
      await widget.printerService.printTest();
      _showSuccess('Test printer berhasil');
    } catch (e) {
      _showError('Test printer gagal: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.print,
                  color: Colors.blue,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Pengaturan Printer Bluetooth',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Connection Status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.printerService.isConnected 
                    ? Colors.green.shade50 
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: widget.printerService.isConnected 
                      ? Colors.green.shade200 
                      : Colors.orange.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    widget.printerService.isConnected 
                        ? Icons.bluetooth_connected 
                        : Icons.bluetooth_disabled,
                    color: widget.printerService.isConnected 
                        ? Colors.green 
                        : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.printerService.isConnected 
                        ? 'Printer Terhubung' 
                        : 'Printer Tidak Terhubung',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: widget.printerService.isConnected 
                          ? Colors.green 
                          : Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Device List
            Text(
              'Perangkat Tersedia',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            if (isScanning)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Memindai perangkat...'),
                    ],
                  ),
                ),
              )
            else if (devices.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.bluetooth_disabled,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Tidak ada perangkat ditemukan',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...devices.map((device) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _connectToDevice(device),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey.shade300,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bluetooth,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  device.name ?? 'Perangkat Tidak Diketahui',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (device.address != null)
                                  Text(
                                    device.address!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (isConnecting && selectedDevice == device)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              )),
            
            const SizedBox(height: 20),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _scanDevices,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.printerService.isConnected ? _testPrinter : null,
                    icon: const Icon(Icons.print),
                    label: const Text('Test'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}