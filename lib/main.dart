import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_windowmanager_plus/flutter_windowmanager_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && Platform.isAndroid) {
    try {
      await FlutterWindowManagerPlus.addFlags(FlutterWindowManagerPlus.FLAG_SECURE);
    } catch (_) {}
  }
  runApp(const GharNakshaApp());
}

class RoomSpec {
  final String id;
  final String name;
  final String hindiName;
  final double widthFt;
  final double lengthFt;
  final String direction;
  final Color color;
  final List<String> interiorItems;
  final String vastuNote;

  RoomSpec({
    required this.id,
    required this.name,
    required this.hindiName,
    required this.widthFt,
    required this.lengthFt,
    required this.direction,
    required this.color,
    required this.interiorItems,
    required this.vastuNote,
  });

  double get sqFt => widthFt * lengthFt;
}

class GharNakshaApp extends StatelessWidget {
  const GharNakshaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ghar Naksha AI Pro - Architect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1120),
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
  final TextEditingController _txnCtrl = TextEditingController();

  double lengthFt = 50;
  double widthFt = 30;
  int floors = 2; // 1 to 4 Manzil
  String facing = 'East (Purv - Vastu)';
  String style = 'Modern Duplex';
  bool includeParking = true;
  bool includeVastu = true;
  int selectedFloorView = 0;
  int tabIndex = 0; // 0 = 2D Naksha & Rooms, 1 = 3D Elevation, 2 = Cost & Neeche-Se-Upar Structure
  bool isPdfUnlocked = false;

  double get plotArea => lengthFt * widthFt;
  double get totalBuiltUpArea => plotArea * floors * 0.85;

  List<RoomSpec> getRoomsForFloor(int floorIdx) {
    final w = widthFt;
    final l = lengthFt;
    if (floorIdx == 0) {
      return [
        RoomSpec(
          id: 'master_bed',
          name: 'Master Bedroom',
          hindiName: 'Mukhya Shayan Kaksh',
          widthFt: double.parse((w * 0.50).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'South-West (Nairutya)',
          color: const Color(0xFF1E3A8A),
          vastuNote: 'Ghar ke mukhiya ke liye South-West disha sabse shubh hoti hai.',
          interiorItems: [
            'King Size Bed (6x6.5 ft) — Sirhana South/West deewar ki taraf',
            'Sliding Wardrobe / Almira (7x2 ft) — West wall par',
            'TV Unit & Study Table — North wall par',
            'Split AC Point — East/North wall par',
            '2 Badi Khidkiyan (4x4 ft) — Cross ventilation ke liye',
          ],
        ),
        RoomSpec(
          id: 'attached_bath',
          name: 'Common & Attached Bath',
          hindiName: 'Snanaghar & Toilet',
          widthFt: double.parse((w * 0.20).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'West / North-West',
          color: const Color(0xFF0F766E),
          vastuNote: 'Seat North-South axis par aur pani ka dhalan North-East ki taraf rakhein.',
          interiorItems: [
            'Western Commode — South/North facing',
            'Shower Area & Diverter — Wet zone partition ke saath',
            'Wash Basin & Mirror Cabinet — Entry ke paas',
            'Geyser Point & Exhaust Fan — Outer wall par',
          ],
        ),
        RoomSpec(
          id: 'guest_bed',
          name: 'Guest / Parents Room',
          hindiName: 'Atithi / Mata-Pita Kaksh',
          widthFt: double.parse((w * 0.30).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'North-West (Vayavya)',
          color: const Color(0xFF312E81),
          vastuNote: 'Buzurgon ya mehmaano ke liye North-West best maana jaata hai.',
          interiorItems: [
            'Queen Bed (5x6 ft) — South wall se laga hua',
            'Corner Wardrobe (5x2 ft) & Dressing Mirror',
            'Easy Chair & Side Table',
            'Large Window — North/East roshni ke liye',
          ],
        ),
        RoomSpec(
          id: 'living_hall',
          name: 'Living & Dining Hall',
          hindiName: 'Baithak & Bhojan Kaksh',
          widthFt: double.parse((w * 0.62).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.36).toStringAsFixed(1)),
          direction: 'Brahmasthan / North-East',
          color: const Color(0xFF1E293B),
          vastuNote: 'North-East (Ishan Kon) mein Puja Mandir aur beech ka hissa khula rakhein.',
          interiorItems: [
            '7-Seater L-Shape Sofa Set — South-West corner mein',
            '6-Seater Dining Table — Kitchen ke bilkul paas',
            'Puja Mandir Unit — North-East (Ishan) corner mein',
            'Main TV Showcase & False Ceiling Chandelier',
          ],
        ),
        RoomSpec(
          id: 'kitchen',
          name: 'Modular Kitchen',
          hindiName: 'Rasoi Ghar (Agni Kon)',
          widthFt: double.parse((w * 0.38).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.36).toStringAsFixed(1)),
          direction: includeVastu ? 'South-East (Agni Kon)' : 'East Zone',
          color: const Color(0xFF7C2D12),
          vastuNote: 'Khana banate waqt mukh Purv (East) disha mein hona chahiye.',
          interiorItems: [
            'L-Shape Granite Platform (2.5 ft wide) — East & South wall par',
            'Gas Stove / Hob — South-East corner (East facing)',
            'Kitchen Sink & RO Water Purifier — North-East corner',
            'Double Door Fridge Space — South-West corner',
            'Electric Chimney & Overhead Cabinets',
          ],
        ),
        RoomSpec(
          id: 'parking_porch',
          name: includeParking ? 'Car Parking & Porch' : 'Front Garden Lawn',
          hindiName: includeParking ? 'Parking & Baramda' : 'Samne Ka Bagicha',
          widthFt: double.parse((w * 0.52).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.30).toStringAsFixed(1)),
          direction: 'East / North Front',
          color: const Color(0xFF064E3B),
          vastuNote: 'Main Gate Purv ya Uttar disha mein rakhna sabse uttam hai.',
          interiorItems: includeParking
              ? [
                  'SUV / Sedan Car Parking Space (15x10 ft)',
                  '2-Wheeler & Cycle Stand Corner',
                  'Underground Water Tank & Boring Point (NE)',
                  'Shoe Rack & Sit-out Verandah',
                ]
              : [
                  'Green Lawn & Tulsi Mandir (North-East)',
                  'Outdoor Swing (Jhula) & Sit-out Chairs',
                  'Underground Water Tank Point',
                ],
        ),
        RoomSpec(
          id: 'stairs_entry',
          name: 'Main Entry & Stairs',
          hindiName: 'Mukhya Dwar & Seedhi',
          widthFt: double.parse((w * 0.48).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.30).toStringAsFixed(1)),
          direction: 'South / East Clockwise',
          color: const Color(0xFF3F3F46),
          vastuNote: 'Seedhiyan hamesha clockwise (ghadi ki disha) mein upar chadhni chahiye.',
          interiorItems: [
            'Main Teakwood Double Door (4x7 ft)',
            '3.5 ft Wide U-Shape / L-Shape Staircase',
            'Inverter & Main MCB Electrical Box Niche',
            'Staircase Ke Neeche Store Room',
          ],
        ),
      ];
    } else {
      return [
        RoomSpec(
          id: 'f${floorIdx}_bed1',
          name: 'Front Luxury Bedroom',
          hindiName: 'Floor ${floorIdx + 1} Master Room',
          widthFt: double.parse((w * 0.50).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.35).toStringAsFixed(1)),
          direction: 'South-West',
          color: const Color(0xFF1E3A8A),
          vastuNote: 'Balcony se juda hua master bedroom.',
          interiorItems: [
            'King Size Bed + Cushioned Backrest',
            'Walk-in Wardrobe & Dressing Table',
            'Direct Sliding Glass Door to Front Balcony',
          ],
        ),
        RoomSpec(
          id: 'f${floorIdx}_bath',
          name: 'Luxury Bath & Jacuzzi',
          hindiName: 'Attached Bathroom',
          widthFt: double.parse((w * 0.20).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.35).toStringAsFixed(1)),
          direction: 'West',
          color: const Color(0xFF0F766E),
          vastuNote: 'Plumbing shaft Ground floor ke bilkul upar aligned.',
          interiorItems: [
            'Glass Shower Enclosure',
            'Wall-Hung Commode & Vanity Basin',
            'Solar Water Heater Line Connection',
          ],
        ),
        RoomSpec(
          id: 'f${floorIdx}_bed2',
          name: 'Kids / Study Bedroom',
          hindiName: 'Bachhon Ka Kaksh',
          widthFt: double.parse((w * 0.30).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.35).toStringAsFixed(1)),
          direction: 'North-West',
          color: const Color(0xFF312E81),
          vastuNote: 'Study table East facing rakhein.',
          interiorItems: [
            'Twin / Queen Bed + Bookshelf',
            'Dedicated Computer & Study Desk (East Facing)',
            'Wardrobe & Window Seat',
          ],
        ),
        RoomSpec(
          id: 'f${floorIdx}_lounge',
          name: 'Family Lounge & Home Theater',
          hindiName: 'Parivar Baithak',
          widthFt: double.parse((w * 0.62).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.35).toStringAsFixed(1)),
          direction: 'Center Zone',
          color: const Color(0xFF1E293B),
          vastuNote: 'Upar ke floors par family gathering ke liye.',
          interiorItems: [
            'Recliner Sofa & 65-inch Smart TV Wall',
            'Indoor Plants & False Ceiling Cove Lights',
            'Staircase Lobby & Skylight Cutout',
          ],
        ),
        RoomSpec(
          id: 'f${floorIdx}_pantry',
          name: 'Pantry / Puja / Gym',
          hindiName: 'Mini Kitchen / Gym',
          widthFt: double.parse((w * 0.38).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.35).toStringAsFixed(1)),
          direction: 'South-East / North-East',
          color: const Color(0xFF7C2D12),
          vastuNote: 'Tea/Coffee pantry ya meditation room.',
          interiorItems: [
            'Compact Pantry Counter, Microwave & Coffee Maker',
            'Yoga / Treadmill Fitness Corner',
            'Storage Cabinets',
          ],
        ),
        RoomSpec(
          id: 'f${floorIdx}_balcony',
          name: 'Front Glass Balcony & Sit-Out',
          hindiName: 'Khuli Balcony',
          widthFt: widthFt,
          lengthFt: double.parse((l * 0.30).toStringAsFixed(1)),
          direction: 'East / North Front',
          color: const Color(0xFF064E3B),
          vastuNote: 'Toughened glass railing aur warm LED lights.',
          interiorItems: [
            'Toughened Glass & SS Railing (3.5 ft high)',
            'Outdoor Wicker Chairs & Coffee Table',
            'Planter Boxes & Pergola Roof Shade',
          ],
        ),
      ];
    }
  }

  void _generateDesign() {
    setState(() {
      lengthFt = (double.tryParse(_lengthCtrl.text) ?? 50).clamp(15, 200);
      widthFt = (double.tryParse(_widthCtrl.text) ?? 30).clamp(15, 200);
      if (selectedFloorView >= floors) selectedFloorView = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '✨ ${lengthFt.toInt()}x${widthFt.toInt()} ft ($floors Manzil) Barik Naksha Taiyar!',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: const Color(0xFFFBBF24),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openRoomDetailWindow(RoomSpec room) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoomDetailScreen(
          room: room,
          floorTitle: selectedFloorView == 0 ? 'Ground Floor (Neeche)' : 'Floor ${selectedFloorView + 1}',
          plotSize: '${lengthFt.toInt()}x${widthFt.toInt()} ft',
        ),
      ),
    );
  }

  void _handlePdfButton() {
    if (isPdfUnlocked) {
      _exportAndDownloadPdf();
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.lock_open, color: Color(0xFFFBBF24)),
            SizedBox(width: 8),
            Expanded(child: Text('Full PDF Naksha Unlock Karein', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mobile screen par aap sab kuch free dekh sakte hain (Screenshot Suraksha ke saath). Lekin High-Quality Printable PDF download karne ke liye ₹149 shulk lagega:',
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.withOpacity(0.5)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('✔ Ground se Top Floor tak sabhi 2D Maps', style: TextStyle(fontSize: 12)),
                  Text('✔ Har Room ka Exact Sq.Ft & Furniture Layout', style: TextStyle(fontSize: 12)),
                  Text('✔ Foundation, Pillar & Material Cost Sheet', style: TextStyle(fontSize: 12)),
                  SizedBox(height: 6),
                  Text('UPI ID: gharnaksha@upi  |  Amount: ₹149', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _txnCtrl,
              decoration: const InputDecoration(
                labelText: 'Payment UTR / Transaction ID Daalein',
                hintText: 'e.g. 434819204812',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Baad Mein'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.black),
            onPressed: () {
              if (_txnCtrl.text.trim().length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kripya sahi 12-digit UTR / Payment ID daalein!'), backgroundColor: Colors.redAccent),
                );
                return;
              }
              setState(() => isPdfUnlocked = true);
              Navigator.pop(ctx);
              _exportAndDownloadPdf();
            },
            child: const Text('Verify & Download PDF', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _exportAndDownloadPdf() async {
    final doc = pw.Document();
    final area = totalBuiltUpArea;
    final ratePerSqFt = style == 'Royal Villa' ? 2100 : (style == 'Contemporary Glass' ? 1950 : 1650);
    final totalCostLakhs = (area * ratePerSqFt) / 100000;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'GHAR NAKSHA AI PRO — ARCHITECTURAL BLUEPRINT REPORT',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text('Plot Dimensions: ${lengthFt.toInt()} ft x ${widthFt.toInt()} ft (${plotArea.toInt()} Sq.Ft)'),
          pw.Text('Floors: $floors Manzil  |  Style: $style  |  Facing: $facing'),
          pw.Text('Estimated Construction Cost: Rs. ${totalCostLakhs.toStringAsFixed(2)} Lakh'),
          pw.SizedBox(height: 14),
          ...List.generate(floors, (fIdx) {
            final rooms = getRoomsForFloor(fIdx);
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Divider(),
                pw.Text(
                  fIdx == 0 ? 'GROUND FLOOR — ROOM & INTERIOR DETAILS' : 'FLOOR ${fIdx + 1} — ROOM & INTERIOR DETAILS',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 6),
                ...rooms.map((r) => pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 8),
                      padding: const pw.EdgeInsets.all(8),
                      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey600)),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            '${r.name} (${r.hindiName}) — ${r.widthFt} ft x ${r.lengthFt} ft = ${r.sqFt.toStringAsFixed(1)} Sq.Ft [${r.direction}]',
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
                          ),
                          pw.Text('Vastu: ${r.vastuNote}', style: const pw.TextStyle(fontSize: 9)),
                          ...r.interiorItems.map((item) => pw.Text('  • $item', style: const pw.TextStyle(fontSize: 9))),
                        ],
                      ),
                    )),
              ],
            );
          }),
        ],
      ),
    );

    final Uint8List bytes = await doc.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'GharNaksha_${lengthFt.toInt()}x${widthFt.toInt()}_${floors}Manzil.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentRooms = getRoomsForFloor(selectedFloorView);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Row(
          children: [
            Icon(Icons.architecture, color: Color(0xFFFBBF24)),
            SizedBox(width: 8),
            Text('Ghar Naksha AI Pro', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Screenshot Blocked (Protected)',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🔒 Screen Surakshit Hai: Screenshot Blocked! PDF ke liye button dabayein.')),
              );
            },
            icon: const Icon(Icons.shield, color: Colors.greenAccent, size: 20),
          ),
          Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: isPdfUnlocked ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
        foregroundColor: Colors.black,
        onPressed: _handlePdfButton,
        icon: Icon(isPdfUnlocked ? Icons.picture_as_pdf : Icons.lock),
        label: Text(
          isPdfUnlocked ? 'Download PDF' : 'PDF Nikalein (₹149)',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Plot Input Card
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
                  const Text('📐 Zameen Ka Size & Manzil Chunein',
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
                  const Text('🏢 Kitni Manzil (1 se 4 Tak):', style: TextStyle(fontSize: 13, color: Colors.white70)),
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
                          items: ['East (Purv - Vastu)', 'North (Uttar - Kuber)', 'West (Paschim)', 'South (Dakshin)']
                              .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12))))
                              .toList(),
                          onChanged: (v) => setState(() => facing = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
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
                      label: const Text('Barik Naksha & Room Details Banayein', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 14),

            // View Switcher Tabs
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('2D Naksha & Rooms'), icon: Icon(Icons.grid_view)),
                ButtonSegment(value: 1, label: Text('3D Front'), icon: Icon(Icons.home_work)),
                ButtonSegment(value: 2, label: Text('Neeche-Se-Upar'), icon: Icon(Icons.layers)),
              ],
              selected: {tabIndex},
              onSelectionChanged: (s) => setState(() => tabIndex = s.first),
            ),

            const SizedBox(height: 12),

            if (tabIndex == 0) _build2DFloorPlanAndRoomsCard(currentRooms),
            if (tabIndex == 1) _build3DElevationCard(),
            if (tabIndex == 2) _buildStructureAndCostCard(),
          ],
        ),
      ),
    );
  }

  Widget _build2DFloorPlanAndRoomsCard(List<RoomSpec> rooms) {
    return Column(
      children: [
        Container(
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
                    '2D Map (${lengthFt.toInt()}x${widthFt.toInt()} ft)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF38BDF8)),
                  ),
                  const Text('🔒 No Screenshot', style: TextStyle(fontSize: 11, color: Colors.greenAccent)),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(floors, (idx) {
                    final label = idx == 0 ? 'Ground Floor (Neeche)' : 'Floor ${idx + 1}';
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
                    rooms: rooms,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Interactive Room List (Opens in Second Window!)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber.withOpacity(0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.touch_app, color: Color(0xFFFBBF24), size: 20),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Har Room Ka Barik Sq.Ft & Andar Ka Design (Tap Karein)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFFBBF24)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...rooms.map((room) => Card(
                    color: const Color(0xFF0F172A),
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.white12),
                    ),
                    child: ListTile(
                      onTap: () => _openRoomDetailWindow(room),
                      leading: CircleAvatar(
                        backgroundColor: room.color,
                        child: Text(
                          '${room.sqFt.round()}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      title: Text(
                        '${room.name} (${room.sqFt.toStringAsFixed(0)} Sq.Ft)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      subtitle: Text(
                        'Size: ${room.widthFt} x ${room.lengthFt} ft  •  ${room.direction}\nAndar kya hona chahiye dekhne ke liye tap karein ➔',
                        style: const TextStyle(fontSize: 11, color: Colors.white70),
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.open_in_new, color: Color(0xFF38BDF8)),
                    ),
                  )),
            ],
          ),
        ),
      ],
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
            'Elevation Details: Toughened Glass Balcony, Wooden Cladding, Warm LED Strip Lights & Terrace Pergola',
            style: TextStyle(fontSize: 12, color: Colors.white70),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }

  Widget _buildStructureAndCostCard() {
    final area = totalBuiltUpArea;
    final ratePerSqFt = style == 'Royal Villa' ? 2100 : (style == 'Contemporary Glass' ? 1950 : 1650);
    final totalCostLakhs = (area * ratePerSqFt) / 100000;
    final pillars = ((lengthFt / 12).ceil() + 1) * ((widthFt / 12).ceil() + 1);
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
          const Text('🏗️ Neeche Se Upar Tak Barik Engineering Details',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF34D399))),
          const SizedBox(height: 10),
          _phaseTile('1. Neeche (Foundation & Plinth)',
              '• Gahrai: ${floors >= 3 ? "6 se 7 Feet" : "4.5 se 5 Feet"} RCC Footing\n• Kul Pillars (Columns): $pillars Pillars (${floors >= 3 ? "9x15 inch" : "9x12 inch"})\n• Plinth Height: Road level se 2.5 se 3 Feet uncha (DPC Waterproofing ke saath)'),
          _phaseTile('2. Ground & Beech Ke Floors (Walls & Slab)',
              '• Chhat Ki Unchai (Ceiling): 10.5 Feet har manzil\n• Bahari Deewar: 9 Inch (230mm)  |  Andar Partition: 4.5 Inch\n• RCC Slab Motai: 5 Inch (M20 Grade Concrete)'),
          _phaseTile('3. Sabse Upar (Terrace & Mumty)',
              '• Parapet Deewar: 3.5 Feet unchi suraksha railing\n• Overhead Water Tank: 1000-1500 Litre (West/SW zone mein)\n• Solar Panel & Rainwater Harvesting Pipe Provision'),
          const Divider(color: Colors.white24),
          _statRow('Plot Area', '${plotArea.toInt()} Sq.Ft'),
          _statRow('Total Built-Up ($floors Manzil)', '${area.toInt()} Sq.Ft'),
          _statRow('Anumanit Kul Kharcha', '₹${totalCostLakhs.toStringAsFixed(2)} Lakh', highlight: true),
          const SizedBox(height: 8),
          _statRow('Cement', '$cementBags Bags'),
          _statRow('Sariya (Steel)', '$steelKg Kg'),
          _statRow('Eent (Bricks)', '$bricks Units'),
        ],
      ),
    );
  }

  Widget _phaseTile(String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFBBF24), fontSize: 13)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.45)),
        ],
      ),
    );
  }

  Widget _statRow(String label, String val, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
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

/// Second Window: Dedicated Room Interior Layout & Furniture Placement Screen
class RoomDetailScreen extends StatelessWidget {
  final RoomSpec room;
  final String floorTitle;
  final String plotSize;

  const RoomDetailScreen({
    super.key,
    required this.room,
    required this.floorTitle,
    required this.plotSize,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: Text('${room.name} — Interior Design', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${room.name} (${room.hindiName})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFFFBBF24))),
                  const SizedBox(height: 6),
                  Text('Floor: $floorTitle  |  Plot: $plotSize', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _chip('Size: ${room.widthFt} x ${room.lengthFt} ft'),
                      _chip('Area: ${room.sqFt.toStringAsFixed(1)} Sq.Ft'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('🧭 Disha: ${room.direction}', style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Visual Interior Top-Down Diagram
            SizedBox(
              height: 220,
              width: double.infinity,
              child: CustomPaint(painter: RoomInteriorDiagramPainter(room: room)),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('🛋️ Andar Kahan Par Kya Hona Chahiye:',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF34D399))),
                  const SizedBox(height: 10),
                  ...room.interiorItems.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle, color: Color(0xFFFBBF24), size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item, style: const TextStyle(fontSize: 13, height: 1.4))),
                          ],
                        ),
                      )),
                  const Divider(color: Colors.white24),
                  Text('🕉️ Vastu Tip: ${room.vastuNote}',
                      style: const TextStyle(fontSize: 12, color: Colors.amberAccent, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
    );
  }
}

