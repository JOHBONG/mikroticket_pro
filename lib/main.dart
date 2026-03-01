import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const JohbongProApp());

class JohbongProApp extends StatelessWidget {
  const JohbongProApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF010811),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      ),
      home: const JohbongMain(),
    );
  }
}

class JohbongMain extends StatefulWidget {
  const JohbongMain({super.key});
  @override
  State<JohbongMain> createState() => _JohbongMainState();
}

class _JohbongMainState extends State<JohbongMain> {
  int _tabIndex = 0;
  bool _loading = false;
  
  // Router Variables
  String model = "Universal";
  String rxSpeed = "0.0 Mbps";
  String txSpeed = "0.0 Mbps";
  final _ip = TextEditingController(text: "192.168.88.1");
  final _user = TextEditingController(text: "admin");
  final _pass = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _tabIndex == 0 ? AppBar(
        title: Text("JOHBONG", style: GoogleFonts.orbitron(letterSpacing: 2, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
        backgroundColor: Colors.transparent, elevation: 0,
      ) : null,
      body: _pages()[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        selectedItemColor: Colors.blueAccent,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.speed), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: "Plans"),
          BottomNavigationBarItem(icon: Icon(Icons.confirmation_number), label: "Tickets"),
          BottomNavigationBarItem(icon: Icon(Icons.picture_as_pdf), label: "Files"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }

  List<Widget> _pages() => [
    _buildHome(),
    const Center(child: Text("Service Plans")),
    const Center(child: Text("Vouchers")),
    const Center(child: Text("PDF Storage")),
    _buildSettingsHub(),
  ];

  Widget _buildHome() => ListView(padding: const EdgeInsets.all(20), children: [
    Text("Active Router: $model", style: const TextStyle(color: Colors.white24)),
    const SizedBox(height: 20),
    _trafficCard(),
  ]);

  Widget _trafficCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      _speedInfo("DL", rxSpeed, Colors.greenAccent),
      _speedInfo("UL", txSpeed, Colors.blueAccent),
    ]),
  );

  Widget _speedInfo(String l, String v, Color c) => Column(children: [
    Text(v, style: GoogleFonts.orbitron(fontSize: 18, color: c)),
    Text(l, style: const TextStyle(fontSize: 10)),
  ]);

  Widget _buildSettingsHub() => ListView(padding: const EdgeInsets.all(15), children: [
    Text("Settings", style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold)),
    const SizedBox(height: 20),
    _tile(Icons.confirmation_number, "Ticket settings", () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TicketSettingsPage()))),
    _tile(Icons.settings, "Settings router", () => Navigator.push(context, MaterialPageRoute(builder: (context) => RouterActionsPage(ip: _ip.text, user: _user.text, pass: _pass.text)))),
    _tile(Icons.exit_to_app, "Exit", () {}, isRed: true),
  ]);

  Widget _tile(IconData i, String t, VoidCallback tap, {bool isRed = false}) => ListTile(
    leading: Icon(i, color: isRed ? Colors.redAccent : Colors.white70),
    title: Text(t), trailing: const Icon(Icons.chevron_right), onTap: tap,
  );
}

// --- SUB-PAGE: TICKET SETTINGS ---
class TicketSettingsPage extends StatefulWidget {
  const TicketSettingsPage({super.key});
  @override
  State<TicketSettingsPage> createState() => _TicketSettingsPageState();
}

class _TicketSettingsPageState extends State<TicketSettingsPage> {
  bool showWifi = true;
  TextEditingController wifiName = TextEditingController(text: "Johbong.net");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ticket settings")),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: const Color(0xFF021024), borderRadius: BorderRadius.circular(15)),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Show Wi-Fi name"),
              Switch(value: showWifi, onChanged: (v) => setState(() => showWifi = v), activeColor: Colors.redAccent),
            ]),
            if (showWifi) TextField(controller: wifiName, decoration: const InputDecoration(hintText: "Enter SSID")),
          ]),
        ),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD81B60), minimumSize: const Size(double.infinity, 50)),
          child: const Text("Update"),
        ),
      ]),
    );
  }
}

// --- SUB-PAGE: ROUTER ACTIONS ---
class RouterActionsPage extends StatelessWidget {
  final String ip, user, pass;
  const RouterActionsPage({super.key, required this.ip, required this.user, required this.pass});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Router Settings")),
      body: ListView(children: [
        _actionTile(context, Icons.share, "Share WiFi between devices"),
        _actionTile(context, Icons.timer_outlined, "Internet free trial"),
        _actionTile(context, Icons.restart_alt, "Restart the router", isRed: true),
      ]),
    );
  }

  Widget _actionTile(BuildContext ctx, IconData i, String t, {bool isRed = false}) => ListTile(
    leading: Icon(i, color: isRed ? Colors.redAccent : Colors.blueAccent),
    title: Text(t),
    onTap: () => ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text("Executing: $t"))),
  );
}
