
import 'package:flutter/material.dart';

class DiagnosticHistoryScreen extends StatelessWidget {
  const DiagnosticHistoryScreen({super.key});

  static const Color background = Color(0xFF170D28);
  static const Color purple = Color(0xFF321A5E);
  static const Color cardColor = Color(0xFF23143E);
  static const Color accent = Color(0xFFB1A0D8);
  static const Color gold = Color(0xFFE6C36B);


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: background,

      appBar: AppBar(

        title: const Text(
          'Diagnostic History',
        ),

        backgroundColor: purple,
        foregroundColor: Colors.white,

        elevation: 0,
      ),

      body: SafeArea(

        child: Padding(

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              const Text(
                'Your Skin Journey',

                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Keep track of your previous skin analysis and monitor your skincare progress.',

                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 25),

              Row(

                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                children: [

                  const Text(
                    'Previous Analysis',

                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // Number of records.
                  // Currently zero because the actual
                  // diagnostic database is not connected.
                  Container(

                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),

                    decoration: BoxDecoration(
                      color: purple,
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: const Text(
                      '0 Records',

                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Expanded(

                child: Center(

                  child: Container(

                    width: double.infinity,

                    padding: const EdgeInsets.all(25),

                    decoration: BoxDecoration(

                      color: cardColor,

                      borderRadius: BorderRadius.circular(20),

                      border: Border.all(
                        color: Colors.white12,
                      ),
                    ),

                    child: Column(

                      mainAxisSize: MainAxisSize.min,

                      children: [

                        Container(

                          width: 85,
                          height: 85,

                          decoration: BoxDecoration(

                            color: purple,

                            shape: BoxShape.circle,
                          ),

                          child: const Icon(
                            Icons.history,
                            color: gold,
                            size: 45,
                          ),
                        ),

                        const SizedBox(height: 22),


                        // Empty state title.
                        const Text(
                          'No Diagnostic History Yet',

                          textAlign: TextAlign.center,

                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Your completed skin analysis results will appear here. Start your skincare journey by completing your first skin assessment.',

                          textAlign: TextAlign.center,

                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 22),

                        Container(

                          padding: const EdgeInsets.all(12),

                          decoration: BoxDecoration(
                            color: purple.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(12),
                          ),

                          child: const Row(

                            children: [

                              Icon(
                                Icons.info_outline,
                                color: accent,
                                size: 18,
                              ),

                              SizedBox(width: 10),

                              Expanded(
                                child: Text(
                                  'Your analysis records will be saved here once the diagnostic module is connected.',

                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 11,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