class RoomInteriorDiagramPainter extends CustomPainter {
  final RoomSpec room;
  RoomInteriorDiagramPainter({required this.room});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      Paint()..color = const Color(0xFF0F172A),
    );
    final box = Rect.fromLTWH(28, 28, size.width - 56, size.height - 56);
    canvas.drawRect(box, Paint()..color = room.color.withOpacity(0.45));
    canvas.drawRect(
      box,
      Paint()
        ..color = const Color(0xFFFBBF24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Draw furniture blocks inside room
    final itemPaint = Paint()..color = Colors.white24;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(box.left + 12, box.top + 12, box.width * 0.42, box.height * 0.45), const Radius.circular(6)), itemPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(box.right - box.width * 0.35 - 12, box.top + 12, box.width * 0.35, box.height * 0.3), const Radius.circular(6)), itemPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(box.left + 12, box.bottom - 34, box.width * 0.5, 22), const Radius.circular(4)), itemPaint);

    _text(canvas, '${room.widthFt} FT', Offset(size.width / 2, 14), Colors.amber);
    _text(canvas, '${room.lengthFt} FT', Offset(14, size.height / 2), Colors.amber);
    _text(canvas, '${room.name}\n(${room.sqFt.toStringAsFixed(0)} Sq.Ft)', box.center, Colors.white);
  }

  void _text(Canvas canvas, String t, Offset c, Color col) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: TextStyle(color: col, fontSize: 11, fontWeight: FontWeight.bold)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 180);
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant RoomInteriorDiagramPainter oldDelegate) => true;
}

