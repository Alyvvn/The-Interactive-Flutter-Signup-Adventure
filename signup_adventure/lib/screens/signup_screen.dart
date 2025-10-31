import 'package:flutter/material.dart';
import 'success_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with TickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  int? _selectedAvatarIndex;
  late AnimationController _bounceController;

  // avatar set using icons 
  final List<IconData> _avatars = <IconData>[
    Icons.rocket_launch_rounded,
    Icons.sports_esports_rounded,
    Icons.pets_rounded,
    Icons.emoji_people_rounded,
    Icons.auto_awesome_rounded,
  ];

  // Progress milestone flags
  bool _reached25 = false;
  bool _reached50 = false;
  bool _reached75 = false;
  bool _reached100 = false;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0.95,
      upperBound: 1.0,
    )..value = 1.0;

    _nameController.addListener(_onFormChanged);
    _emailController.addListener(_onFormChanged);
    _passwordController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _bounceController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onFormChanged() {
    setState(() {
      _handleMilestones();
    });
  }

  // Calculate how many fields are completed for progress
  int _numCompletedFields() {
    int count = 0;
    if (_nameController.text.trim().isNotEmpty) count++;
    if (_isValidEmail(_emailController.text.trim())) count++;
    if (_passwordStrength() >= 0.6) count++; // consider strong enough
    if (_selectedAvatarIndex != null) count++;
    return count;
  }

  double _progressPercent() {
    return _numCompletedFields() / 4.0;
  }

  // Password strength 0..1
  double _passwordStrength() {
    final String password = _passwordController.text;
    int score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return (score / 5).clamp(0, 1).toDouble();
  }

  Color _strengthColor(double s) {
    if (s < 0.3) return Colors.red;
    if (s < 0.6) return Colors.orange;
    if (s < 0.8) return Colors.lightGreen;
    return Colors.green;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^.+@.+\..+$').hasMatch(email);
  }

  List<String> _computeBadges() {
    final List<String> badges = <String>[];
    if (_passwordStrength() >= 0.8) {
      badges.add('Strong Password Master');
    }
    final TimeOfDay now = TimeOfDay.now();
    if (now.hour < 12) {
      badges.add('The Early Bird Special');
    }
    if (_numCompletedFields() == 4) {
      badges.add('Profile Completer');
    }
    return badges;
  }

  void _handleMilestones() {
    final int percent = (_progressPercent() * 100).round();
    void show(String msg) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            duration: const Duration(milliseconds: 900),
          ),
        );

    if (!_reached25 && percent >= 25) {
      _reached25 = true;
      show('Great start!');
      _playBounce();
    }
    if (!_reached50 && percent >= 50) {
      _reached50 = true;
      show('Halfway there!');
      _playBounce();
    }
    if (!_reached75 && percent >= 75) {
      _reached75 = true;
      show('Almost done!');
      _playBounce();
    }
    if (!_reached100 && percent >= 100) {
      _reached100 = true;
      show('Ready for adventure!');
      _playBounce();
    }
  }

  Future<void> _playBounce() async {
    try {
      await _bounceController.reverse();
    } finally {
      await _bounceController.forward();
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedAvatarIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose an avatar to continue')),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SuccessScreen(
          name: _nameController.text.trim(),
          avatarIcon: _avatars[_selectedAvatarIndex!],
          badges: _computeBadges(),
        ),
      ),
    );
  }

  InputDecoration _decorate(String label, FocusNode node) {
    final bool active = node.hasFocus;
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.deepPurple, width: 2),
      ),
      filled: active,
      fillColor: active ? Colors.deepPurple.shade50 : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double strength = _passwordStrength();
    final double progress = _progressPercent();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Signup'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ScaleTransition(
            scale: _bounceController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _ProgressTracker(progress: progress),
                const SizedBox(height: 16),
                Form(
                  key: _formKey,
                  child: Column(
                    children: <Widget>[
                      TextFormField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_emailFocus),
                        decoration: _decorate('Name', _nameFocus).copyWith(
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        validator: (String? v) =>
                            (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        focusNode: _emailFocus,
                        onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_passwordFocus),
                        decoration: _decorate('Email', _emailFocus).copyWith(
                          prefixIcon: const Icon(Icons.email_outlined),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (String? v) =>
                            (v == null || !_isValidEmail(v.trim())) ? 'Enter a valid email' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        onFieldSubmitted: (_) => _passwordFocus.unfocus(),
                        decoration: _decorate('Password', _passwordFocus).copyWith(
                          prefixIcon: const Icon(Icons.lock_outline),
                        ),
                        obscureText: true,
                        validator: (String? v) =>
                            (v == null || v.length < 6) ? 'Min 6 characters' : null,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: LinearProgressIndicator(
                              value: strength,
                              color: _strengthColor(strength),
                              backgroundColor: Colors.grey.shade200,
                              minHeight: 8,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${(strength * 100).round()}%'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Choose your avatar'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: List<Widget>.generate(_avatars.length, (int index) {
                    final bool selected = _selectedAvatarIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedAvatarIndex = index;
                          _handleMilestones();
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? Colors.deepPurple : Colors.grey.shade300,
                            width: selected ? 3 : 1,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 26,
                          backgroundColor: selected ? Colors.deepPurple.shade50 : Colors.grey.shade100,
                          child: Icon(
                            _avatars[index],
                            color: selected ? Colors.deepPurple : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _computeBadges()
                      .map((String b) => Chip(
                            label: Text(b),
                            avatar: const Icon(Icons.military_tech_rounded, size: 18),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressTracker extends StatelessWidget {
  const _ProgressTracker({required this.progress});

  final double progress; // 0.0..1.0

  @override
  Widget build(BuildContext context) {
    final int percent = (progress * 100).round();
    String message = '';
    if (percent >= 100) {
      message = 'Ready for adventure!';
    } else if (percent >= 75) {
      message = 'Almost done!';
    } else if (percent >= 50) {
      message = 'Halfway there!';
    } else if (percent >= 25) {
      message = 'Great start!';
    } else {
      message = 'Let\'s begin!';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            const Text('Adventure Progress'),
            Text('$percent%'),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            color: Colors.deepPurple,
            backgroundColor: Colors.deepPurple.shade50,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            const Icon(Icons.emoji_events_rounded, color: Colors.amber, size: 18),
            const SizedBox(width: 6),
            Text(message),
          ],
        ),
      ],
    );
  }
}