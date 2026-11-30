
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/subscription_provider.dart';
// import 'pro_screen.dart';

// ======================================================
// GLOWHABIT PRO PAYMENT SCREEN
//
// This page displays the checkout interface.
//
// IMPORTANT:
// This is a payment simulation for the group project.
// It does not process actual bank or card transactions.
// ======================================================

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() =>
      _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {

  // ====================================================
  // 1. COLOUR SETTINGS
  // Change these colours to modify the UI appearance.
  // ====================================================

  static const Color darkPurple = Color(0xFF1E1236);
  static const Color purple = Color(0xFF321A5E);
  static const Color gold = Color(0xFFE6C36B);
  static const Color lightGold = Color(0xFFFFE6A3);


  // ====================================================
  // 2. PAYMENT METHOD
  //
  // The default payment method is Debit/Credit Card.
  // Add more methods here if needed.
  // ====================================================

  String selectedPayment = 'Debit/Credit Card';


  // ====================================================
  // 3. PAYMENT METHOD SELECTION
  //
  // Users can choose their preferred payment method.
  // ====================================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFF170D28),

      // TOP APP BAR
      appBar: AppBar(
        title: const Text('Checkout'),

        backgroundColor: darkPurple,
        foregroundColor: Colors.white,

        elevation: 0,
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              // ==========================================
              // 4. PAGE TITLE
              // ==========================================

              const Text(
                'Subscribe to GlowHabit Pro',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Complete your subscription details below.',

                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 25),


              // ==========================================
              // 5. SUBSCRIPTION SUMMARY CARD
              //
              // Change the price here if necessary.
              // ==========================================

              Container(

                width: double.infinity,

                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(

                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF65452B),
                      Color(0xFF342039),
                    ],
                  ),

                  borderRadius: BorderRadius.circular(18),

                  border: Border.all(
                    color: gold,
                    width: 1.2,
                  ),
                ),

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    const Text(
                      'GlowHabit Pro Membership',

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // MONTHLY PRICE
                    const Text(
                      'RM6.90 / month',

                      style: TextStyle(
                        color: lightGold,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Divider(
                      color: Colors.white30,
                    ),

                    // SUBSCRIPTION FEATURES
                    _summaryRow(
                      'Smart Skin Analysis',
                    ),

                    _summaryRow(
                      'Personalized Ingredient Guide',
                    ),

                    _summaryRow(
                      'Printable Diagnostic PDF',
                    ),

                    const SizedBox(height: 12),

                    // TOTAL PRICE
                    const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,

                      children: [

                        Text(
                          'Total Today',

                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          'RM6.90',

                          style: TextStyle(
                            color: lightGold,
                            fontWeight: FontWeight.bold,
                            fontSize: 19,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),


              // ==========================================
              // 6. PAYMENT METHOD TITLE
              // ==========================================

              const Text(
                'Payment Method',

                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              const SizedBox(height: 15),


              // ==========================================
              // 7. PAYMENT OPTIONS
              //
              // Change the labels or add more options here.
              // ==========================================

              _paymentOption(
                title: 'Debit/Credit Card',
                subtitle: 'Visa / Mastercard',
                icon: Icons.credit_card,
              ),

              _paymentOption(
                title: 'Online Banking',
                subtitle: 'FPX Bank Transfer',
                icon: Icons.account_balance,
              ),

              _paymentOption(
                title: 'E-Wallet',
                subtitle: 'Digital Wallet',
                icon: Icons.account_balance_wallet,
              ),

              const SizedBox(height: 25),


              // ==========================================
              // 8. PAYMENT DISCLAIMER
              // ==========================================

              const Text(
                'This checkout is a demonstration interface. '
                'No actual payment or financial information '
                'is collected.',

                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  height: 1.5,
                ),

                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 22),


              // ==========================================
              // 9. CONFIRM SUBSCRIPTION BUTTON
              //
              // Calls Provider to simulate successful
              // subscription activation.
              // ==========================================

              SizedBox(

                width: double.infinity,
                height: 55,

                child: ElevatedButton(

                  onPressed: () {
                    _confirmSubscription();
                  },

                  style: ElevatedButton.styleFrom(

                    backgroundColor: gold,
                    foregroundColor: darkPurple,

                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                  ),

                  child: const Text(
                    'CONFIRM SUBSCRIPTION – RM6.90',

                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }


  // ====================================================
  // 10. PAYMENT OPTION WIDGET
  //
  // Reusable widget for displaying payment methods.
  // ====================================================

  Widget _paymentOption({

    required String title,
    required String subtitle,
    required IconData icon,

  }) {

    // Check whether this option is selected.
    final isSelected = selectedPayment == title;

    return GestureDetector(

      onTap: () {

        // Update the selected payment method.
        setState(() {
          selectedPayment = title;
        });
      },

      child: Container(

        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.all(15),

        decoration: BoxDecoration(

          color: const Color(0xFF261845),

          borderRadius: BorderRadius.circular(13),

          border: Border.all(

            color: isSelected
                ? gold
                : Colors.white24,

            width: isSelected ? 1.5 : 1,
          ),
        ),

        child: Row(

          children: [

            Icon(
              icon,
              color: gold,
              size: 26,
            ),

            const SizedBox(width: 13),

            Expanded(

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    title,

                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,

                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            // Selected payment method indicator.
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,

              color: isSelected
                  ? gold
                  : Colors.white54,
            ),
          ],
        ),
      ),
    );
  }


  // ====================================================
  // 11. SUBSCRIPTION SUMMARY ROW
  // Reusable feature display.
  // ====================================================

  static Widget _summaryRow(String title) {

    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(

        children: [

          const Icon(
            Icons.check_circle,
            color: lightGold,
            size: 17,
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              title,

              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }


  // ====================================================
  // 12. CONFIRM SUBSCRIPTION
  //
  // Simulates successful payment.
  // Does NOT charge the selected payment method.
  // ====================================================

  void _confirmSubscription() {

    // Ask the user to confirm before activating Pro.
    showDialog(

      context: context,

      builder: (dialogContext) {

        return AlertDialog(

          title: const Text(
            'Confirm Subscription',
          ),

          content: Text(
            'You selected $selectedPayment.\n\n'
            'This is a demonstration only. '
            'No real payment will be processed.',
          ),

          actions: [

            // CANCEL BUTTON
            TextButton(

              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text('Cancel'),
            ),

            // CONFIRM BUTTON
            ElevatedButton(

              onPressed: () {

                // Activate Pro using Provider.
                context
                    .read<SubscriptionProvider>()
                    .activateDemoSubscription();

                // Close confirmation dialog.
                Navigator.pop(dialogContext);

                // Return to the Pro screen.
                Navigator.pop(context);

                // Show successful activation message.
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Welcome to GlowHabit Pro!',
                    ),
                    backgroundColor: Color(0xFF356C49),
                  ),
                );
              },

              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }
}
