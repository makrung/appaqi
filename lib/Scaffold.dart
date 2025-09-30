import 'package:flutter/material.dart';
import 'aqi_service.dart';

class SWidget extends StatefulWidget {
  const SWidget({super.key});

  @override
  State<SWidget> createState() => _SWidgetState();
}

class _SWidgetState extends State<SWidget> {
  final _service = AqiService();
  late Future<Map<String, dynamic>> _future; 

  static const _token = '062fe3fe3e3c5bd29674a60b77283e7a6641704d';

  @override
  void initState() {
    super.initState();
    _future = _service.fetchHere(_token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Air Quality'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _future = _service.fetchHere(_token);
              });
            },
          )
        ],
      ),
      body: Center(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            if (snap.hasError) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Error: ${snap.error}', textAlign: TextAlign.center),
              );
            }
            final data = snap.data!;
            final aqi = data['aqi'];
            final city = (data['city']?['name'] ?? 'Unknown').toString();
            final dom = (data['dominentpol'] ?? '-').toString();
            final iaqi = data['iaqi'] ?? {};
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(city, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _AqiBadge(aqi: aqi is num ? aqi.toInt() : int.tryParse(aqi.toString()) ?? 0, iaqi: iaqi),
                const SizedBox(height: 8),
                Text('Dominentpol : $dom'),
                
              ],

            );
          },
        ),
      ),
    );
  }
}

class _AqiBadge extends StatelessWidget {
  const _AqiBadge({required this.aqi, required this.iaqi});
  final int aqi;
  final Map<String, dynamic> iaqi;

  Color _colorFor(int v) {
    if (v <= 50) return Colors.green;
    if (v <= 100) return Colors.yellow.shade700;
    if (v <= 150) return Colors.orange;
    if (v <= 200) return Colors.red;
    if (v <= 300) return Colors.purple;
    return const Color(0xFF3f0012);
  }

  String _labelFor(int v) {
    if (v <= 50) return 'Good';
    if (v <= 100) return 'Moderate';
    if (v <= 150) return 'Unhealthy for SG';
    if (v <= 200) return 'Unhealthy';
    if (v <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  String _getParameterName(String key) {
    switch (key) {
      case 'co': return 'CO (Carbon Monoxide)';
      case 'h': return 'Humidity (%)';
      case 'no2': return 'NO₂ (Nitrogen Dioxide)';
      case 'o3': return 'O₃ (Ozone)';
      case 'p': return 'Pressure (hPa)';
      case 'pm10': return 'PM10';
      case 'pm25': return 'PM2.5';
      case 'so2': return 'SO₂ (Sulfur Dioxide)';
      case 't': return 'Temperature (°C)';
      case 'w': return 'Wind Speed (m/s)';
      default: return key.toUpperCase();
    }
  }

  @override
Widget build(BuildContext context) {
  final color = _colorFor(aqi);
  return Column(  
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          children: [
            Text('$aqi', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(_labelFor(aqi), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color)),
          ],
        ),
      ),
      const SizedBox(height: 16), 
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Air Quality Details', 
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...iaqi.entries.map((entry) {
              final key = entry.key;
              final value = entry.value;
              final displayValue = value is Map ? value['v']?.toString() ?? '-' : value.toString();
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_getParameterName(key), 
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color)),
                    Text(displayValue, 
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
        
      ),
    ],
  );
}
}