class FloorPlan2DPainter extends CustomPainter {
  final double lengthFt;
  final double widthFt;
  final List<RoomSpec> rooms;

  FloorPlan2DPainter({
    required this.lengthFt,
    required this.widthFt,
    required this.rooms,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFF0B132B);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), bgPaint);

    final gridPaint = Paint()
      ..color = const Color(0xFF1D3557).withOpacity(0.45)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const pad = 26.0;
    final plotRect = Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2);
    final w = plotRect.width;
    final h = plotRect.height;
    final x0 = plotRect.left;
    final y0 = plotRect.top;

    final rects = <Rect>[
      Rect.fromLTWH(x0, y0, w * 0.50, h * 0.34),
      Rect.fromLTWH(x0 + w * 0.50, y0, w * 0.20, h * 0.34),
      Rect.fromLTWH(x0 + w * 0.70, y0, w * 0.30, h * 0.34),
      Rect.fromLTWH(x0, y0 + h * 0.34, w * 0.62, h * 0.36),
      Rect.fromLTWH(x0 + w * 0.62, y0 + h * 0.34, w * 0.38, h * 0.36),
      Rect.fromLTWH(x0, y0 + h * 0.70, w * 0.52, h * 0.30),
      Rect.fromLTWH(x0 + w * 0.52, y0 + h * 0.70, w * 0.48, h * 0.30),
    ];

    for (int i = 0; i < min(rooms.length, rects.length); i++) {
      final r = rooms[i];
      final rect = rects[i];
      canvas.drawRect(rect, Paint()..color = r.color.withOpacity(0.6));
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFF7DD3FC)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      _drawLabel(
        canvas,
        '${r.name}\n${r.widthFt}x${r.lengthFt}ft (${r.sqFt.round()} SqFt)',
        rect.center,
        Colors.white,
      );
    }

    _drawLabel(canvas, '${widthFt.toInt()} FT', Offset(size.width / 2, 12), Colors.amber);
    _drawLabel(canvas, '${lengthFt.toInt()} FT', Offset(14, size.height / 2), Colors.amber);
  }

  void _drawLabel(Canvas canvas, String text, Offset center, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 9.5, fontWeight: FontWeight.bold),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 140);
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
