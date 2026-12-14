import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const Atlas());

const casa = LatLng(33.5731, -7.5898);
const rabat = LatLng(33.9716, -6.8498);
const marrakech = LatLng(31.6295, -7.9811);
// Coordonnées de la mosquée, distinctes du centre de Casablanca.
const mosque = LatLng(33.6085, -7.6326);
const ink = Color(0xff123a39);

enum Exercise {
  simple('Carte simple', 'Explorez Casablanca en déplaçant la carte.'),
  single(
    'Un marqueur',
    'Le repère reste au centre de Casablanca quand vous zoomez.',
  ),
  cities('Trois villes', 'Comparez les positions de Casa, Rabat et Marrakech.'),
  interactive('Au toucher', 'Touchez le repère de Casablanca ou de Rabat.'),
  landmark(
    'Hassan II',
    'Une bulle personnalisée indique la mosquée Hassan II.',
  );

  const Exercise(this.title, this.hint);
  final String title, hint;

  List<LatLng> get points => switch (this) {
    simple => [],
    single => [casa],
    cities => [casa, rabat, marrakech],
    interactive => [casa, rabat],
    landmark => [mosque],
  };
}

class Atlas extends StatelessWidget {
  const Atlas({super.key, this.tiles = true});
  final bool tiles;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Atlas du Maroc',
    theme: ThemeData(
      colorSchemeSeed: ink,
      scaffoldBackgroundColor: const Color(0xfffaf9f4),
    ),
    home: AtlasPage(tiles: tiles),
  );
}

class AtlasPage extends StatefulWidget {
  const AtlasPage({super.key, required this.tiles});
  final bool tiles;
  @override
  State<AtlasPage> createState() => _AtlasPageState();
}

class _AtlasPageState extends State<AtlasPage> {
  Exercise current = Exercise.simple;
  int reset = 0;

  void choose(Exercise next) {
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      current = next;
      reset++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final number = current.index + 1;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        title: const Text(
          'Atlas du Maroc',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Recentrer',
            onPressed: () => choose(current),
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  for (final item in Exercise.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Tooltip(
                          message: item.title,
                          child: ChoiceChip(
                            showCheckmark: false,
                            selectedColor: ink,
                            selected: item == current,
                            label: Center(
                              child: Text(
                                '${item.index + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: item == current ? Colors.white : ink,
                                ),
                              ),
                            ),
                            onSelected: (_) => choose(item),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: MapExercise(
                key: ValueKey(reset),
                exercise: current,
                tiles: widget.tiles,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$number / 5   ·   ${current.title}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(current.hint),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    onPressed: () => choose(Exercise.values[number % 5]),
                    tooltip: number == 5 ? 'Recommencer' : 'Suivant',
                    icon: Icon(
                      number == 5 ? Icons.replay : Icons.arrow_forward,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MapExercise extends StatelessWidget {
  const MapExercise({super.key, required this.exercise, required this.tiles});
  final Exercise exercise;
  final bool tiles;

  Marker city(BuildContext context, LatLng point, String name, Color color) {
    final withLabel = exercise == Exercise.cities;
    final active = exercise == Exercise.interactive;
    final pin = Icon(
      Icons.location_on,
      color: color,
      size: 40,
      shadows: const [Shadow(color: Colors.white, blurRadius: 4)],
    );
    return Marker(
      point: point,
      width: withLabel ? 148 : 48,
      height: withLabel ? 70 : 48,
      alignment: withLabel ? Alignment.center : Alignment.topCenter,
      child: active
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(content: Text('Ville sélectionnée · $name')),
                  );
              },
              child: Semantics(label: name, button: true, child: pin),
            )
          : withLabel
          ? Column(
              children: [
                pin,
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    child: Text(
                      name,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : pin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final points = exercise.points;
    final markers = <Marker>[
      if (points.contains(casa))
        city(
          context,
          casa,
          exercise == Exercise.cities ? 'Casa' : 'Casablanca',
          const Color(0xffc12d27),
        ),
      if (points.contains(rabat))
        city(context, rabat, 'Rabat', const Color(0xff1653b3)),
      if (points.contains(marrakech))
        city(context, marrakech, 'Marrakech', const Color(0xff087847)),
      if (exercise == Exercise.landmark)
        const Marker(
          point: mosque,
          width: 180,
          height: 62,
          alignment: Alignment.topCenter,
          child: MosquePin(),
        ),
    ];
    return FlutterMap(
      options: MapOptions(
        initialCenter: exercise == Exercise.landmark ? mosque : casa,
        initialZoom: exercise == Exercise.landmark ? 16 : 13,
        maxZoom: 19,
        initialCameraFit: points.length > 1
            ? CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(points),
                padding: const EdgeInsets.all(60),
              )
            : null,
      ),
      children: [
        if (tiles)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'ma.imrane.exercice_map_simple',
            maxNativeZoom: 19,
          ),
        if (markers.isNotEmpty) MarkerLayer(markers: markers),
        Align(
          alignment: Alignment.bottomRight,
          child: Material(
            color: Colors.white,
            child: InkWell(
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
              ),
              child: const Padding(
                padding: EdgeInsets.all(5),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(fontSize: 11, color: ink),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class MosquePin extends StatelessWidget {
  const MosquePin({super.key});
  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topCenter,
    children: [
      const Positioned(
        bottom: -11,
        child: Icon(
          Icons.arrow_drop_down,
          color: Colors.white,
          size: 52,
          shadows: [Shadow(blurRadius: 7, color: Colors.black38)],
        ),
      ),
      Container(
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [
            BoxShadow(
              blurRadius: 9,
              color: Colors.black26,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mosque, color: ink),
            SizedBox(width: 8),
            Text(
              'Hassan II',
              style: TextStyle(fontWeight: FontWeight.bold, color: ink),
            ),
          ],
        ),
      ),
    ],
  );
}
