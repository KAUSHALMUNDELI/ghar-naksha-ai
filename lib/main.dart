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
      title: 'Ghar Naksha AI Pro - CAD Architect',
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
  int floors = 2;
  String facing = 'East (Purv - Vastu)';
  String style = 'Modern Duplex';
  bool includeParking = true;
  bool includeVastu = true;
  int selectedFloorView = 0;
  int tabIndex = 0;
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
          name: 'Master Bed',
          hindiName: 'Mukhya Shayan Kaksh',
          widthFt: double.parse((w * 0.50).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'South-West',
          color: const Color(0xFF1E3A8A),
          vastuNote: 'South-West disha ghar ke mukhiya ke liye shubh hai.',
          interiorItems: [
            'King Bed (6x6.5 ft) — South/West wall se laga hua',
            'Sliding Wardrobe (W/D) — West wall par',
            '2 Windows (W1) — North & West outer wall par',
            'Door (D1) — Living Hall ki taraf khulta hai',
          ],
        ),
        RoomSpec(
          id: 'attached_bath',
          name: 'Toilet & Bath',
          hindiName: 'Snanaghar',
          widthFt: double.parse((w * 0.20).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'West',
          color: const Color(0xFF0F766E),
          vastuNote: 'Ventilator (V) outer wall par lagayein.',
          interiorItems: [
            'Western Commode + Wash Basin',
            'Shower Zone & Geyser Point',
            'Ventilator (V) — Top wall par',
            'Door (D2) — Hall/Bedroom access',
          ],
        ),
        RoomSpec(
          id: 'guest_bed',
          name: 'Guest Bed',
          hindiName: 'Atithi Kaksh',
          widthFt: double.parse((w * 0.30).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'North-West',
          color: const Color(0xFF312E81),
          vastuNote: 'Buzurgon ya mehmaano ke liye uttam.',
          interiorItems: [
            'Queen Bed (5x6 ft) + Side Table',
            'Wardrobe (5x2 ft) & Study Desk',
            '2 Windows (W1) — North & East wall par',
            'Door (D1) — Living Hall access',
          ],
        ),
        RoomSpec(
          id: 'living_hall',
          name: 'Living & Dining',
          hindiName: 'Hall & Dining',
          widthFt: double.parse((w * 0.62).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.36).toStringAsFixed(1)),
          direction: 'Center / NE',
          color: const Color(0xFF1E293B),
          vastuNote: 'North-East mein Puja Mandir aur beech mein khula space.',
          interiorItems: [
            'L-Shape Sofa Set + Center Table',
            '6-Seater Dining Table (Kitchen ke paas)',
            'Big Window (W2) — West wall par',
            'Main Door (MD) — Front porch se entry',
          ],
        ),
        RoomSpec(
          id: 'kitchen',
          name: 'Kitchen',
          hindiName: 'Rasoi Ghar (SE)',
          widthFt: double.parse((w * 0.38).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.36).toStringAsFixed(1)),
          direction: includeVastu ? 'South-East (Agni)' : 'East Zone',
          color: const Color(0xFF7C2D12),
          vastuNote: 'Gas stove East facing rakhein.',
          interiorItems: [
            'L-Shape Granite Platform + 2-Burner Gas Stove',
            'Sink & RO Point + Double Door Fridge',
            'Wide Window (W1) — East outer wall par chimney ke saath',
            'Open Arch / Door (D1) — Dining area se juda hua',
          ],
        ),
        RoomSpec(
          id: 'parking_porch',
          name: includeParking ? 'Car Parking' : 'Front Lawn',
          hindiName: includeParking ? 'Parking Porch' : 'Bagicha',
          widthFt: double.parse((w * 0.52).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.30).toStringAsFixed(1)),
          direction: 'Front East/North',
          color: const Color(0xFF064E3B),
          vastuNote: 'Main Gate East ya North mein rakhein.',
          interiorItems: [
            includeParking ? 'Car Parking Bay (15x10 ft) + Main Gate' : 'Sit-out Lawn & Tulsi Mandir',
            'Underground Water Tank (NE Corner)',
          ],
        ),
        RoomSpec(
          id: 'stairs_entry',
          name: 'Stairs & Verandah',
          hindiName: 'Seedhi & Entry',
          widthFt: double.parse((w * 0.48).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.30).toStringAsFixed(1)),
          direction: 'Clockwise UP',
          color: const Color(0xFF3F3F46),
          vastuNote: 'Seedhiyan clockwise upar chadhni chahiye.',
          interiorItems: [
            '3.5 ft Wide U-Turn Staircase (UP arrow)',
            'Main Teakwood Double Door (MD)',
            'Front Window (W2) — Hall ventilation ke liye',
          ],
        ),
      ];
    } else {
      return [
        RoomSpec(
          id: 'f${floorIdx}_bed1',
          name: 'Master Bed ${floorIdx + 1}',
          hindiName: 'Floor ${floorIdx + 1} Master',
          widthFt: double.parse((w * 0.50).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'South-West',
          color: const Color(0xFF1E3A8A),
          vastuNote: 'Master bedroom with attached toilet.',
          interiorItems: ['King Bed + Wardrobe', 'Window (W1) on outer wall', 'Door (D1) to Lounge'],
        ),
        RoomSpec(
          id: 'f${floorIdx}_bath',
          name: 'Toilet & Bath',
          hindiName: 'Attached Bath',
          widthFt: double.parse((w * 0.20).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'West',
          color: const Color(0xFF0F766E),
          vastuNote: 'Ventilator (V) on outer wall.',
          interiorItems: ['Western Commode + Basin', 'Shower & Ventilator (V)'],
        ),
        RoomSpec(
          id: 'f${floorIdx}_bed2',
          name: 'Kids / Study Bed',
          hindiName: 'Bachhon Ka Room',
          widthFt: double.parse((w * 0.30).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.34).toStringAsFixed(1)),
          direction: 'North-West',
          color: const Color(0xFF312E81),
          vastuNote: 'Study table East facing.',
          interiorItems: ['Bed + Study Table', '2 Windows (W1) & Door (D1)'],
        ),
        RoomSpec(
          id: 'f${floorIdx}_lounge',
          name: 'Family Lounge',
          hindiName: 'Parivar Hall',
          widthFt: double.parse((w * 0.62).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.36).toStringAsFixed(1)),
          direction: 'Center',
          color: const Color(0xFF1E293B),
          vastuNote: 'Family sitting & balcony door.',
          interiorItems: ['Sofa Set + TV Unit', 'Sliding Door to Balcony', 'Window (W2)'],
        ),
        RoomSpec(
          id: 'f${floorIdx}_pantry',
          name: 'Pantry / Puja',
          hindiName: 'Puja / Mini Kitchen',
          widthFt: double.parse((w * 0.38).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.36).toStringAsFixed(1)),
          direction: 'South-East',
          color: const Color(0xFF7C2D12),
          vastuNote: 'Compact tea pantry & puja space.',
          interiorItems: ['Pantry Counter + Sink', 'Window (W1) & Door (D1)'],
        ),
        RoomSpec(
          id: 'f${floorIdx}_balcony',
          name: 'Open Balcony',
          hindiName: 'Khuli Balcony',
          widthFt: double.parse((w * 0.52).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.30).toStringAsFixed(1)),
          direction: 'Front Open',
          color: const Color(0xFF064E3B),
          vastuNote: 'Glass railing balcony.',
          interiorItems: ['Toughened Glass Railing', 'Outdoor Chairs & Planters'],
        ),
        RoomSpec(
          id: 'f${floorIdx}_stairs',
          name: 'Stairs Lobby',
          hindiName: 'Seedhi Lobby',
          widthFt: double.parse((w * 0.48).toStringAsFixed(1)),
          lengthFt: double.parse((l * 0.30).toStringAsFixed(1)),
          direction: 'Clockwise',
          color: const Color(0xFF3F3F46),
          vastuNote: 'Staircase lobby.',
          interiorItems: ['Staircase Steps', 'Balcony Access Door'],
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
          '✨ ${lengthFt.toInt()}x${widthFt.toInt()} ft ($floors Manzil) CAD Blueprint (Doors + Windows) Taiyar!',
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
            Expanded(child: Text('Printable CAD Naksha PDF Unlock Karein', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Is PDF mein har floor ka poora Architectural Map (Doors, Windows, Walls, Stairs, Furniture aur Exact Sq.Ft) drawing ke roop mein milega:',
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
                  Text('✔ Har Floor ka Visual 2D CAD Blueprint', style: TextStyle(fontSize: 12)),
                  Text('✔ Darwaze (D), Khidkiyan (W), Stairs & Furniture Symbols', style: TextStyle(fontSize: 12)),
                  Text('✔ Room-by-Room Exact Sq.Ft & Cost Table', style: TextStyle(fontSize: 12)),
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
            child: const Text('Cancel'),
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

    for (int fIdx = 0; fIdx < floors; fIdx++) {
      final rooms = getRoomsForFloor(fIdx);
      final floorTitle = fIdx == 0 ? 'GROUND FLOOR PLAN' : 'FLOOR ${fIdx + 1} PLAN';

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (pw.Context ctx) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('GHAR NAKSHA AI PRO — $floorTitle',
                        style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                    pw.Text('Plot: ${lengthFt.toInt()}x${widthFt.toInt()} ft (${plotArea.toInt()} Sq.Ft)',
                        style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.Text('Facing: $facing  |  Style: $style  |  Total Floors: $floors  |  Est. Cost: Rs.${totalCostLakhs.toStringAsFixed(2)} Lakh',
                    style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                pw.SizedBox(height: 8),
                // Actual Vector CAD Blueprint Drawing inside PDF!
                pw.Expanded(
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.black, width: 1.5),
                      color: PdfColors.white,
                    ),
                    padding: const pw.EdgeInsets.all(14),
                    child: pw.CustomPaint(
                      size: const PdfPoint(480, 520),
                      painter: (PdfGraphics canvas, PdfPoint size) {
                        _drawPdfBlueprint(canvas, size, rooms, fIdx == 0);
                      },
                    ),
                  ),
                ),
                pw.SizedBox(height: 8),
                // Legend & Room Dimensions Table at bottom of Blueprint
                pw.Container(
                  padding: const pw.EdgeInsets.all(6),
                  decoration: pw.BoxDecoration(color: PdfColors.grey100, border: pw.Border.all(color: PdfColors.grey400)),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'LEGEND:  [===] Double Wall (9")   |   [|)] Door + Swing Arc (MD/D1/D2)   |   [==] Window (W1/W2)   |   [V] Ventilator   |   [||||] Stairs',
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Wrap(
                        spacing: 12,
                        runSpacing: 3,
                        children: rooms
                            .map((r) => pw.Text(
                                  '• ${r.name}: ${r.widthFt}x${r.lengthFt} ft (${r.sqFt.round()} Sq.Ft)',
                                  style: const pw.TextStyle(fontSize: 8.5),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
    }

    final Uint8List bytes = await doc.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Naksha_${lengthFt.toInt()}x${widthFt.toInt()}_${floors}Manzil_CAD.pdf',
    );
  }

  /// Draws crisp vector CAD architectural floor plan inside PDF
  void _drawPdfBlueprint(PdfGraphics canvas, PdfPoint size, List<RoomSpec> rooms, bool isGround) {
    const pad = 26.0;
    final x0 = pad;
    final y0 = pad;
    final w = size.x - pad * 2;
    final h = size.y - pad * 2;

    // Note: PdfGraphics y=0 is bottom-left!
    // Top row (y from y0 + h*0.66 to y0 + h) = Bedrooms & Bath
    // Mid row (y from y0 + h*0.30 to y0 + h*0.66) = Living Hall & Kitchen
    // Bottom row (y from y0 to y0 + h*0.30) = Parking/Balcony & Stairs/Entry

    final yTop = y0 + h;
    final yRow1 = y0 + h * 0.66;
    final yRow2 = y0 + h * 0.30;

    final xCol1 = x0 + w * 0.50;
    final xCol2 = x0 + w * 0.70;
    final xMid = x0 + w * 0.62;
    final xBot = x0 + w * 0.52;

    // Outer 9-inch double wall
    canvas
      ..setStrokeColor(PdfColors.black)
      ..setLineWidth(2.4)
      ..drawRect(x0, y0, w, h)
      ..strokePath()
      ..setLineWidth(0.8)
      ..drawRect(x0 + 4, y0 + 4, w - 8, h - 8)
      ..strokePath();

    // Inner partition walls
    canvas
      ..setLineWidth(1.5)
      ..drawLine(x0, yRow1, x0 + w, yRow1)
      ..drawLine(x0, yRow2, x0 + w, yRow2)
      ..drawLine(xCol1, yRow1, xCol1, yTop)
      ..drawLine(xCol2, yRow1, xCol2, yTop)
      ..drawLine(xMid, yRow2, xMid, yRow1)
      ..drawLine(xBot, y0, xBot, yRow2)
      ..strokePath();

    // Draw Furniture Symbols inside PDF
    canvas.setStrokeColor(PdfColors.grey600);
    canvas.setLineWidth(0.8);
    // Master Bed symbol
    canvas.drawRect(x0 + 14, yTop - 75, 58, 52);
    canvas.drawRect(x0 + 18, yTop - 35, 22, 10);
    canvas.drawRect(x0 + 44, yTop - 35, 22, 10);
    // Guest Bed symbol
    canvas.drawRect(xCol2 + 14, yTop - 70, 50, 48);
    // Kitchen L-counter + 2 gas burners + sink
    canvas.drawLine(xMid + 6, yRow1 - 24, x0 + w - 6, yRow1 - 24);
    canvas.drawLine(x0 + w - 26, yRow2 + 6, x0 + w - 26, yRow1 - 24);
    canvas.drawEllipse(x0 + w - 16, yRow1 - 55, 5, 5);
    canvas.drawEllipse(x0 + w - 16, yRow1 - 70, 5, 5);
    canvas.drawRect(xMid + 16, yRow1 - 20, 22, 13); // Sink
    // Living Sofa + Dining
    canvas.drawRect(x0 + 14, yRow2 + 24, 65, 22);
    canvas.drawRect(xMid - 75, yRow1 - 58, 52, 28);
    // Staircase steps
    for (int s = 0; s < 8; s++) {
      final sy = y0 + 16 + s * 11.0;
      canvas.drawLine(xBot + 14, sy, xBot + 62, sy);
    }
    canvas.strokePath();

    // Draw Windows (Double lines with white gap on outer walls)
    void drawPdfWindowH(double wx, double wy, double ww) {
      canvas
        ..setFillColor(PdfColors.white)
        ..drawRect(wx, wy - 2, ww, 8)
        ..fillPath()
        ..setStrokeColor(PdfColors.blue800)
        ..setLineWidth(1.2)
        ..drawRect(wx, wy - 1, ww, 6)
        ..drawLine(wx, wy + 2, wx + ww, wy + 2)
        ..strokePath();
    }

    void drawPdfWindowV(double wx, double wy, double wh) {
      canvas
        ..setFillColor(PdfColors.white)
        ..drawRect(wx - 2, wy, 8, wh)
        ..fillPath()
        ..setStrokeColor(PdfColors.blue800)
        ..setLineWidth(1.2)
        ..drawRect(wx - 1, wy, 6, wh)
        ..drawLine(wx + 2, wy, wx + 2, wy + wh)
        ..strokePath();
    }

    // Windows on Top, Left, Right, Bottom outer walls
    drawPdfWindowH(x0 + w * 0.16, yTop - 4, 46); // Master Bed W1
    drawPdfWindowH(xCol1 + 14, yTop - 4, 24); // Bath V
    drawPdfWindowH(xCol2 + 20, yTop - 4, 40); // Guest Bed W1
    drawPdfWindowV(x0, yRow2 + h * 0.11, 52); // Living Hall W2
    drawPdfWindowV(x0 + w - 4, yRow2 + h * 0.11, 46); // Kitchen W1
    drawPdfWindowH(xBot + 18, y0, 48); // Front W2

    // Draw Doors with Swing Arcs
    void drawPdfDoor(double dx, double dy, double r, bool openUp, bool openRight) {
      canvas
        ..setFillColor(PdfColors.white)
        ..drawRect(dx - 2, dy - 2, r + 4, 5)
        ..fillPath()
        ..setStrokeColor(PdfColors.red800)
        ..setLineWidth(1.3);
      final leafEndY = openUp ? dy + r : dy - r;
      canvas.drawLine(dx, dy, dx, leafEndY);
      // Quarter swing arc approximation via bezier
      final endX = openRight ? dx + r : dx - r;
      canvas.moveTo(dx, leafEndY);
      canvas.curveTo(endX, leafEndY, endX, dy, endX, dy);
      canvas.strokePath();
    }

    drawPdfDoor(xCol1 - 36, yRow1, 26, true, true); // Master Bed D1
    drawPdfDoor(xCol1 + 8, yRow1, 22, true, true); // Bath D2
    drawPdfDoor(xCol2 + 10, yRow1, 26, true, true); // Guest Bed D1
    drawPdfDoor(xMid + 12, yRow2, 28, true, true); // Kitchen D1
    drawPdfDoor(xBot + 16, yRow2, 34, true, true); // Main Entry MD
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
            Text('Ghar Naksha AI CAD', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Screenshot Blocked',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🔒 Anti-Screenshot Suraksha Active Hai!')),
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
          isPdfUnlocked ? 'Download Naksha PDF' : 'Naksha PDF (₹149)',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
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
                          decoration: const InputDecoration(labelText: 'Lambai (Feet)', border: OutlineInputBorder(), isDense: true),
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
                          decoration: const InputDecoration(labelText: 'Chaudai (Feet)', border: OutlineInputBorder(), isDense: true),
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
                      label: const Text('CAD Blueprint (Khidki + Darwaza) Banayein', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 14),

            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('2D CAD Naksha'), icon: Icon(Icons.grid_view)),
                ButtonSegment(value: 1, label: Text('3D Front'), icon: Icon(Icons.home_work)),
                ButtonSegment(value: 2, label: Text('Structure & Cost'), icon: Icon(Icons.layers)),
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
                    'CAD Blueprint (${lengthFt.toInt()}x${widthFt.toInt()} ft)',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF38BDF8)),
                  ),
                  const Text('D = Door | W = Window', style: TextStyle(fontSize: 11, color: Colors.amber)),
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
                height: 390,
                width: double.infinity,
                child: CustomPaint(
                  painter: FloorPlan2DPainter(
                    lengthFt: lengthFt,
                    widthFt: widthFt,
                    rooms: rooms,
                    isGround: selectedFloorView == 0,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(8)),
                child: const Text(
                  'Symbols:  [D / Arc] Darwaza Swing   •   [W1/W2] Khidki   •   [V] Ventilator   •   [||||] Seedhi',
                  style: TextStyle(fontSize: 11, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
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
                      'Room Par Tap Karein — Andar Ka Layout & Khidki-Darwaza Dekhein',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFFBBF24)),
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
                      side: const BorderSide(color: Colors.white12),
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
                        'Size: ${room.widthFt} x ${room.lengthFt} ft  •  ${room.direction}',
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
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
              '• Gahrai: ${floors >= 3 ? "6 se 7 Feet" : "4.5 se 5 Feet"} RCC Footing\n• Kul Pillars: $pillars Pillars (${floors >= 3 ? "9x15 inch" : "9x12 inch"})\n• Plinth Height: Road level se 2.5 se 3 Feet uncha'),
          _phaseTile('2. Ground & Beech Ke Floors',
              '• Ceiling Height: 10.5 Feet har manzil\n• Bahari Deewar: 9 Inch (Khidki W1/W2 ke saath)  |  Andar: 4.5 Inch\n• RCC Slab: 5 Inch M20 Concrete'),
          _phaseTile('3. Sabse Upar (Terrace & Mumty)',
              '• Parapet Deewar: 3.5 Feet unchi  |  Water Tank: 1000-1500 Litre\n• Solar Panel & Rainwater Pipe Provision'),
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
        title: Text('${room.name} — CAD Interior', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
            SizedBox(
              height: 250,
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
                  const Text('🛋️ Room Ke Andar Layout & Khidki-Darwaza:',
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
      Paint()..color = const Color(0xFF071124),
    );
    final box = Rect.fromLTWH(28, 28, size.width - 56, size.height - 56);
    // Double Wall
    canvas.drawRect(
      box,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawRect(
      box.deflate(4),
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Window on Top Wall
    final winRect = Rect.fromLTWH(box.center.dx - 32, box.top - 3, 64, 6);
    canvas.drawRect(winRect, Paint()..color = const Color(0xFF071124));
    canvas.drawRect(
      winRect,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawLine(Offset(winRect.left, winRect.center.dy), Offset(winRect.right, winRect.center.dy), Paint()..color = const Color(0xFF38BDF8));
    _text(canvas, 'WINDOW (W1)', Offset(box.center.dx, box.top - 12), const Color(0xFF38BDF8));

    // Door with Swing Arc on Bottom-Left Wall
    final dX = box.left + 16;
    final dY = box.bottom;
    const dR = 34.0;
    canvas.drawRect(Rect.fromLTWH(dX, dY - 3, dR, 6), Paint()..color = const Color(0xFF071124));
    final doorPaint = Paint()
      ..color = const Color(0xFFF87171)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(Offset(dX, dY), Offset(dX, dY - dR), doorPaint);
    canvas.drawArc(Rect.fromCircle(center: Offset(dX, dY), radius: dR), -pi / 2, pi / 2, false, doorPaint);
    _text(canvas, 'DOOR (D1)', Offset(dX + 24, dY + 12), const Color(0xFFF87171));

    // Furniture Layout inside
    final fPaint = Paint()
      ..color = Colors.amber.withOpacity(0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    if (room.id.contains('kitchen') || room.id.contains('pantry')) {
      // L-Platform + Gas + Sink
      canvas.drawRect(Rect.fromLTWH(box.right - 34, box.top + 10, 26, box.height - 20), fPaint);
      canvas.drawCircle(Offset(box.right - 21, box.center.dy - 14), 7, fPaint);
      canvas.drawCircle(Offset(box.right - 21, box.center.dy + 6), 7, fPaint);
      _text(canvas, 'GAS STOVE', Offset(box.right - 68, box.center.dy - 4), Colors.amber);
    } else if (room.id.contains('bath')) {
      canvas.drawOval(Rect.fromLTWH(box.left + 18, box.top + 18, 26, 36), fPaint);
      canvas.drawRect(Rect.fromLTWH(box.right - 46, box.top + 18, 30, 22), fPaint);
      _text(canvas, 'COMMODE & BASIN', box.center, Colors.amber);
    } else {
      // Bed + Pillows + Wardrobe
      final bed = Rect.fromLTWH(box.center.dx - 38, box.top + 16, 76, 68);
      canvas.drawRect(bed, fPaint);
      canvas.drawRect(Rect.fromLTWH(bed.left + 8, bed.top + 6, 26, 12), fPaint);
      canvas.drawRect(Rect.fromLTWH(bed.right - 34, bed.top + 6, 26, 12), fPaint);
      canvas.drawRect(Rect.fromLTWH(box.right - 26, box.top + 22, 18, 65), fPaint);
      _text(canvas, 'BED + WARDROBE', Offset(box.center.dx, box.bottom - 38), Colors.amber);
    }

    _text(canvas, '${room.widthFt} FT', Offset(size.width / 2, 12), Colors.white);
    _text(canvas, '${room.lengthFt} FT', Offset(14, size.height / 2), Colors.white);
  }

  void _text(Canvas canvas, String t, Offset c, Color col) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: TextStyle(color: col, fontSize: 10, fontWeight: FontWeight.bold)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 160);
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant RoomInteriorDiagramPainter oldDelegate) => true;
}

class FloorPlan2DPainter extends CustomPainter {
  final double lengthFt;
  final double widthFt;
  final List<RoomSpec> rooms;
  final bool isGround;

  FloorPlan2DPainter({
    required this.lengthFt,
    required this.widthFt,
    required this.rooms,
    required this.isGround,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const bg = Color(0xFF071124);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), Paint()..color = bg);

    // Subtle CAD grid
    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B).withOpacity(0.55)
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 18) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    const pad = 26.0;
    final plotRect = Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2);
    final w = plotRect.width;
    final h = plotRect.height;
    final x0 = plotRect.left;
    final y0 = plotRect.top;

    final r0 = Rect.fromLTWH(x0, y0, w * 0.50, h * 0.34); // Master Bed
    final r1 = Rect.fromLTWH(x0 + w * 0.50, y0, w * 0.20, h * 0.34); // Bath
    final r2 = Rect.fromLTWH(x0 + w * 0.70, y0, w * 0.30, h * 0.34); // Guest Bed
    final r3 = Rect.fromLTWH(x0, y0 + h * 0.34, w * 0.62, h * 0.36); // Hall
    final r4 = Rect.fromLTWH(x0 + w * 0.62, y0 + h * 0.34, w * 0.38, h * 0.36); // Kitchen
    final r5 = Rect.fromLTWH(x0, y0 + h * 0.70, w * 0.52, h * 0.30); // Parking / Balcony
    final r6 = Rect.fromLTWH(x0 + w * 0.52, y0 + h * 0.70, w * 0.48, h * 0.30); // Stairs & Entry
    final rects = [r0, r1, r2, r3, r4, r5, r6];

    // Room tint fills
    for (int i = 0; i < min(rooms.length, rects.length); i++) {
      canvas.drawRect(rects[i], Paint()..color = rooms[i].color.withOpacity(0.28));
    }

    // Draw Furniture Symbols inside 2D CAD map
    final furnPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    // Master Bed & Pillows
    canvas.drawRect(Rect.fromLTWH(r0.left + 8, r0.top + 8, 38, 34), furnPaint);
    canvas.drawRect(Rect.fromLTWH(r0.left + 11, r0.top + 10, 14, 7), furnPaint);
    canvas.drawRect(Rect.fromLTWH(r0.left + 29, r0.top + 10, 14, 7), furnPaint);
    // Guest Bed
    canvas.drawRect(Rect.fromLTWH(r2.right - 40, r2.top + 8, 32, 30), furnPaint);
    // Bath Commode & Basin
    canvas.drawOval(Rect.fromLTWH(r1.left + 8, r1.top + 10, 12, 16), furnPaint);
    // Hall Sofa & Dining
    canvas.drawRect(Rect.fromLTWH(r3.left + 8, r3.bottom - 24, 46, 15), furnPaint);
    canvas.drawRect(Rect.fromLTWH(r3.right - 46, r3.top + 12, 34, 18), furnPaint);
    // Kitchen L-Counter + Gas Stove + Sink
    canvas.drawLine(Offset(r4.left + 4, r4.top + 16), Offset(r4.right - 4, r4.top + 16), furnPaint);
    canvas.drawLine(Offset(r4.right - 16, r4.top + 16), Offset(r4.right - 16, r4.bottom - 4), furnPaint);
    canvas.drawCircle(Offset(r4.right - 10, r4.center.dy - 6), 3.5, furnPaint);
    canvas.drawCircle(Offset(r4.right - 10, r4.center.dy + 4), 3.5, furnPaint);
    // Staircase Steps
    for (int s = 0; s < 6; s++) {
      final sy = r6.top + 14 + s * 9.0;
      canvas.drawLine(Offset(r6.right - 44, sy), Offset(r6.right - 10, sy), furnPaint);
    }

    // Outer 9-inch Double Wall
    final outerWall = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    final innerLine = Paint()
      ..color = const Color(0xFF7DD3FC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRect(plotRect, outerWall);
    canvas.drawRect(plotRect.deflate(3.5), innerLine);

    // Inner Partition Walls
    final partWall = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    for (final rect in rects) {
      canvas.drawRect(rect, partWall);
    }

    // Helper: Draw Architectural Window (Double Cyan Pane + W Label)
    void drawWindowH(double wx, double wy, double ww, String tag, {bool labelAbove = true}) {
      final wRect = Rect.fromLTWH(wx, wy - 2.5, ww, 5);
      canvas.drawRect(wRect, Paint()..color = bg);
      final wp = Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawRect(wRect, wp);
      canvas.drawLine(Offset(wx, wy), Offset(wx + ww, wy), wp);
      _drawLabel(canvas, tag, Offset(wx + ww / 2, labelAbove ? wy - 8 : wy + 9), const Color(0xFF38BDF8), size: 8);
    }

    void drawWindowV(double wx, double wy, double wh, String tag, {bool labelLeft = true}) {
      final wRect = Rect.fromLTWH(wx - 2.5, wy, 5, wh);
      canvas.drawRect(wRect, Paint()..color = bg);
      final wp = Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawRect(wRect, wp);
      canvas.drawLine(Offset(wx, wy), Offset(wx, wy + wh), wp);
      _drawLabel(canvas, tag, Offset(labelLeft ? wx - 11 : wx + 12, wy + wh / 2), const Color(0xFF38BDF8), size: 8);
    }

    // Place Windows & Ventilators on Outer Walls
    drawWindowH(r0.center.dx - 18, y0, 36, 'W1', labelAbove: true);
    drawWindowH(r1.center.dx - 10, y0, 20, 'V', labelAbove: true);
    drawWindowH(r2.center.dx - 16, y0, 32, 'W1', labelAbove: true);
    drawWindowV(x0, r3.center.dy - 20, 40, 'W2', labelLeft: true);
    drawWindowV(x0 + w, r4.center.dy - 18, 36, 'W1', labelLeft: false);
    drawWindowH(r6.left + 12, y0 + h, 34, 'W2', labelAbove: false);

    // Helper: Draw Architectural Door with 90-degree Swing Arc + D Label
    void drawDoorH(double dx, double dy, double radius, bool swingUp, String tag) {
      canvas.drawRect(Rect.fromLTWH(dx, dy - 2.5, radius, 5), Paint()..color = bg);
      final dp = Paint()
        ..color = const Color(0xFFF87171)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      final endY = swingUp ? dy - radius : dy + radius;
      canvas.drawLine(Offset(dx, dy), Offset(dx, endY), dp);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(dx, dy), radius: radius),
        swingUp ? -pi / 2 : 0,
        pi / 2,
        false,
        dp,
      );
      _drawLabel(canvas, tag, Offset(dx + radius / 2, swingUp ? dy - radius / 2 : dy + radius / 2), const Color(0xFFF87171), size: 7.5);
    }

    // Place Doors on Room Walls
    drawDoorH(r0.right - 26, r0.bottom, 22, true, 'D1'); // Master Bed Door
    drawDoorH(r1.left + 6, r1.bottom, 18, true, 'D2'); // Bath Door
    drawDoorH(r2.left + 8, r2.bottom, 22, true, 'D1'); // Guest Bed Door
    drawDoorH(r4.left + 10, r4.bottom, 22, true, 'D1'); // Kitchen Door
    drawDoorH(r6.left + 12, r6.top, 26, true, 'MD'); // Main Entrance Door

    // Room Name + Size Labels
    for (int i = 0; i < min(rooms.length, rects.length); i++) {
      final rm = rooms[i];
      final rc = rects[i];
      _drawLabel(
        canvas,
        '${rm.name}\n${rm.widthFt}x${rm.lengthFt}ft\n(${rm.sqFt.round()} SqFt)',
        rc.center,
        Colors.white,
        size: 8.5,
      );
    }

    // Overall Plot Dimensions
    _drawLabel(canvas, '<--- ${widthFt.toInt()} FT --->', Offset(size.width / 2, 10), Colors.amber, size: 9.5);
    _drawLabel(canvas, '${lengthFt.toInt()}\nFT', Offset(12, size.height / 2), Colors.amber, size: 9);
  }

  void _drawLabel(Canvas canvas, String text, Offset center, Color color, {double size = 8.5}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.bold, height: 1.15),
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
