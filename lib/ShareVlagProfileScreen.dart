import 'package:flutter/material.dart';





class AttentionScreen extends StatefulWidget {
  const AttentionScreen({super.key});

  @override
  State<AttentionScreen> createState() => _AttentionScreenState();
}

class _AttentionScreenState extends State<AttentionScreen> {
  bool c1 = false;
  bool c2 = false;
  bool c3 = false;
  bool c4 = false;

  bool get allChecked => c1 && c2 && c3 && c4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              /// Shield Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 40,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "Attention",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                "To ensure safety for all users and visitors, please make sure your Vlag profile adhere to the following conditions. Failure to do so may result in content or account ban.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 25),

              _policyItem(
                value: c1,
                onChanged: (v) => setState(() => c1 = v!),
                title: "No nudity, pornographic materials",
                desc:
                "We don't allow the sharing or publishing of content depicting nudity, graphic sex acts, or other sexually explicit material.",
              ),

              _policyItem(
                value: c2,
                onChanged: (v) => setState(() => c2 = v!),
                title:
                "No promotes for hate, violence or illegal/offensive activities",
                desc:
                "Users may not share content that promotes hate or violence towards other groups.",
              ),

              _policyItem(
                value: c3,
                onChanged: (v) => setState(() => c3 = v!),
                title: "No spam, malware or 'phishing'",
                desc:
                "We do not allow spamming, viruses, pop-ups, malware or fake login systems.",
              ),

              _policyItem(
                value: c4,
                onChanged: (v) => setState(() => c4 = v!),
                title: "No sharing of private and confidential information",
                desc:
                "We do not allow posting of personal and confidential information.",
              ),

              const Spacer(),

              Row(
                mainAxisAlignment: MainAxisAlignment.end, // push all buttons to the right
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Back",
                      style: TextStyle(
                        color: Color(0xFF61BF7C),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 18), // small spacing if you want minimal gap
                  SizedBox(
                    width: 130,
                    height: 60,
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
                          if (states.contains(MaterialState.disabled)) return Colors.grey.shade300;
                          return Color(0xFF61BF7C);
                        }),
                        foregroundColor: MaterialStateProperty.resolveWith<Color>((states) {
                          if (states.contains(MaterialState.disabled)) return Colors.grey.shade600;
                          return Colors.black;
                        }),
                        shape: MaterialStateProperty.all(
                          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        elevation: MaterialStateProperty.resolveWith<double>((states) {
                          if (states.contains(MaterialState.disabled)) return 0;
                          return 2;
                        }),
                        textStyle: MaterialStateProperty.all(
                          const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'YourFontName',
                          ),
                        ),
                        padding: MaterialStateProperty.all(EdgeInsets.zero),
                      ),
                      onPressed: allChecked ? () => Navigator.pop(context, true) : null,
                      child: const Text("Continue"),
                    ),
                  ),
                ],
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _policyItem({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String title,
    required String desc,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(desc,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          Checkbox(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
