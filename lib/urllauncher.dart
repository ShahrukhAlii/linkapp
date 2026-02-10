import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MainProfileScreen());
}

/* ===================== MAIN APP ===================== */
class MainProfileScreen extends StatefulWidget {
  const MainProfileScreen({super.key});

  @override
  State<MainProfileScreen> createState() => _MainProfileScreenState();
}

class _MainProfileScreenState extends State<MainProfileScreen> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() => isDarkMode = !isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Profile Vlog',
      theme: ThemeData(
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
        primaryColor: const Color(0xFF1DBA7F),
        useMaterial3: true,
      ),
      home: ProfilePage(
        isDarkMode: isDarkMode,
        onToggleTheme: toggleTheme,
      ),
    );
  }
}

/* ===================== MODEL ===================== */
class Vlog {
  final String title;
  final String url;
  final int iconCode;
  final String? imagePath;

  Vlog({
    required this.title,
    required this.url,
    required this.iconCode,
    this.imagePath,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'url': url,
    'iconCode': iconCode,
    'imagePath': imagePath,
  };

  factory Vlog.fromJson(Map<String, dynamic> json) => Vlog(
    title: json['title'],
    url: json['url'],
    iconCode: json['iconCode'] ?? FontAwesomeIcons.youtube.codePoint,
    imagePath: json['imagePath'],
  );
}

/* ===================== PROFILE PAGE ===================== */
class ProfilePage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const ProfilePage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Color greenColor = const Color(0xFF1DBA7F);
  List<Vlog> vlogs = [];
  bool isEditMode = true;
  final Map<String, IconData> availableIcons = {
    'YouTube': FontAwesomeIcons.youtube,
    'Link': FontAwesomeIcons.link,
    'Video': FontAwesomeIcons.video,
    'Camera': FontAwesomeIcons.camera,
    'Play': FontAwesomeIcons.play,
  };

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadVlogs();
  }

  /* ===================== STORAGE ===================== */
  Future<void> _loadVlogs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('vlogs');
    if (data != null) {
      final list = jsonDecode(data) as List;
      setState(() {
        vlogs = list.map((e) => Vlog.fromJson(e)).toList();
      });
    }
  }

  Future<void> _saveVlogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'vlogs',
      jsonEncode(vlogs.map((e) => e.toJson()).toList()),
    );
  }

  /* ===================== URL HANDLING ===================== */
  String formatUrl(String url) {
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return 'https://$url';
    }
    return url;
  }

  Future<void> _openVlogUrl(String url) async {
    final formattedUrl = formatUrl(url);
    final uri = Uri.tryParse(formattedUrl);
    if (uri == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Invalid URL")));
      return;
    }
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Cannot open URL")));
    }
  }
  /* ===================== ADD / EDIT ===================== */

  void _showVlogDialog({Vlog? vlog, int? index}) {
    final titleCtrl = TextEditingController(text: vlog?.title ?? '');
    final urlCtrl = TextEditingController(text: vlog?.url ?? '');

    IconData selectedIcon = vlog != null
        ? IconData(vlog.iconCode, fontFamily: 'FontAwesomeSolid')
        : FontAwesomeIcons.link;

    String? selectedImagePath = vlog?.imagePath;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    vlog == null ? "Add Vlog" : "Edit Vlog",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      hintText: "Title",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: urlCtrl,
                    decoration: const InputDecoration(
                      hintText: "URL (https://...)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      DropdownButton<IconData>(
                        value: selectedIcon,
                        items: availableIcons.entries
                            .map(
                              (e) => DropdownMenuItem(
                            value: e.value,
                            child: Row(
                              children: [
                                FaIcon(e.value, size: 16),
                                const SizedBox(width: 8),
                                Text(e.key),
                              ],
                            ),
                          ),
                        )
                            .toList(),
                        onChanged: (icon) {
                          if (icon != null) {
                            setSheetState(() => selectedIcon = icon);
                          }
                        },
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.camera_alt),
                        onPressed: () async {
                          final image = await _picker.pickImage(
                            source: ImageSource.gallery,
                          );
                          if (image != null) {
                            setSheetState(() {
                              selectedImagePath = image.path;
                            });
                          }
                        },
                      ),
                      if (selectedImagePath != null)
                        Stack(
                          children: [
                            Image.file(
                              File(selectedImagePath!),
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              right: -6,
                              top: -6,
                              child: GestureDetector(
                                onTap: () {
                                  setSheetState(() {
                                    selectedImagePath = null;
                                  });
                                },
                                child: const CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Colors.red,
                                  child: Icon(Icons.close,
                                      size: 12, color: Colors.white),
                                ),
                              ),
                            )
                          ],
                        )
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: greenColor,
                      minimumSize: const Size.fromHeight(45),
                    ),
                    onPressed: () {
                      if (titleCtrl.text.isEmpty ||
                          urlCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Fill all fields")),
                        );
                        return;
                      }

                      setState(() {
                        final newVlog = Vlog(
                          title: titleCtrl.text,
                          url: urlCtrl.text,
                          iconCode: selectedIcon.codePoint,
                          imagePath: selectedImagePath,
                        );

                        if (index == null) {
                          vlogs.add(newVlog);
                        } else {
                          vlogs[index] = newVlog;
                        }
                      });

                      _saveVlogs();
                      Navigator.pop(context);
                    },
                    child: const Text("Save"),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  /* ===================== UI ===================== */
  /* ===================== MENU ===================== */
  void _handleTopRightMenu(String value) {
    switch (value) {
      case 'logout':
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Logged out")));
        break;
      case 'download':
        _openVlogUrl(
            "https://play.google.com/store/apps/details?id=com.example.app");
        break;
      case 'analytics':
        _openVlogUrl("https://analytics.google.com");
        break;
      case 'delete':
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Account data deleted")));
        break;
    }
  }

  /* ===================== UI ===================== */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leadingWidth: 150,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12, top: 10),
          child: ToggleButtons(
            borderRadius: BorderRadius.circular(14),
            selectedBorderColor: greenColor,
            fillColor: greenColor,
            selectedColor: Colors.white,
            isSelected: [isEditMode, !isEditMode],
            onPressed: (index) {
              setState(() => isEditMode = index == 0);
            },
            children: const [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Text("EDIT"),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Text("PREVIEW"),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: widget.isDarkMode
                ? const Icon(Icons.dark_mode)
                : const Icon(Icons.light_mode),
            onPressed: widget.onToggleTheme,
          ),
          const Icon(Icons.share),
          PopupMenuButton<String>(
            onSelected: _handleTopRightMenu,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'logout', child: Text("Logout")),
              PopupMenuItem(value: 'download', child: Text("Download App")),
              PopupMenuItem(value: 'analytics', child: Text("Detailed Analytics")),
              PopupMenuItem(
                  value: 'delete',
                  child: Text("Delete Account Data",
                      style: TextStyle(color: Colors.red))),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          children: [
            const SizedBox(height: 16),
            const CircleAvatar(
              radius: 45,
              backgroundColor: Colors.teal,
              child: Text("S",
                  style: TextStyle(
                      fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 12),
            const Text("S.Tech",
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: vlogs.length + (isEditMode ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == vlogs.length) {
                    return OutlinedButton.icon(
                      onPressed: isEditMode ? () => _showVlogDialog() : null,
                      icon: Icon(Icons.add, color: greenColor),
                      label: Text("Add Vlog", style: TextStyle(color: greenColor)),
                    );
                  }
                  final vlog = vlogs[i];
                  final icon = IconData(vlog.iconCode, fontFamily: 'FontAwesomeSolid');

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: greenColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      ),
                      onPressed: () => _openVlogUrl(vlog.url),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              if (vlog.imagePath != null)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: Image.file(File(vlog.imagePath!), fit: BoxFit.cover),
                                  ),
                                ),
                              FaIcon(icon, size: 18),
                              const SizedBox(width: 8),
                              Text(vlog.title),
                            ],
                          ),
                          if (isEditMode)
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, color: Colors.white),
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showVlogDialog(vlog: vlog, index: i);
                                } else {
                                  setState(() => vlogs.removeAt(i));
                                  _saveVlogs();
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text("Edit")),
                                PopupMenuItem(
                                    value: 'delete',
                                    child: Text("Delete",
                                        style: TextStyle(color: Colors.red))),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
