import 'package:flutter/material.dart';
import 'package:animations/animations.dart';
import 'package:weather_app/models/astronomy.dart';
import 'package:weather_app/models/weather_alert.dart';
import 'package:weather_app/services/weather_service.dart';
import 'package:weather_app/services/forecast_service.dart';
import 'package:weather_app/services/air_quality_service.dart';
import 'package:weather_app/services/astronomy_service.dart' as astroService;
import 'package:weather_app/services/weather_alert_service.dart';
import 'package:weather_app/models/forecast.dart';
import 'package:weather_app/models/air_quality.dart';
import 'screens/area_detail_page.dart';
import 'screens/sunrise_sunset_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.blueGrey[50],
        fontFamily: 'Poppins',
      ),
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final WeatherService weatherService = WeatherService();
  final ForecastService forecastService = ForecastService();
  final AirQualityService airQualityService = AirQualityService();
  final astroService.AstronomyService astronomyService =
      astroService.AstronomyService();

  final WeatherAlertService alertService = WeatherAlertService();

  final TextEditingController _cityController = TextEditingController();

  int _selectedIndex = 0;

  // MARK: Futures Declaration
  late Future<Map<String, dynamic>> _weatherFuture;
  late Future<List<Forecast>> _hourlyForecastFuture;
  late Future<Map<String, Forecast>> _weeklyForecastFuture;
  late Future<AirQuality> _aqiFuture;
  Future<Astronomy>? _astronomyFuture;
  Future<List<WeatherAlert>>? _alertsFuture;

  @override
  void initState() {
    super.initState();
    // 🛠️ CHANGE 1: Initialize ALL late futures to prevent runtime errors
    _weatherFuture = Future.value({"weather": null, "lat": 0.0, "lon": 0.0});
    _hourlyForecastFuture = Future.value([]);
    _weeklyForecastFuture = Future.value({});
    // The AirQuality model requires concrete values in its constructor
    _aqiFuture = Future.value(AirQuality(
        aqi: 1, pm25: 0, pm10: 0, co: 0, no2: 0, o3: 0, so2: 0, no: 0, nh3: 0));

    _fetchData("Amalapuram");
  }

  void _fetchData(String city) {
    // Start the weather fetch (which includes coordinates)
    final weatherAndCoordFuture = weatherService.getWeatherAndCoordinates(city);

    // 2. Start independent futures and update _weatherFuture first
    setState(() {
      _weatherFuture = weatherAndCoordFuture;
      _hourlyForecastFuture = forecastService.getHourlyForecast(city);
      _weeklyForecastFuture = forecastService.getWeeklyForecast(city);
      // Reset dependent futures on new search
      _astronomyFuture = null;
      _alertsFuture = null;
    });

    // 3. CRITICAL FIX: Chain the coordinate-dependent calls and use a single setState
    weatherAndCoordFuture.then((data) {
      final lat = data["lat"];
      final lon = data["lon"];

      // Update ALL coordinate-dependent futures in a single setState
      setState(() {
        _aqiFuture = airQualityService.getAirQuality(lat, lon);
        _astronomyFuture = astronomyService.getAstronomy(lat, lon);
        _alertsFuture = alertService.getWeatherAlerts(lat, lon);
      });
    }).catchError((error) {
      print("Error fetching data: $error");
      // Handle error by setting dependent futures to null
      setState(() {
        _astronomyFuture = null;
        _alertsFuture = null;
      });
      // The future chain is now complete and error handled.
    });
  }

  void _onTabSelected(int index) => setState(() => _selectedIndex = index);

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🌦 Weather App"),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Colors.blueAccent,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _buildMainContent(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTabSelected,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.thermostat), label: "Weather"),
          BottomNavigationBarItem(
              icon: Icon(Icons.access_time), label: "Forecast"),
          BottomNavigationBarItem(icon: Icon(Icons.air), label: "Air Quality"),
          BottomNavigationBarItem(icon: Icon(Icons.wb_sunny), label: "Sunrise"),
        ],
      ),
    );
  }

  Widget _buildMainContent() => SingleChildScrollView(
        key: ValueKey(_selectedIndex),
        child: Column(
          children: [
            _buildSearchHeader(),
            const SizedBox(height: 10),
            _buildTabContent(),
          ],
        ),
      );

  Widget _buildSearchHeader() => Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _cityController,
          decoration: InputDecoration(
            hintText: "Enter city name",
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onSubmitted: (v) {
            if (v.isNotEmpty) _fetchData(v);
          },
        ),
      );

  Widget _buildTabContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildWeatherTab();
      case 1:
        return _buildForecastTab();
      case 2:
        return _buildAqiTab();
      case 3:
        return SunriseSunsetTab(
          astronomyFuture: _astronomyFuture,
        );
      default:
        return const Center(child: Text("Unknown tab"));
    }
  }

  Widget _buildWeatherTab() => FutureBuilder<Map<String, dynamic>>(
        future: _weatherFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator.adaptive(),
            );
          }
          if (snap.hasError) {
            return Center(
                child: Text("❌ ${snap.error}",
                    style: const TextStyle(color: Colors.red)));
          }
          if (!snap.hasData) {
            return const Center(child: Text("No weather data available."));
          }

          final data = snap.data!;
          final w = data["weather"];

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                OpenContainer(
                  closedElevation: 5,
                  closedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  closedBuilder: (context, open) => _buildWeatherCard(w),
                  openBuilder: (context, _) => AreaDetailPage(
                    weather: w,
                    // These futures are now guaranteed to be set before navigation
                    astronomyFuture: _astronomyFuture,
                    alertsFuture: _alertsFuture,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildInfoCard(
                        Icons.water_drop, "Humidity", "${w.humidity}%"),
                    _buildInfoCard(Icons.air, "Wind", "${w.windSpeed} m/s"),
                    _buildInfoCard(
                        Icons.thermostat, "Feels Like", "${w.feelsLike}°C"),
                    _buildInfoCard(Icons.location_on, "Lat",
                        data["lat"].toStringAsFixed(2)),
                    _buildInfoCard(Icons.my_location, "Lon",
                        data["lon"].toStringAsFixed(2)),
                  ],
                )
              ],
            ),
          );
        },
      );

  Widget _buildWeatherCard(dynamic w) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [Colors.blueAccent, Colors.lightBlue.shade100]),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(w.cityName,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 4),
            Text(w.description.toUpperCase(),
                style: const TextStyle(fontSize: 16, color: Colors.white70)),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Image.network('http://openweathermap.org/img/w/${w.iconCode}.png',
                  height: 70),
              Text("${w.temperature.toStringAsFixed(1)}°C",
                  style: const TextStyle(
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ]),
            const SizedBox(height: 8),
            Text("Feels like ${w.feelsLike.toStringAsFixed(1)}°C",
                style: const TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
      );

  Widget _buildForecastTab() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildSectionTitle("Hourly Forecast"),
        SizedBox(
          height: 200,
          child: FutureBuilder<List<Forecast>>(
              future: _hourlyForecastFuture,
              builder: (c, s) => !s.hasData
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: s.data!.length > 8 ? 8 : s.data!.length,
                      itemBuilder: (c, i) => _forecastCard(
                          s.data![i], "${s.data![i].date.hour}:00"))),
        ),
        _buildSectionTitle("Weekly Forecast"),
        SizedBox(
          height: 220,
          child: FutureBuilder<Map<String, Forecast>>(
              future: _weeklyForecastFuture,
              builder: (c, s) => !s.hasData
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: s.data!.keys.length,
                      itemBuilder: (c, i) {
                        final days = s.data!.keys.toList();
                        return _forecastCard(s.data![days[i]]!, days[i]);
                      })),
        ),
      ]);

  Widget _forecastCard(Forecast f, String time) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Container(
          width: 120,
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 6)
              ]),
          padding: const EdgeInsets.all(10),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(time,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Image.network('http://openweathermap.org/img/w/${f.iconCode}.png',
                height: 40),
            Text("${f.temperature.toStringAsFixed(0)}°C",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(f.description,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text("💧 ${f.humidity}%"),
            Text("🌬 ${f.windSpeed} m/s")
          ]),
        ),
      );

  Widget _buildAqiTab() => FutureBuilder<AirQuality>(
        future: _aqiFuture,
        builder: (c, s) {
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final a = s.data!;
          final color = _getAqiColor(a.aqi);
          final status = _getAqiStatus(a.aqi);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                      color: color, borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.all(24),
                  child: Column(children: [
                    const Text("Air Quality Index (AQI)",
                        style: TextStyle(color: Colors.white, fontSize: 18)),
                    Text("${a.aqi}",
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 60,
                            fontWeight: FontWeight.bold)),
                    Text(status,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 22)),
                    Text("(${_getAqiDescription(a.aqi)})",
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14))
                  ]),
                ),
                const SizedBox(height: 20),
                _buildSectionTitle("Pollutant Concentrations"),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      _buildPollutantRow("PM2.5", a.pm25),
                      _buildPollutantRow("PM10", a.pm10),
                      _buildPollutantRow("CO", a.co),
                      _buildPollutantRow("NO₂", a.no2),
                      _buildPollutantRow("O₃", a.o3),
                      _buildPollutantRow("SO₂", a.so2),
                      _buildPollutantRow("NO", a.no),
                      _buildPollutantRow("NH₃", a.nh3),
                    ]),
                  ),
                )
              ],
            ),
          );
        },
      );

  Widget _buildInfoCard(IconData i, String t, String v) => Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 3,
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Icon(i, size: 32, color: Colors.blueAccent),
            const SizedBox(height: 6),
            Text(t,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(v, style: const TextStyle(fontSize: 16))
          ]),
        ),
      );

  Widget _buildPollutantRow(String n, double v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(n, style: const TextStyle(fontSize: 16)),
          Text(v.toStringAsFixed(2),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
        ]),
      );

  Widget _buildSectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
        child: Text(t,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      );

  Color _getAqiColor(int a) => [
        Colors.green,
        Colors.lime,
        Colors.amber,
        Colors.orange,
        Colors.red
      ][a - 1];

  String _getAqiStatus(int a) =>
      ["Good 🌱", "Fair 🙂", "Moderate 😐", "Poor 😷", "Very Poor ☠️"][a - 1];

  String _getAqiDescription(int a) => [
        "Air quality is excellent.",
        "Air quality is acceptable.",
        "Sensitive people should take care.",
        "Unhealthy for sensitive groups.",
        "Very unhealthy, avoid outdoor activity."
      ][a - 1];
}
