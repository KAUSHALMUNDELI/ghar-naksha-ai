import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const GharNakshaApp());
}

class GharNakshaApp extends StatelessWidget {
  const GharNakshaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ghar Naksha AI - 3D & 2D Architect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF59E0B),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ArchitectHomePage(),
    );
  }
}

class ArchitectHomePage extends StatefulWidget {
  const ArchitectHomePage({super.key});

  @override
  State<ArchitectHomePage> createState() => _ArchitectHomePageState();
}

class _ArchitectHomePageState extends State<ArchitectHomePage> {
  final TextEditingController _lengthCtrl = TextEditingController(text: '50');
  final TextEditingController _widthCtrl = TextEditingController(text: '30');

  double lengthFt = 50;
  double widthFt = 30;
  int floors = 2;
  String facing = 'East (Vastu)';
  String style = 'Modern Duplex';
  bool includeParking = true;
  bool includeVastu = true;
  int selectedFloorView = 0;
  int tabIndex = 0;

  void _generateDesign() {
    setState(() {
      lengthFt = (double.tryParse(_lengthCtrl.text) ?? 50).clamp(15, 200);
      widthFt = (double.tryParse(_widthCtrl.text) ?? 30).clamp(15, 200);
      if (selectedFloorView >= floors) selectedFloorView = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✨ ${lengthFt.toInt()}x${widthFt.toInt()} ft ($floors Manzil) $style Design Taiyar!',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: const Color(0xFFFBBF24),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  double get plotArea => lengthFt * widthFt;
  double get totalBuiltUpArea => plotArea * floors * 0.85;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Row(
          children: [
            Icon(Icons.architecture, color: Color(0xFFFBBF24)),
            SizedBox(width: 8),
            Text('Ghar Naksha AI Pro', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber),
            ),
            child: Text(
              '${plotArea.toInt()} Sq.Ft',
              style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📐 Plot Size & Manzil Chunein',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFFBBF24))),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _lengthCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Lambai (Feet)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('X', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _widthCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Chaudai (Feet)',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('🏢 Kitni Manzil (Floors):', style: TextStyle(fontSize: 13, color: Colors.white70)),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(4, (i) {
                      final f = i + 1;
                      final active = floors == f;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ChoiceChip(
                            label: Center(child: Text('$f Manzil', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                            selected: active,
                            selectedColor: const Color(0xFFF59E0B),
                            onSelected: (_) {
                              setState(() {
                                floors = f;
                                if (selectedFloorView >= floors) selectedFloorView = 0;
                              });
                            },
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: style,
                          decoration: const InputDecoration(labelText: 'Design Style', border: OutlineInputBorder(), isDense: true),
                          items: ['Modern Duplex', 'Royal Villa', 'Contemporary Glass', 'Budget Smart']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12))))
                              .toList(),
                          onChanged: (v) => setState(() => style = v!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: facing,
                          decoration: const InputDecoration(labelText: 'Disha (Facing)', border: OutlineInputBorder(), isDense: true),
                          items: ['East (Vastu)', 'North (Kuber)', 'West', 'South']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12))))
                              .toList(),
                          onChanged: (v) => setState(() => facing = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text('Car Parking', style: TextStyle(fontSize: 12)),
                          value: includeParking,
                          onChanged: (v) => setState(() => includeParking = v ?? true),
                        ),
                      ),
                      Expanded(
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: const Text('100% Vastu', style: TextStyle(fontSize: 12)),
                          value: includeVastu,
                          onChanged: (v) => setState(() => includeVastu = v ?? true),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _generateDesign,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Sundar Naksha & 3D Design Banayein', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 14),

            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('2D Naksha'), icon: Icon(Icons.grid_view)),
                ButtonSegment(value: 1, label: Text('3D Elevation'), icon: Icon(Icons.home_work)),
                ButtonSegment(value: 2, label: Text('Kharcha/Cost'), icon: Icon(Icons.currency_rupee)),
              ],
              selected: {tabIndex},
              onSelectionChanged: (s) => setState(() => tabIndex = s.first),
            ),

            const SizedBox(height: 12),

