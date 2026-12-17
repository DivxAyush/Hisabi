import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design/icons.dart';
import '../../design/tokens.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const faqs = [
      (
        'Ek saath kai udhar kaise likhein?',
        'Customer ke baad "+ Udhar diya" kholein, rakam daalein aur "Save aur agla" dabayein. Har tap ek alag entry banata hai aur turant jodta hai.',
      ),
      (
        'Galat entry kaise sudhaarein?',
        'Entry par tap karke "Sudhaarein" ya "Entry reverse karein" chunein. Purana hisaab aur badlaav dono history mein surakshit rehte hain.',
      ),
      (
        'Customer ka poora hisaab clear hone par kahan dikhta hai?',
        'Zero baaki hote hi customer "Settled" list mein chala jaata hai. Uski poori history wahan hamesha milti hai, aur naya udhar likhne par woh phir se khul jaata hai.',
      ),
      (
        'Sync aur Backup mein kya farq hai?',
        'Sync phone ke badlaav server par bhejta hai. Backup ek alag encrypted copy banata hai. Excel/PDF sirf dekhne aur share karne ke liye hain; phone badalne ke liye Restore use karein.',
      ),
      (
        'Privacy summary',
        'Aapka ledger phone par encrypted SQLite database mein rehta hai. Cloud sync sirf verified owner number ke baad chalu hota hai. Koi auto-message ya ad nahi hai.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(HisabiIcons.back)),
        title: const Text('Help, privacy & About'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  Image.asset('assets/brand/hisabi-logo.png', height: 48),
                  const SizedBox(height: 6),
                  const Text('Version 1.0.0 · Apni Dukaan. Apna Hisaab.', style: HisabiType.label),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final (q, a) in faqs)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  leading: const Icon(HisabiIcons.help, color: HisabiColors.brand),
                  title: Text(q, style: HisabiType.rowName),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Text(a, style: HisabiType.body),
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
