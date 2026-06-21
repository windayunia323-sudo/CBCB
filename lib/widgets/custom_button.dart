import 'package:flutter/material.dart';

class custombutton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final List<Color>? gradient;
  final Color? color;

  const custombutton({
    super.key,
    required this.text,
    required this.onPressed,
    this.gradient,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 45,
        width: double.infinity,
        decoration: BoxDecoration(
          color: color,
          gradient: gradient != null ? LinearGradient(colors: gradient!) : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(text, style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