            if (tabIndex == 0) _build2DFloorPlanCard(),
            if (tabIndex == 1) _build3DElevationCard(),
            if (tabIndex == 2) _buildCostEstimateCard(),
          ],
        ),
      ),
    );
  }

  Widget _build2DFloorPlanCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '2D Blueprint (${lengthFt.toInt()}x${widthFt.toInt()} ft)',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF38BDF8)),
              ),
              Text(facing, style: const TextStyle(fontSize: 12, color: Colors.amber)),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(floors, (idx) {
                final label = idx == 0 ? 'Ground Floor' : 'Floor ${idx + 1}';
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(label, style: const TextStyle(fontSize: 12)),
                    selected: selectedFloorView == idx,
                    onSelected: (_) => setState(() => selectedFloorView = idx),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 330,
            width: double.infinity,
            child: CustomPaint(
              painter: FloorPlan2DPainter(
                lengthFt: lengthFt,
                widthFt: widthFt,
                floorIndex: selectedFloorView,
                includeParking: includeParking,
                includeVastu: includeVastu,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            selectedFloorView == 0
                ? 'Ground: Living Hall + Modular Kitchen (SE Vastu) + Master Bedroom + ${includeParking ? "Car Porch" : "Front Lawn"}'
                : 'Floor ${selectedFloorView + 1}: 2 Luxury Bedrooms + Family Lounge + Attached Baths + Front Balcony',
            style: const TextStyle(fontSize: 12, color: Colors.white70),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }

  Widget _build3DElevationCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Text(
            '3D Front Elevation — $floors Manzil ($style)',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFBBF24)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 340,
            width: double.infinity,
            child: CustomPaint(
              painter: House3DElevationPainter(
                floors: floors,
                style: style,
                lengthFt: lengthFt,
                widthFt: widthFt,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Features: Glass Balcony Railings, Wooden Louvers, Warm LED Facade Lighting & Terrace Pergola',
            style: TextStyle(fontSize: 12, color: Colors.white70),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }

  Widget _buildCostEstimateCard() {
    final area = totalBuiltUpArea;
    final ratePerSqFt = style == 'Royal Villa' ? 2100 : (style == 'Contemporary Glass' ? 1950 : 1650);
    final totalCostLakhs = (area * ratePerSqFt) / 100000;
    final cementBags = (area * 0.42).round();
    final steelKg = (area * 3.8).round();
    final bricks = (area * 18).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💰 Construction Cost & Material Estimate',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF34D399))),
          const SizedBox(height: 12),
          _statRow('Plot Area', '${plotArea.toInt()} Sq.Ft'),
          _statRow('Total Built-Up ($floors Manzil)', '${area.toInt()} Sq.Ft'),
          _statRow('Construction Rate ($style)', '₹$ratePerSqFt / Sq.Ft'),
          const Divider(color: Colors.white24),
          _statRow('Anumanit Kul Kharcha', '₹${totalCostLakhs.toStringAsFixed(2)} Lakh', highlight: true),
          const SizedBox(height: 12),
          const Text('🧱 Lagbhag Material Requirement:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
          const SizedBox(height: 6),
          _statRow('Cement', '$cementBags Bags'),
          _statRow('Sariya (Steel)', '$steelKg Kg'),
          _statRow('Eent (Bricks / Blocks)', '$bricks Units'),
        ],
      ),
    );
  }

  Widget _statRow(String label, String val, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text(
            val,
            style: TextStyle(
              color: highlight ? const Color(0xFFFBBF24) : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: highlight ? 17 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class FloorPlan2DPainter extends CustomPainter {
  final double lengthFt;
  final double widthFt;
  final int floorIndex;
  final bool includeParking;
  final bool includeVastu;

  FloorPlan2DPainter({
    required this.lengthFt,
    required this.widthFt,
    required this.floorIndex,
    required this.includeParking,
    required this.includeVastu,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFF0B132B);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), bgPaint);

    final gridPaint = Paint()
      ..color = const Color(0xFF1D3557).withOpacity(0.5)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const pad = 26.0;
    final plotRect = Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2);

    final wallPaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRect(plotRect, wallPaint);

    final w = plotRect.width;
    final h = plotRect.height;
    final x0 = plotRect.left;
    final y0 = plotRect.top;

    final bed1 = Rect.fromLTWH(x0, y0, w * 0.52, h * 0.36);
    final bath1 = Rect.fromLTWH(x0 + w * 0.52, y0, w * 0.18, h * 0.36);
    final bed2 = Rect.fromLTWH(x0 + w * 0.70, y0, w * 0.30, h * 0.36);

    final hall = Rect.fromLTWH(x0, y0 + h * 0.36, w * 0.62, h * 0.36);
    final kitchen = Rect.fromLTWH(x0 + w * 0.62, y0 + h * 0.36, w * 0.38, h * 0.36);

    final bottomLeft = Rect.fromLTWH(x0, y0 + h * 0.72, w * 0.50, h * 0.28);
    final bottomRight = Rect.fromLTWH(x0 + w * 0.50, y0 + h * 0.72, w * 0.50, h * 0.28);

    _drawRoom(canvas, bed1, 'MASTER BED\n${(lengthFt * 0.36).round()}x${(widthFt * 0.52).round()} ft', const Color(0xFF1E3A8A));
    _drawRoom(canvas, bath1, 'BATH', const Color(0xFF0F766E));
    _drawRoom(canvas, bed2, floorIndex == 0 ? 'GUEST ROOM' : 'KIDS ROOM', const Color(0xFF312E81));
    _drawRoom(canvas, hall, floorIndex == 0 ? 'LIVING & DINING HALL' : 'FAMILY LOUNGE', const Color(0xFF1E293B));
    _drawRoom(
      canvas,
      kitchen,
      floorIndex == 0 ? (includeVastu ? 'KITCHEN (SE)\nVASTU OK' : 'MODULAR KITCHEN') : 'STUDY / PUJA',
      const Color(0xFF7C2D12),
    );
    _drawRoom(
      canvas,
      bottomLeft,
      floorIndex == 0 ? (includeParking ? 'CAR PARKING\nPORCH' : 'SIT-OUT LAWN') : 'OPEN BALCONY',
      const Color(0xFF064E3B),
    );
    _drawRoom(canvas, bottomRight, floorIndex == 0 ? 'MAIN ENTRY & STAIRS' : 'TERRACE GARDEN', const Color(0xFF3F3F46));

    _drawLabel(canvas, '${widthFt.toInt()} FT', Offset(size.width / 2, 12), Colors.amber);
    _drawLabel(canvas, '${lengthFt.toInt()} FT', Offset(14, size.height / 2), Colors.amber);
  }

  void _drawRoom(Canvas canvas, Rect r, String title, Color fill) {
    canvas.drawRect(r, Paint()..color = fill.withOpacity(0.55));
    canvas.drawRect(
      r,
      Paint()
        ..color = const Color(0xFF7DD3FC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _drawLabel(canvas, title, r.center, Colors.white);
  }

  void _drawLabel(Canvas canvas, String text, Offset center, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 130);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant FloorPlan2DPainter oldDelegate) => true;
}

class House3DElevationPainter extends CustomPainter {
  final int floors;
  final String style;
  final double lengthFt;
  final double widthFt;

  House3DElevationPainter({
    required this.floors,
    required this.style,
    required this.lengthFt,
    required this.widthFt,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF38BDF8)],
      ).createShader(Offset.zero & size);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), sky);

    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 32, size.width, 32),
      Paint()..color = const Color(0xFF1E293B),
    );

    final bWidth = min(size.width * 0.72, 260.0);
    final floorH = min(56.0, (size.height - 95) / max(floors, 1));
    final startX = (size.width - bWidth) / 2;
    final groundY = size.height - 32;

    for (int f = 0; f < floors; f++) {
      final topY = groundY - (f + 1) * floorH;
      final rect = Rect.fromLTWH(startX, topY, bWidth, floorH);

      canvas.drawRect(
        rect,
        Paint()..color = f % 2 == 0 ? const Color(0xFFF8FAFC) : const Color(0xFFE2E8F0),
      );

      final sidePath = Path()
        ..moveTo(startX + bWidth, topY)
        ..lineTo(startX + bWidth + 24, topY - 12)
        ..lineTo(startX + bWidth + 24, topY + floorH - 12)
        ..lineTo(startX + bWidth, topY + floorH)
        ..close();
      canvas.drawPath(sidePath, Paint()..color = const Color(0xFF94A3B8));

      canvas.drawRect(
        Rect.fromLTWH(startX + 10, topY + 6, 36, floorH - 10),
        Paint()..color = const Color(0xFF92400E),
      );

      if (f == 0) {
        canvas.drawRect(
          Rect.fromLTWH(startX + bWidth - 68, topY + 12, 54, floorH - 12),
          Paint()..color = const Color(0xFF334155),
        );
      } else {
        canvas.drawRect(
          Rect.fromLTWH(startX + 54, topY + floorH * 0.48, bWidth - 66, floorH * 0.45),
          Paint()..color = const Color(0xFF0284C7).withOpacity(0.65),
        );
        canvas.drawLine(
          Offset(startX - 4, topY + floorH),
          Offset(startX + bWidth + 4, topY + floorH),
          Paint()
            ..color = const Color(0xFFFBBF24)
            ..strokeWidth = 3,
        );
      }

      canvas.drawRect(
        Rect.fromLTWH(startX - 4, topY, bWidth + 8, 5),
        Paint()..color = const Color(0xFF1E293B),
      );
    }

    final roofY = groundY - floors * floorH;
    canvas.drawRect(
      Rect.fromLTWH(startX + 16, roofY - 14, bWidth - 32, 14),
      Paint()..color = const Color(0xFF78350F),
    );
  }

  @override
  bool shouldRepaint(covariant House3DElevationPainter oldDelegate) => true;
}
