import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Feedback independent of ink visibility on opaque artwork and gradients.
/// Transform only the paint layer, keeping the hit target and layout stable.
class BrandInteraction extends StatefulWidget {
  const BrandInteraction({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = 22,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final bool? selected;

  @override
  State<BrandInteraction> createState() => _BrandInteractionState();
}

class _BrandInteractionState extends State<BrandInteraction> {
  bool _hover = false;
  bool _pressed = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final animate = !MediaQuery.disableAnimationsOf(context) && enabled;
    final radius = BorderRadius.circular(widget.radius);
    return Semantics(
      button: true,
      selected: widget.selected,
      enabled: enabled,
      child: InkWell(
        borderRadius: radius,
        onTap: widget.onTap,
        onHover: (value) => setState(() => _hover = value),
        onFocusChange: (value) => setState(() => _focus = value),
        onHighlightChanged: (value) => setState(() => _pressed = value),
        child: AnimatedScale(
          duration: AppMotion.duration(context, _pressed ? 85 : 155),
          curve: Curves.easeOutCubic,
          scale: animate && _pressed ? 0.976 : 1,
          child: AnimatedSlide(
            duration: AppMotion.duration(context),
            curve: Curves.easeOutCubic,
            offset: animate && _hover && !_pressed
                ? const Offset(0, -0.012)
                : Offset.zero,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: !enabled
                    ? const Color(0x60FFFFFF)
                    : _pressed
                    ? const Color(0x16240430)
                    : _hover
                    ? const Color(0x0DAD0065)
                    : null,
                border: _focus
                    ? Border.all(color: AppColors.royalBlue, width: 2)
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
