import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsPrivacyText extends StatefulWidget {
  const TermsPrivacyText({super.key});

  @override
  State<TermsPrivacyText> createState() => _TermsPrivacyTextState();
}

class _TermsPrivacyTextState extends State<TermsPrivacyText> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _showPolicySheet(
            title: 'Terms of Service',
            sections: const [
              (
                heading: '1. Acceptance of Terms',
                body:
                    'By creating an account or using the Riderzz mobile application, you agree to be bound by these Terms of Service and all applicable local laws and regulations.',
              ),
              (
                heading: '2. Booking & Delivery Services',
                body:
                    'Riderzz connects customers with independent drivers for goods transport and delivery. Customers must provide accurate pickup, drop-off, and package details. Prohibited, hazardous, or illegal items are strictly not permitted.',
              ),
              (
                heading: '3. Payments & Wallet',
                body:
                    'Fares are calculated based on vehicle type, distance, and applicable charges. Wallet balances and withdrawals are subject to verification and standard processing timelines.',
              ),
              (
                heading: '4. Account Security',
                body:
                    'You are responsible for maintaining the confidentiality of your login credentials and OTPs. Notify Riderzz support immediately if you suspect unauthorized access.',
              ),
              (
                heading: '5. Cancellations & Support',
                body:
                    'Cancellation policies may apply once a driver is assigned. For disputes or assistance, please raise a ticket through the Help & Support section in the app.',
              ),
            ],
          );

    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _showPolicySheet(
            title: 'Privacy Policy',
            sections: const [
              (
                heading: '1. Information We Collect',
                body:
                    'We collect your name, phone number, email address, location data during active bookings, and payment/bank details needed to process rides, wallet transactions, and payouts.',
              ),
              (
                heading: '2. How We Use Your Data',
                body:
                    'Your information is used to verify your account via OTP, match bookings with nearby drivers, provide real-time trip tracking, send booking notifications, and improve app reliability.',
              ),
              (
                heading: '3. Location & Notifications',
                body:
                    'Location permissions enable accurate pickup/drop-off selection and live trip updates. Push notifications alert you about booking status, OTPs, and support responses.',
              ),
              (
                heading: '4. Data Sharing & Security',
                body:
                    'We do not sell your personal data. Limited trip details are shared with your assigned driver solely to fulfill your booking. All sensitive tokens and data are transmitted securely.',
              ),
              (
                heading: '5. Contact Us',
                body:
                    'If you have questions about your privacy or wish to request account updates, please reach out via the Help & Support section inside the Riderzz app.',
              ),
            ],
          );
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  void _showPolicySheet({
    required String title,
    required List<({String heading, String body})> sections,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF121214),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetCtx),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Color(0xFF64748B),
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        itemCount: sections.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (_, index) {
                          final section = sections[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                section.heading,
                                style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF121214),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                section.body,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  color: const Color(0xFF475569),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(sheetCtx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC62E42),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            'I Understand',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: 'By continuing you agree to our ',
        children: [
          TextSpan(
            text: 'Terms of Service',
            recognizer: _termsRecognizer,
            style: GoogleFonts.outfit(
              color: const Color(0xFFAE1220),
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
          const TextSpan(text: ' & '),
          TextSpan(
            text: 'Privacy Policy',
            recognizer: _privacyRecognizer,
            style: GoogleFonts.outfit(
              color: const Color(0xFFAE1220),
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      style: GoogleFonts.outfit(
        fontSize: 11.5,
        color: const Color(0xFF6C6F79),
        height: 1.6,
      ),
    );
  }
}
