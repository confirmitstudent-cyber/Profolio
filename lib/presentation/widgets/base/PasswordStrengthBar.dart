
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:liyana_mart/core/theme/app_theme.dart';


class PasswordStrengthBar extends StatefulWidget {
  final TextEditingController password;
  const PasswordStrengthBar({required this.password});

  @override
  State<PasswordStrengthBar> createState() => _PasswordStrengthBarState();
}

class _PasswordStrengthBarState extends State<PasswordStrengthBar> {
  int _strength = 0;
  String _label = '';

  @override
  void initState() {
    super.initState();
    widget.password.addListener(_evaluate);
  }

  @override
  void dispose() {
    widget.password.removeListener(_evaluate);
    super.dispose();
  }

  void _evaluate() {
    final p = widget.password.text;
    int score = 0;
    if (p.length >= 8)                            score++;
    if (RegExp(r'[A-Z]').hasMatch(p))             score++;
    if (RegExp(r'[0-9]').hasMatch(p))             score++;
    if (RegExp(r'[!@#\$&*~%^()]').hasMatch(p))   score++;

    setState(() {
      _strength = score;
      _label = ['', 'Weak', 'Fair', 'Good', 'Strong'][score];
    });
  }

  Color get _color {
    switch (_strength) {
      case 1: return AppColors.error;
      case 2: return AppColors.warning;
      case 3: return AppColors.gold;
      case 4: return AppColors.success;
      default: return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.password.text.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          children: List.generate(4, (i) => Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
              decoration: BoxDecoration(
                color: i < _strength ? _color : AppColors.navyBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          )),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              _label,
              style: TextStyle(
                color: _color, fontSize: 11,
                fontWeight: FontWeight.w600, fontFamily: 'Sora'),
            ),
          ],
        ),
      ],
    );
  }
}