import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
            ),
            child: Center(
              child: Text(
                "ꯃꯌꯦꯛ ꯁꯟꯅꯕꯥ",
                style: TextStyle(
                  fontSize: 24,
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // ⭐ Share
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text("Share App"),
            onTap: () {
              // ignore: deprecated_member_use
              Share.share(
                "Try this Meitei Kids Learning App! 🎉\nDownload now:\nhttps://play.google.com/store/apps/details?id=com.yourcompany.yourapp",
              );
            },
          ),

          // ⭐ About
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text("About"),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: "ꯃꯌꯦꯛ ꯁꯟꯅꯕꯥ",
                applicationVersion: "1.0.0",
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      "This is a simple and fun learning app designed for young children "
                      "to learn Meitei letters and words through interactive games.\n\n"
                      "The app focuses on clean UI, smooth experience, and child-friendly "
                      "interactions, making learning enjoyable and easy.\n\n"
                      "It is proudly developed by a passionate developer from Manipur, "
                      "with the aim of helping kids learn the Meitei language in an "
                      "engaging and modern way.\n\n"
                      "More features and improvements will continue to be added to make "
                      "the learning experience even better.",
                      textAlign: TextAlign.left,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
