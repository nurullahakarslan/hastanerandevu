import 'package:flutter/material.dart';

class StepLayout extends StatelessWidget {
  final Widget child;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSubmit;
  final bool isFirst;
  final bool isLast;

  const StepLayout({
    super.key,
    required this.child,
    this.onNext,
    this.onBack,
    this.onSubmit,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: child,
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!isFirst) ...[
                Expanded(
                  child: ElevatedButton(
                    key: const ValueKey('btn_geri'),
                    onPressed: onBack,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade200,
                      foregroundColor: Colors.black87,
                    ),
                    child: const Text('Geri'),
                  ),
                ),
                const SizedBox(width: 16),
              ] else
                const SizedBox.shrink(),
              Expanded(
                child: !isLast
                  ? ElevatedButton(
                      key: const ValueKey('btn_ileri'),
                      onPressed: onNext,
                      child: const Text('İleri Yön »'),
                    )
                  : ElevatedButton(
                      key: const ValueKey('btn_onayla'),
                      onPressed: onSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                      ),
                      child: const Text('Onayla'),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
