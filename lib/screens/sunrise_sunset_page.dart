import 'package:flutter/material.dart';
import '../models/astronomy.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart'; // For subtle animations (optional)

class SunriseSunsetTab extends StatelessWidget {
  final Future<Astronomy>? astronomyFuture;

  const SunriseSunsetTab({super.key, this.astronomyFuture});

  String _formatTime(DateTime? time) {
    if (time == null) return "--";
    return DateFormat.jm().format(time.toLocal());
  }

  Widget _buildCard({
    required String label,
    required String asset,
    required DateTime? time,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(2, 4),
          )
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
              child: Lottie.asset(asset, repeat: true)), // cool small animation
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(time),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (astronomyFuture == null) {
      return const Center(child: Text("No astronomy data"));
    }

    return FutureBuilder<Astronomy>(
      future: astronomyFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snap.hasData) {
          return const Center(child: Text("No data available"));
        }

        final a = snap.data!;
        final size = MediaQuery.of(context).size;

        return Container(
          width: size.width,
          height: size.height,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/sky_background.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 60),
              const Text(
                "Astronomy Overview",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GridView.count(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    _buildCard(
                      label: "Sunrise",
                      asset: "assets/lottie/sunrise.json",
                      time: a.sunrise,
                    ),
                    _buildCard(
                      label: "Sunset",
                      asset: "assets/lottie/sunset.json",
                      time: a.sunset,
                    ),
                    _buildCard(
                      label: "Moonrise",
                      asset: "assets/lottie/moonrise.json",
                      time: a.moonrise,
                    ),
                    _buildCard(
                      label: "Moonset",
                      asset: "assets/lottie/moonset.json",
                      time: a.moonset,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
