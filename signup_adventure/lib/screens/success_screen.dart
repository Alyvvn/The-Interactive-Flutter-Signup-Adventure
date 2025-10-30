import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key, required this.name, required this.avatarIcon, required this.badges});

  final String name;
  final IconData avatarIcon;
  final List<String> badges;

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2))
      ..play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome!')),
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                emissionFrequency: 0.07,
                numberOfParticles: 25,
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.deepPurple.shade50,
                    child: Icon(widget.avatarIcon, color: Colors.deepPurple, size: 40),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Hooray, ${widget.name}!',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Your adventure begins now.'),
                  const SizedBox(height: 16),
                  if (widget.badges.isNotEmpty) ...<Widget>[
                    const Text('Achievements'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.badges
                          .map((String b) => Chip(
                                label: Text(b),
                                avatar: const Icon(Icons.military_tech_rounded, size: 18),
                              ))
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst),
                    style: FilledButton.styleFrom(backgroundColor: Colors.deepPurple),
                    child: const Text('Back to Start'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


