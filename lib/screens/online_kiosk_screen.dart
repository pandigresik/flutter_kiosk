import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/service.dart';
import '../models/queue.dart';
import '../services/api_service.dart';
import '../services/bluetooth_printer_service.dart';
import '../widgets/service_button.dart';
import '../widgets/printer_settings_dialog.dart';

class OnlineKioskScreen extends ConsumerWidget {
  final ServicesProvider servicesProvider;
  final ApiService apiService;

  const OnlineKioskScreen({
    Key? key,
    required this.servicesProvider,
    required this.apiService,
  }) : super(key: key);

  @override
  _OnlineKioskScreenState createState() => _OnlineKioskScreenState();
}

class _OnlineKioskScreenState extends ConsumerState<OnlineKioskScreen> {
  List<Service> services = [];
  bool isLoading = true;
  Queue? currentQueue;
  final BluetoothPrinterService _printerService = BluetoothPrinterService();

  @override
  void initState() {
    super.initState();
    _loadServices();
    _initializePrinter();
  }

  Future<void> _initializePrinter() async {
    try {
      final hasPermissions = await _printerService.requestPermissions();
      if (!hasPermissions) {
        _showErrorDialog('Izin Bluetooth diperlukan untuk menggunakan printer');
        return;
      }
    } catch (e) {
      print('Error initializing printer: $e');
    }
  }

  Future<void> _loadServices() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Load from API
      final loadedServices = await apiService.getServices();
      setState(() {
        services = loadedServices.where((s) => s.isActive).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showErrorDialog('Gagal memuat layanan: $e');
    }
  }

  Future<void> _createQueue(Service service) async {
    try {
      final queue = await apiService.createQueue(service.id);
      
      setState(() {
        currentQueue = queue;
      });
      _showSuccessDialog();
    } catch (e) {
      _showErrorDialog('Gagal membuat antrian: $e');
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 80,
                ),
                const SizedBox(height: 16),
                Text(
                  'Antrian Berhasil!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  currentQueue?.serviceName ?? '',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Text(
                    currentQueue?.number ?? '',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (currentQueue != null)
                  QrImageView(
                    data: 'http://localhost:8080/patient/${currentQueue!.id}',
                    version: QrVersions.auto,
                    size: 150.0,
                  ),
                const SizedBox(height: 8),
                Text(
                  'Scan QR Code untuk memantau antrian',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _printTicket,
                        icon: const Icon(Icons.print),
                        label: const Text('Cetak Tiket'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          setState(() {
                            currentQueue = null;
                          });
                        },
                        child: const Text('Selesai'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _printTicket() async {
    if (currentQueue == null) return;
    
    try {
      if (!_printerService.isConnected) {
        _showPrinterSelectionDialog();
        return;
      }
      
      await _printerService.printQueueTicket(currentQueue!);
      _showSuccessMessage('Tiket berhasil dicetak');
    } catch (e) {
      _showErrorDialog('Gagal mencetak tiket: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.cloud,
                      size: 64,
                      color: Colors.blue.shade700,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Sistem Antrian',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mode Online - Terhubung Server',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Services Grid
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : services.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Tidak ada layanan tersedia',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(16),
                            child: GridView.builder(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 1.0,
                              ),
                              itemCount: services.length,
                              itemBuilder: (context, index) {
                                final service = services[index];
                                return ServiceButton(
                                  service: service,
                                  onTap: () => _createQueue(service),
                                );
                              },
                            ),
                          ),
                        ),
              ),
              
              // Settings Button
              Positioned(
                bottom: 20,
                right: 20,
                child: FloatingActionButton(
                  mini: true,
                  onPressed: () => Navigator.of(context).pushNamed('/settings'),
                  child: const Icon(Icons.settings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}