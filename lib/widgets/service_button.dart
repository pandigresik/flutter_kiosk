import 'package:flutter/material.dart';
import '../models/service.dart';

class ServiceButton extends StatelessWidget {
  final Service service;
  final VoidCallback onTap;

  const ServiceButton({
    Key? key,
    required this.service,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: Colors.blue.shade100,
              width: 2,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Service Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: _getServiceIcon(),
                  ),
                ),
                const SizedBox(height: 12),
                // Service Name
                Text(
                  service.name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Service Prefix
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    service.prefix,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getServiceIcon() {
    // Use emoji icons based on service prefix or name
    final prefix = service.prefix.toLowerCase();
    final name = service.name.toLowerCase();
    
    if (prefix == 'a' || name.contains('umum')) {
      return const Icon(
        Icons.local_hospital,
        size: 32,
        color: Colors.blue,
      );
    } else if (prefix == 'b' || name.contains('kia') || name.contains('anak')) {
      return const Icon(
        Icons.child_care,
        size: 32,
        color: Colors.pink,
      );
    } else if (prefix == 'c' || name.contains('gigi')) {
      return const Icon(
        Icons.healing,
        size: 32,
        color: Colors.teal,
      );
    } else if (name.contains('laboratorium') || name.contains('lab')) {
      return const Icon(
        Icons.science,
        size: 32,
        color: Colors.purple,
      );
    } else if (name.contains('radiologi') || name.contains('rontgen')) {
      return const Icon(
        Icons.broken_image,
        size: 32,
        color: Colors.orange,
      );
    } else if (name.contains('farmasi') || name.contains('obat')) {
      return const Icon(
        Icons.medication,
        size: 32,
        color: Colors.green,
      );
    } else if (name.contains('igd') || name.contains('darurat')) {
      return const Icon(
        Icons.emergency,
        size: 32,
        color: Colors.red,
      );
    } else {
      return const Icon(
        Icons.medical_services,
        size: 32,
        color: Colors.blue,
      );
    }
  }
}