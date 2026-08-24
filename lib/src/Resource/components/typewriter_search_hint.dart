import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vezzie_ecom/src/Resource/color/colors.dart';

class TypewriterSearchHint extends StatefulWidget {
  final List<String> keywords;
  final String prefix;
  final TextStyle? textStyle;
  final TextStyle? highlightStyle;

  const TypewriterSearchHint({
    super.key,
    this.prefix = "Search for ",
    this.keywords = const [
      '"groceries"',
      '"snacks & chips"',
      '"cold drinks & juice"',
      '"bikaneri namkeen"',
      '"dairy & bread"',
      '"biscuits & package food"',
      '"atta, rice & oil"',
      '"sweet cravings"',
      '"fruits & vegetables"',
    ],
    this.textStyle,
    this.highlightStyle,
  });

  @override
  State<TypewriterSearchHint> createState() => _TypewriterSearchHintState();
}

class _TypewriterSearchHintState extends State<TypewriterSearchHint> {
  int _itemIndex = 0;
  int _charIndex = 0;
  bool _isDeleting = false;
  bool _showCursor = true;
  String _currentText = "";
  Timer? _typeTimer;
  Timer? _cursorTimer;

  @override
  void initState() {
    super.initState();
    _startCursorBlink();
    _startTypewriter();
  }

  void _startCursorBlink() {
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {
          _showCursor = !_showCursor;
        });
      }
    });
  }

  void _startTypewriter() {
    _scheduleNextStep();
  }

  void _scheduleNextStep() {
    if (!mounted) return;

    final currentKeyword = widget.keywords[_itemIndex];
    int delayMs = 90;

    if (!_isDeleting) {
      if (_charIndex < currentKeyword.length) {
        _charIndex++;
        _currentText = currentKeyword.substring(0, _charIndex);
        delayMs = 80;
      } else {
        // Keyword finished typing, pause before deleting
        _isDeleting = true;
        delayMs = 1500;
      }
    } else {
      if (_charIndex > 0) {
        _charIndex--;
        _currentText = currentKeyword.substring(0, _charIndex);
        delayMs = 45;
      } else {
        // Keyword finished deleting, pause before typing next keyword
        _isDeleting = false;
        _itemIndex = (_itemIndex + 1) % widget.keywords.length;
        delayMs = 300;
      }
    }

    if (mounted) {
      setState(() {});
    }

    _typeTimer = Timer(Duration(milliseconds: delayMs), _scheduleNextStep);
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _cursorTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = widget.textStyle ??
        const TextStyle(
          color: Color(0xFF333333),
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        );

    final highlight = widget.highlightStyle ??
        const TextStyle(
          color: Color(0xFF111111),
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(widget.prefix, style: baseStyle),
        Flexible(
          child: Text(
            _currentText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: highlight,
          ),
        ),
        AnimatedOpacity(
          opacity: _showCursor ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 150),
          child: const Text(
            "|",
            style: TextStyle(
              color: AppColors.buttonColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
