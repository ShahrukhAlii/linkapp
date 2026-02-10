// import 'dart:convert';
// import 'dart:io';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:dotted_border/dotted_border.dart';
// import 'Login.dart';
// import 'QrScreen.dart';
// import 'ShareVlagProfileScreen.dart';
// import 'package:cached_network_image/cached_network_image.dart';
//
// /* ===================== MAIN APP ===================== */
// class MainProfileScreen extends StatefulWidget {
//   const MainProfileScreen({super.key});
//
//   @override
//   State<MainProfileScreen> createState() => _MainProfileScreenState();
// }
//
// class _MainProfileScreenState extends State<MainProfileScreen> {
//   bool isDarkMode = false;
//
//   void toggleTheme() {
//     setState(() => isDarkMode = !isDarkMode);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Profile Vlag',
//       theme: ThemeData(
//         brightness: isDarkMode ? Brightness.dark : Brightness.light,
//         primaryColor: const Color(0xFF61BF7C),
//         useMaterial3: true,
//       ),
//       home: ProfilePage(
//         isDarkMode: isDarkMode,
//         onToggleTheme: toggleTheme,
//       ),
//     );
//   }
// }
//
//
// /* ===================== MODEL ===================== */
// class Vlog {
//   final String title;
//   final String url;
//   final int iconCode;
//   final String? imagePath;
//
//   Vlog({
//     required this.title,
//     required this.url,
//     required this.iconCode,
//     this.imagePath,
//   });
//
//   Map<String, dynamic> toJson() => {
//     'title': title,
//     'url': url,
//     'iconCode': iconCode,
//     'imagePath': imagePath,
//   };
//
//   factory Vlog.fromJson(Map<String, dynamic> json) => Vlog(
//     title: json['title'],
//     url: json['url'],
//     iconCode: json['iconCode'] ?? FontAwesomeIcons.link.codePoint,
//     imagePath: json['imagePath'],
//   );
// }
//
// /* ===================== PROFILE PAGE ===================== */
// class ProfilePage extends StatefulWidget {
//   final bool isDarkMode;
//   final VoidCallback onToggleTheme;
//
//   const ProfilePage({
//     super.key,
//     required this.isDarkMode,
//     required this.onToggleTheme,
//   });
//
//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }
//
// class _ProfilePageState extends State<ProfilePage> {
//   final Color greenColor = const Color(0xFF61BF7C);
//   List<Vlog> vlogs = [];
//   bool isEditMode = true;
//   final ImagePicker _picker = ImagePicker();
//   User? user = FirebaseAuth.instance.currentUser;
//   String? displayName;
//   String? photoURL;
//   bool isLoadingUser = true;
//   // Added for reorder toggle state
//   bool reorderEnabled = false;
//
//   // Preloaded social media links with their corresponding icons
//   final Map<String, IconData> socialMediaLinks = {
//     'facebook.com': FontAwesomeIcons.facebook,
//     'twitter.com': FontAwesomeIcons.twitter,
//     'instagram.com': FontAwesomeIcons.instagram,
//     'linkedin.com': FontAwesomeIcons.linkedin,
//     'youtube.com': FontAwesomeIcons.youtube,
//     'tiktok.com': FontAwesomeIcons.tiktok,
//     'whatsapp.com': FontAwesomeIcons.whatsapp,
//     'snapchat.com': FontAwesomeIcons.snapchat,
//     'pinterest.com': FontAwesomeIcons.pinterest,
//     'tumblr.com': FontAwesomeIcons.tumblr,
//     'flickr.com': FontAwesomeIcons.flickr,
//     'discord.com': FontAwesomeIcons.discord,
//     'reddit.com': FontAwesomeIcons.reddit,
//     'github.com': FontAwesomeIcons.github,
//     'spotify.com': FontAwesomeIcons.spotify,
//     'vimeo.com': FontAwesomeIcons.vimeo,
//     'google.com': FontAwesomeIcons.google,
//     'medium.com': FontAwesomeIcons.medium,
//     'behance.net': FontAwesomeIcons.behance,
//   };
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }
//
//   void _loadUserData() {
//     if (user != null) {
//       setState(() {
//         displayName = user!.displayName ?? 'User';
//         photoURL = user!.photoURL;
//         isLoadingUser = false;
//       });
//     }
//   }
//   /* ===================== STORAGE ===================== */
//   Future<void> _loadVlogs() async {
//     final prefs = await SharedPreferences.getInstance();
//     final data = prefs.getString('vlags');
//     if (data != null) {
//       final list = jsonDecode(data) as List;
//       setState(() {
//         vlogs = list.map((e) => Vlog.fromJson(e)).toList();
//       });
//     }
//   }
//
//   Future<void> _saveVlogs() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(
//       'vlags',
//       jsonEncode(vlogs.map((e) => e.toJson()).toList()),
//     );
//   }
//
//   /* ===================== URL HANDLING ===================== */
//   String formatUrl(String url) {
//     if (!url.startsWith('http://') && !url.startsWith('https://')) {
//       return 'https://$url';
//     }
//     return url;
//   }
//
//   Future<void> _openVlogUrl(String url) async {
//     final formattedUrl = formatUrl(url);
//     final uri = Uri.tryParse(formattedUrl);
//     if (uri == null) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(const SnackBar(content: Text("Invalid URL")));
//       return;
//     }
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, mode: LaunchMode.externalApplication);
//     } else {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(const SnackBar(content: Text("Cannot open URL")));
//     }
//   }
//
//   /* ===================== ICON DETECTION ===================== */
//   IconData getIconForUrl(String url) {
//     final lowerUrl = url.toLowerCase();
//     for (final socialMedia in socialMediaLinks.keys) {
//       if (lowerUrl.contains(socialMedia)) {
//         return socialMediaLinks[socialMedia]!; // Found matching icon
//       }
//     }
//     return FontAwesomeIcons.link; // fallback to link icon
//   }
//
//   /* ===================== ADD / EDIT ===================== */
//   void _showVlogDialog({Vlog? vlog, int? index}) {
//     final titleCtrl = TextEditingController(text: vlog?.title ?? '');
//     final urlCtrl = TextEditingController(text: vlog?.url ?? '');
//     String? selectedImagePath = vlog?.imagePath;
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) {
//         return StatefulBuilder(
//           builder: (context, setSheetState) {
//             return Padding(
//               padding: EdgeInsets.only(
//                   bottom: MediaQuery.of(context).viewInsets.bottom + 10),
//               child: Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).scaffoldBackgroundColor,
//                   borderRadius: const BorderRadius.vertical(
//                     top: Radius.circular(24),
//                   ),
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Text(
//                       vlog == null ? "Add Vlag" : "Edit Vlag",
//                       style: const TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold,
//                         fontFamily: 'YourFontName',
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 20),
//                     TextField(
//                       controller: titleCtrl,
//                       style: const TextStyle(
//                           fontSize: 16, fontFamily: 'YourFontName'),
//                       decoration: InputDecoration(
//                         labelText: "Title",
//                         labelStyle:
//                         const TextStyle(fontFamily: 'YourFontName'),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(color: Colors.grey),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 14),
//                     TextField(
//                       controller: urlCtrl,
//                       style: const TextStyle(
//                           fontSize: 16, fontFamily: 'YourFontName'),
//                       decoration: InputDecoration(
//                         labelText: "URL",
//                         labelStyle:
//                         const TextStyle(fontFamily: 'YourFontName'),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(color: Colors.grey),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     const Text(
//                       "Enter the full URL (including https://) ",
//                       style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey,
//                           fontFamily: 'YourFontName'),
//                     ),
//                     const SizedBox(height: 14),
//                     if (selectedImagePath != null)
//                       Stack(
//                         children: [
//                           Image.file(
//                             File(selectedImagePath!), // ✅ non-nullable
//                             width: 60,
//                             height: 60,
//                             fit: BoxFit.cover,
//                           ),
//                           Positioned(
//                             right: -6,
//                             top: -6,
//                             child: GestureDetector(
//                               onTap: () {
//                                 setSheetState(() {
//                                   selectedImagePath = null;
//                                 });
//                               },
//                               child: const CircleAvatar(
//                                 radius: 10,
//                                 backgroundColor: Colors.red,
//                                 child: Icon(Icons.close,
//                                     size: 12, color: Colors.white),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     const SizedBox(height: 20),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         SizedBox(
//                           width: 150,
//                           height: 60,
//                           child: ElevatedButton.icon(
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: greenColor,
//                               foregroundColor: Colors.black,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(14),
//                               ),
//                               textStyle: const TextStyle(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.bold,
//                                 fontFamily: 'YourFontName',
//                               ),
//                             ),
//                             onPressed: () {
//                               if (titleCtrl.text.isEmpty ||
//                                   urlCtrl.text.isEmpty) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                       content: Text("Fill all fields")),
//                                 );
//                                 return;
//                               }
//                               setState(() {
//                                 final newVlog = Vlog(
//                                   title: titleCtrl.text,
//                                   url: urlCtrl.text,
//                                   iconCode:
//                                   getIconForUrl(urlCtrl.text).codePoint,
//                                   imagePath: selectedImagePath,
//                                 );
//                                 if (index == null) {
//                                   vlogs.add(newVlog);
//                                 } else {
//                                   vlogs[index] = newVlog;
//                                 }
//                               });
//                               _saveVlogs();
//                               Navigator.pop(context);
//                             },
//                             icon: const Icon(Icons.add),
//                             label: const Text("Add"),
//                           ),
//                         ),
//                         const SizedBox(width: 16),
//                         SizedBox(
//                           width: 150,
//                           height: 60,
//                           child: ElevatedButton.icon(
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: greenColor,
//                               foregroundColor: Colors.black,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(14),
//                               ),
//                               textStyle: const TextStyle(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.bold,
//                                 fontFamily: 'YourFontName',
//                               ),
//                             ),
//                             onPressed: () {
//                               Navigator.pop(context);
//                             },
//                             icon: const Icon(Icons.close),
//                             label: const Text("Discard"),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 10),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   // Image picker dialogue box
//   void _showImageSourcePicker(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(29),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               const Padding(
//                 padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
//                 child: Text(
//                   "Choose source",
//                   style: TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   textAlign: TextAlign.left,
//                 ),
//               ),
//
//
//
//               InkWell(
//                 onTap: () {
//                   Navigator.pop(context);
//                   // camera logic
//                 },
//                 child: const Padding(
//                   padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
//                   child: Text(
//                     "Take picture",style: TextStyle(fontSize: 16),
//                     textAlign: TextAlign.left,
//                   ),
//                 ),
//               ),
//
//
//
//               InkWell(
//                 onTap: () {
//                   Navigator.pop(context);
//                   // gallery logic
//                 },
//                 child: const Padding(
//                   padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
//                   child: Text(
//                     "Pick from Gallery",style: TextStyle(fontSize: 16),
//                     textAlign: TextAlign.left,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   /// Bottom sheet function
//   void _showEditVlogBottomSheet(BuildContext context, Vlog vlog, int index) {
//     final TextEditingController titleController = TextEditingController(text: vlog.title);
//     final TextEditingController urlController = TextEditingController(text: vlog.url);
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             bottom: MediaQuery.of(context).viewInsets.bottom,
//             top: 20,
//             left: 20,
//             right: 20,
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text(
//                 'Edit Vlag',
//                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//               ),
//               const SizedBox(height: 16),
//               TextField(
//                 controller: titleController,
//                 decoration: InputDecoration(
//                   labelText: 'Title',
//                   border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
//                 ),
//               ),
//               const SizedBox(height: 19),
//               TextField(
//                 controller: urlController,
//                 decoration: InputDecoration(
//                   labelText: 'Link URL',
//                   hintText: 'Enter the full URL (including https://)',
//                   border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
//                 ),
//               ),
//               // const SizedBox(height: 24),
//
//
//               const Padding(
//                 padding: EdgeInsets.only(left: 15, top: 4),
//                 child: Align(
//                   alignment: Alignment.centerLeft, // Align text to the left
//                   child: Text(
//                     'Enter your full URL (including https://)',
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.grey,
//                     ),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: 24),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   // Cancel Button
//                   SizedBox(
//                     width: 150,
//                     height: 60,
//                     child: ElevatedButton.icon(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: greenColor,
//                         foregroundColor: Colors.black,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         textStyle: const TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           fontFamily: 'YourFontName',
//                         ),
//                       ),
//                       onPressed: () => Navigator.of(context).pop(),
//                       icon: const Icon(Icons.close),
//                       label: const Text("Cancel"),
//                     ),
//                   ),
//
//                   // Done Button
//                   SizedBox(
//                     width: 150,
//                     height: 60,
//                     child: ElevatedButton.icon(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: greenColor,
//                         foregroundColor: Colors.black,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         textStyle: const TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           fontFamily: 'YourFontName',
//                         ),
//                       ),
//                       onPressed: () {
//                         setState(() {
//                           // Replace the old Vlog with a new one
//                           vlogs[index] = Vlog(
//                             title: titleController.text,
//                             url: urlController.text,
//                             iconCode: vlog.iconCode,
//                             imagePath: vlog.imagePath,
//                           );
//                         });
//                         Navigator.of(context).pop();
//                       },
//                       icon: const Icon(Icons.check),
//                       label: const Text("Done"),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   void showChangeNicknameDialog(BuildContext context) {
//     // ✅ Use Firebase display name as initial text
//     final user = FirebaseAuth.instance.currentUser;
//     final TextEditingController controller =
//     TextEditingController(text: user?.displayName ?? "");
//     final FocusNode focusNode = FocusNode();
//
//     bool showError = false;
//
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return Dialog(
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     /// Title
//                     const Text(
//                       "Change nickname",
//                       style: TextStyle(
//                         fontSize: 22,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 19),
//
//                     /// TextField
//                     TextField(
//                       controller: controller,
//                       focusNode: focusNode,
//                       onChanged: (_) {
//                         if (showError) setState(() => showError = false);
//                       },
//                       decoration: InputDecoration(
//                         labelText: "Nickname",
//                         labelStyle: TextStyle(
//                           color: focusNode.hasFocus ? Colors.grey : Colors.black54,
//                         ),
//                         floatingLabelBehavior: FloatingLabelBehavior.auto,
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 14,
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(30),
//                           borderSide: const BorderSide(color: Colors.grey),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(30),
//                           borderSide: const BorderSide(color: Colors.grey),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     if (showError)
//                       const Padding(
//                         padding: EdgeInsets.only(left: 15),
//                         child: Text(
//                           'Nickname must not be empty',
//                           style: TextStyle(
//                             fontSize: 13,
//                             color: Colors.red,
//                           ),
//                         ),
//                       ),
//
//                     const SizedBox(height: 18),
//
//                     /// Buttons
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         TextButton(
//                           onPressed: () => Navigator.pop(context),
//                           child: const Text(
//                             "Cancel",
//                             style: TextStyle(color: Color(0xFF61BF7C)),
//                           ),
//                         ),
//                         TextButton(
//                           onPressed: () async {
//                             if (controller.text.trim().isEmpty) {
//                               setState(() => showError = true);
//                             } else {
//                               // ✅ Save updated nickname to Firebase
//                               if (user != null) {
//                                 await user.updateDisplayName(controller.text.trim());
//                                 await user.reload();
//                                 setState(() {}); // update UI
//                               }
//                               Navigator.pop(context);
//                             }
//                           },
//                           child: const Text(
//                             "Confirm",
//                             style: TextStyle(
//                               color: Color(0xFF61BF7C),
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     /// Fixed bottom area for spacing
//                     const SizedBox(height: 10),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//
//   String sloganText = "Slogan"; // Initial slogan text
//
//   void _showSloganDialog() {
//     final TextEditingController controller = TextEditingController(text: sloganText);
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(25),
//           ),
//           child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Padding(
//                     padding: EdgeInsets.only(left: 20),
//                     child: Text(
//                       'Slogan',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   TextField(
//                     controller: controller,
//                     autofocus: true,
//                     decoration: InputDecoration(
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(30),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(30),
//                         borderSide: BorderSide(color: Colors.grey),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(30),
//                         borderSide: BorderSide(color: Colors.grey),
//                       ),
//                       contentPadding: EdgeInsets.symmetric(
//                         vertical: 15,
//                         horizontal: 20,
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 15),
//
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: const Text(
//                           'Cancel',
//                           style: TextStyle(
//                             color: Color(0xFF61BF7C),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 20),
//                       TextButton(
//                         onPressed: () {
//                           setState(() {
//                             sloganText = controller.text.trim();
//                           });
//                           Navigator.pop(context);
//                         },
//                         child: const Text(
//                           'Save',
//                           style: TextStyle(
//                             color: Color(0xFF61BF7C),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               )
//
//           ),
//         );
//       },
//     );
//   }
//
//
//   void _showWebsiteDialog() {
//     final urlController = TextEditingController(text: "https://www.facebook.com");
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(25),
//           ),
//           child: Padding(
//               padding: const EdgeInsets.all(10),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Padding(
//                     padding: EdgeInsets.only(left: 15), // aligns with text after prefixIcon
//                     child: Text(
//                       'Website',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   TextField(
//                     controller: urlController,
//                     autofocus: true,
//                     decoration: InputDecoration(
//                       prefixIcon: const Icon(Icons.link),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(30),
//                         borderSide: const BorderSide(color: Colors.grey),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(30),
//                         borderSide: BorderSide(color: Colors.grey),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(30),
//                         borderSide: BorderSide(color: Colors.grey),
//                       ),
//                       contentPadding: const EdgeInsets.symmetric(
//                         vertical: 15,
//                         horizontal: 20,
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 6),
//
//                   const Padding(
//                     padding: EdgeInsets.only(left: 15),
//                     child: Text(
//                       'Enter your website URL',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Colors.grey,
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 15),
//
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: const Text(
//                           'Cancel',
//                           style: TextStyle(
//                             color: Color(0xFF61BF7C),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 20),
//                       TextButton(
//                         onPressed: () {
//                           final enteredUrl = urlController.text.trim();
//                           Navigator.pop(context);
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(content: Text('Saved URL: $enteredUrl')),
//                           );
//                         },
//                         child: const Text(
//                           'Save',
//                           style: TextStyle(
//                             color: Color(0xFF61BF7C),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               )
//
//           ),
//         );
//       },
//     );
//   }
//
//
//   /* ===================== MENU ===================== */
//   void _handleTopRightMenu(String value) {
//     switch (value) {
//       case 'logout':
//       // Sign out from Firebase
//         FirebaseAuth.instance.signOut().then((_) {
//           // Show logout confirmation
//           ScaffoldMessenger.of(context)
//               .showSnackBar(const SnackBar(content: Text("Logged out")));
//
//           // Navigate to the login screen (or any screen after logout)
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const LoginScreen()), // Replace with your login screen
//           );
//         }).catchError((e) {
//           ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text("Logout failed: $e")));
//         });
//         break;
//
//       case 'download':
//         _openVlogUrl("https://play.google.com/store/apps/details?id=com.example.app");
//         break;
//
//       case 'analytics':
//         _openVlogUrl("https://analytics.google.com");
//         break;
//
//       case 'delete':
//         ScaffoldMessenger.of(context)
//             .showSnackBar(const SnackBar(content: Text("Account data deleted")));
//         break;
//     }
//   }
//
//
//
//   /* ===================== UI ===================== */
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         titleSpacing: 0,
//         leadingWidth: 190,
//         leading: Padding(
//           padding: const EdgeInsets.only(left: 12, top: 10),
//           child: Container(
//             padding: const EdgeInsets.all(3), // 👈 IMPORTANT
//             decoration: BoxDecoration(
//               color: Colors.grey.shade200,
//               borderRadius: BorderRadius.circular(14),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 GestureDetector(
//                   onTap: () => setState(() => isEditMode = true),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: isEditMode ? greenColor : Colors.transparent,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Text(
//                       "EDIT",
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black,
//                       ),
//                     ),
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: () => setState(() => isEditMode = false),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: !isEditMode ? greenColor : Colors.transparent,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Text(
//                       "PREVIEW",
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//
//
//         actions: [
//           IconButton(
//             icon: widget.isDarkMode
//                 ? const Icon(Icons.dark_mode)
//                 : const Icon(Icons.light_mode),
//             onPressed: widget.onToggleTheme,
//           ),
//           IconButton(
//             icon: const Icon(Icons.share),
//             onPressed: () async {
//               final result = await Navigator.push<bool>(
//                 context,
//                 MaterialPageRoute(builder: (_) => const AttentionScreen()),
//               );
//
//               if (result == true) {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const ShareVlagScreen()),
//                 );
//               }
//             },
//           ),
//           PopupMenuButton<String>(
//             onSelected: _handleTopRightMenu,
//             itemBuilder: (_) => const [
//               PopupMenuItem(value: 'logout', child: Text("Logout")),
//               PopupMenuItem(value: 'download', child: Text("Download App")),
//               PopupMenuItem(value: 'analytics', child: Text("Detailed Analytics")),
//               PopupMenuItem(
//                   value: 'delete',
//                   child: Text("Delete Account Data",
//                       style: TextStyle(color: Colors.red))),
//             ],
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 30),
//         child: Column(
//           children: [
//             const SizedBox(height: 16),
//             Stack(
//               alignment: Alignment.bottomRight,
//               children: [
//                 // ✅ Replace hardcoded CircleAvatar
//
//                 CircleAvatar(
//                   radius: 45,
//                   backgroundColor: Colors.teal,
//                   backgroundImage: FirebaseAuth.instance.currentUser?.photoURL != null
//                       ? CachedNetworkImageProvider(
//                     FirebaseAuth.instance.currentUser!.photoURL!,
//                   )
//                       : null,
//                   onBackgroundImageError: (_, __) {
//                     print("Failed to load profile image");
//                   },
//                   child: FirebaseAuth.instance.currentUser?.photoURL == null
//                       ? Text(
//                     (FirebaseAuth.instance.currentUser?.displayName ?? 'U')
//                         .isNotEmpty
//                         ? FirebaseAuth.instance.currentUser!.displayName![0].toUpperCase()
//                         : 'U',
//                     style: const TextStyle(
//                       fontSize: 36,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   )
//                       : null,
//                 ),
//
//                 GestureDetector(
//                   onTap: () {
//                     _showImageSourcePicker(context);
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.all(5),
//                     decoration: const BoxDecoration(
//                       color: Color(0xFF61BF7C),
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(
//                       Icons.camera_alt,
//                       size: 14,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//
//             const SizedBox(height: 12),
//
// // ✅ Replace hardcoded display name
//             GestureDetector(
//               onTap: () {
//                 showChangeNicknameDialog(context);
//               },
//               child: Text(
//                 FirebaseAuth.instance.currentUser?.displayName ?? 'User',
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   decoration: TextDecoration.underline,
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 18),
//
//             // ✅ Only change: Earth icon moved below Sample text
//             Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 GestureDetector(
//                   onTap: _showSloganDialog, // Opens the editable dialog on tap
//                   child: Text(
//                     sloganText, // Displays the current slogan
//                     style: const TextStyle(
//                       fontSize: 14,
//                       color: Colors.black54,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 18),
//                 GestureDetector(
//                   onTap: () {
//                     _showWebsiteDialog();
//                   },
//                   child: const FaIcon(
//                     FontAwesomeIcons.globe,
//                     size: 30,
//                   ),
//                 ),
//               ],
//             ),
//
//             const SizedBox(height: 20), // space before the next row
//
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 GestureDetector(
//                   onTap: () {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('Help clicked')),
//                     );
//                   },
//                   child: GestureDetector(
//                     onTap: () {
//                       showDialog(
//                         context: context,
//                         builder: (context) => Dialog(
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: ConstrainedBox(
//                             constraints: BoxConstraints(
//                               maxWidth: 360,  // Wider popup width
//                               maxHeight: MediaQuery.of(context).size.height * 0.6, // Max height 60% screen
//                             ),
//                             child: Padding(
//                               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
//                               child: SingleChildScrollView(
//                                 child: Column(
//                                   mainAxisSize: MainAxisSize.min,
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     const Text(
//                                       'Help',
//                                       style: TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 22,  // bigger title
//                                       ),
//                                     ),
//                                     const SizedBox(height: 20),
//                                     const Text('• Tap the VLag to edit.', style: TextStyle(fontSize: 16)),
//                                     const SizedBox(height: 12),
//                                     const Text('• Swipe right to delete a VLag.', style: TextStyle(fontSize: 16)),
//                                     const SizedBox(height: 12),
//                                     const Text(
//                                       '• To reorder/rearrange the VLags, turn on the Reorder toggle button, then hold and drag a VLag to desired position.',
//                                       style: TextStyle(fontSize: 16),
//                                     ),
//                                     const SizedBox(height: 12),
//                                     const Text(
//                                       "• Once you're done, Switch to PREVIEW mode to test the link (optional). Then tap on Share to get your profile link.",
//                                       style: TextStyle(fontSize: 16),
//                                     ),
//                                     const SizedBox(height: 20),
//                                     const Text(
//                                       'Note: Changes are saved and synced automatically.',
//                                       style: TextStyle(
//                                         fontStyle: FontStyle.italic,
//                                         fontSize: 14,
//                                         color: Colors.teal,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 20),
//                                     Align(
//                                       alignment: Alignment.centerRight,
//                                       child: TextButton(
//                                         onPressed: () => Navigator.of(context).pop(),
//                                         child: const Text(
//                                           'Got it!',
//                                           style: TextStyle(
//                                             fontSize: 16,
//                                             color: Colors.teal,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                     child: Row(
//                       children: const [
//                         Icon(Icons.help_outline),
//                         SizedBox(width: 6),
//                         Text('Help'),
//                       ],
//                     ),
//                   ),
//
//                 ),
//                 const Spacer(),
//                 GestureDetector(
//                   onTap: () {
//                     setState(() {
//                       reorderEnabled = !reorderEnabled;
//                     });
//                   },
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Transform.scale(
//                         scale: 0.5,
//                         child: Container(
//                           width: 49,
//                           height: 32,
//                           padding: const EdgeInsets.all(5),
//                           decoration: BoxDecoration(
//                             color: reorderEnabled ? Color(0xFF61BF7C): Colors.white, // track background
//                             border: Border.all(color: Color(0xFF61BF7C), width: 3),   // outline when OFF
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: AnimatedAlign(
//                             duration: const Duration(milliseconds: 200),
//                             alignment: reorderEnabled ? Alignment.centerRight : Alignment.centerLeft,
//                             child: Container(
//                               width: 22,
//                               height: 22,
//                               decoration: BoxDecoration(
//                                 color: reorderEnabled ? Colors.white : Color(0xFF61BF7C), // thumb color
//                                 shape: BoxShape.circle,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       Transform.translate(
//                         offset: const Offset(-4, 0), // move text closer
//                         child: const Text(
//                           'Reorder',
//                           style: TextStyle(
//                             color: Color(0xFF61BF7C),
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//
//
//               ],
//             ),
//
//             //    const SizedBox(height: 20),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: vlogs.length + (isEditMode ? 1 : 0),
//                 itemBuilder: (context, i) {
//                   if (i == vlogs.length) {
//                     return Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 10),
//                       child: DottedBorder(
//                         color: Colors.grey,
//                         strokeWidth: 1.5,
//                         dashPattern: [6, 4],
//                         borderType: BorderType.RRect,
//                         radius: const Radius.circular(2),
//                         child: SizedBox(
//                           width: double.infinity,
//                           child: OutlinedButton.icon(
//                             onPressed: isEditMode ? () => _showVlogDialog() : null,
//                             style: OutlinedButton.styleFrom(
//                               side: BorderSide.none,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               alignment: Alignment.center,
//                               padding: const EdgeInsets.symmetric(vertical: 25),
//                               textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                             ),
//                             icon: const Icon(Icons.add, color: Colors.grey),
//                             label: const Text("Add Vlag", style: TextStyle(color: Colors.grey)),
//                           ),
//                         ),
//                       ),
//                     );
//                   }
//
//                   final vlog = vlogs[i];
//                   final icon = IconData(
//                     vlog.iconCode,
//                     fontFamily: 'FontAwesomeSolid',
//                     fontPackage: 'font_awesome_flutter',
//                   );
//
//                   return Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 10),
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: greenColor,
//                         foregroundColor: Colors.black,
//                         padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                       ),
//                       onPressed: () => _showVlogDialog(vlog: vlog, index: i),
//
//                       child: SizedBox(
//                         width: double.infinity, // button width
//                         child: Stack(
//                           alignment: Alignment.center,
//                           children: [
//                             // Centered text
//                             Text(
//                               vlog.title,
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.w700,
//                               ),
//                               textAlign: TextAlign.center,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//
//                             // Icon and/or image on the left
//                             Positioned(
//                               left: 0, // aligns left
//                               child: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   if (vlog.imagePath != null)
//                                     Padding(
//                                       padding: const EdgeInsets.only(right: 8),
//                                       child: SizedBox(
//                                         width: 40,
//                                         height: 40,
//                                         child: Image.file(
//                                           File(vlog.imagePath!),
//                                           fit: BoxFit.cover,
//                                         ),
//                                       ),
//                                     ),
//                                   FaIcon(
//                                     IconData(
//                                       vlog.iconCode,
//                                       fontFamily: 'FontAwesomeSolid',
//                                       fontPackage: 'font_awesome_flutter',
//                                     ),
//                                     size: 30,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             )
//
//           ],
//         ),
//       ),
//     );
//   }
// }
