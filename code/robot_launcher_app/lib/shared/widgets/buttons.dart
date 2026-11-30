import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/widgets/tab.dart';
import 'dividers.dart';

enum Mode { normal, selection }

enum _Mode { normal, selection, entry, bobble }

class GreenButton extends StatelessWidget {
  const GreenButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.iconPath,
    this.isDisabled = false,
    this.hasShadow = true,
    this.mode = .normal,
    this.hasBorder = false,
  });

  final String text;
  final VoidCallback onPressed;
  final String? iconPath;
  final bool isDisabled;
  final bool hasShadow;
  final Mode mode;
  final bool hasBorder;

  @override
  Widget build(BuildContext context) {
    return _ActionButton(
      onPressed: onPressed,
      isDisabled: isDisabled,
      backgroundColor: Palet.primaryAccent,
      disabledColor: Palet.disabled,
      shadowColor: hasShadow ? Palet.shadow : Colors.transparent,
      mode: switch (mode) {
        .normal => .normal,
        .selection => .selection,
      },
      isPathNull: iconPath == null,
      borderColor: hasBorder ? Palet.border : null,
      child: _ButtonContext(
        text: text,
        iconPath: iconPath,
        color: Palet.primaryText,
        mode: mode,
      ),
    );
  }
}

class GreenBobble extends StatelessWidget {
  const GreenBobble({
    super.key,
    required this.firstDesc,
    required this.secondDesc,
    required this.onPressed,
    this.isDisabled = false,
  });
  final String firstDesc;
  final String secondDesc;
  final VoidCallback onPressed;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return _ActionButton(
      onPressed: onPressed,
      backgroundColor: Palet.primaryAccent,
      disabledColor: Palet.disabled,
      shadowColor: Palet.shadow,
      isDisabled: false,
      mode: .bobble,
      child: _BobbleContext(
        firstDesc: firstDesc,
        secondDesc: secondDesc,
        contextColor: Palet.primaryText,
      ),
    );
  }
}

class RedButton extends StatelessWidget {
  const RedButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.iconPath,
    this.isDisabled = false,
    this.hasShadow = true,
    this.mode = .normal,
  });

  final String text;
  final VoidCallback onPressed;
  final String? iconPath;
  final bool isDisabled;
  final bool hasShadow;
  final Mode mode;

  @override
  Widget build(BuildContext context) {
    return _ActionButton(
      onPressed: onPressed,
      isDisabled: isDisabled,
      backgroundColor: Palet.error,
      disabledColor: Palet.disabled,
      shadowColor: hasShadow ? Palet.shadow : Colors.transparent,
      mode: switch (mode) {
        .normal => .normal,
        .selection => .selection,
      },
      isPathNull: iconPath == null,
      child: _ButtonContext(
        text: text,
        iconPath: iconPath,
        color: Colors.white,
        mode: mode,
      ),
    );
  }
}

class WhiteButton extends StatelessWidget {
  const WhiteButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.iconPath,
    this.isDisabled = false,
    this.hasShadow = true,
    this.mode = .normal,
  });

  final String text;
  final VoidCallback onPressed;
  final String? iconPath;
  final bool isDisabled;
  final bool hasShadow;
  final Mode mode;

  @override
  Widget build(BuildContext context) {
    return _ActionButton(
      onPressed: onPressed,
      isDisabled: isDisabled,
      backgroundColor: Colors.white,
      disabledColor: Palet.disabled,
      borderColor: Palet.border,
      shadowColor: hasShadow ? Palet.shadow : Colors.transparent,
      mode: switch (mode) {
        .normal => .normal,
        .selection => .selection,
      },
      isPathNull: iconPath == null,
      child: _ButtonContext(
        text: text,
        iconPath: iconPath,
        color: Palet.primaryText,
        mode: mode,
      ),
    );
  }
}

class WhiteEntry extends StatelessWidget {
  const WhiteEntry({
    super.key,
    required this.title,
    required this.firstDesc,
    required this.secondDesc,
    required this.onPressed,
    this.isDisabled = false,
  });
  final String title;
  final String firstDesc;
  final String secondDesc;
  final VoidCallback onPressed;
  final bool isDisabled;
  @override
  Widget build(BuildContext context) {
    return _ActionButton(
      mode: .entry,
      onPressed: onPressed,
      isDisabled: isDisabled,
      backgroundColor: Colors.white,
      disabledColor: Palet.disabled,
      borderColor: Palet.border,
      shadowColor: Palet.shadow,
      child: _EntryContext(
        title: title,
        firstDesc: firstDesc,
        secondDesc: secondDesc,
        contextColor: Palet.primaryText,
      ),
    );
  }
}

class WhiteBobble extends StatelessWidget {
  const WhiteBobble({
    super.key,
    required this.firstDesc,
    required this.secondDesc,
    required this.onPressed,
    this.isDisabled = false,
  });
  final String firstDesc;
  final String secondDesc;
  final VoidCallback onPressed;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return _ActionButton(
      onPressed: onPressed,
      backgroundColor: Colors.white,
      disabledColor: Palet.disabled,
      borderColor: Palet.border,
      shadowColor: Palet.shadow,
      isDisabled: false,
      mode: .bobble,
      child: _BobbleContext(
        firstDesc: firstDesc,
        secondDesc: secondDesc,
        contextColor: Palet.primaryText,
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.onPressed,
    required this.backgroundColor,
    required this.disabledColor,
    required this.isDisabled,
    this.borderColor,
    required this.shadowColor,
    required this.mode,
    required this.child,
    this.isPathNull = false,
  });

  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color disabledColor;
  final bool isDisabled;
  final Color shadowColor;
  final Color? borderColor;
  final _Mode mode;
  final Widget child;
  final bool isPathNull;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(Dimensions.buttonCurve);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        return Padding(
          padding: EdgeInsets.symmetric(vertical: Dimensions.buttonPadding),
          child: Container(
            width: mode != .bobble
                ? maxWidth * Dimensions.buttonWidthFactor
                : null,
            height: switch (mode) {
              .normal => Dimensions.buttonNormalHeight,
              .selection => isPathNull ? 50 : Dimensions.buttonSelectionHeight,
              .entry => Dimensions.buttonEntryHeight,
              .bobble => null,
            },

            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: isDisabled
                  ? null
                  : [
                      BoxShadow(
                        color: shadowColor,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                elevation: 0,
                backgroundColor: isDisabled ? disabledColor : backgroundColor,
                shape: RoundedRectangleBorder(
                  borderRadius: borderRadius,
                  side: borderColor == null
                      ? BorderSide.none
                      : BorderSide(color: borderColor!),
                ),
              ),
              onPressed: isDisabled ? null : onPressed,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

const double bobbleVerticalPadding = 5;
const double bobbleHorizonPadding = 5;
const double bobbleFontSize = 12.5;

class _BobbleContext extends StatelessWidget {
  const _BobbleContext({
    required this.firstDesc,
    required this.secondDesc,
    required this.contextColor,
  });

  final String firstDesc;
  final String secondDesc;
  final Color contextColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: bobbleVerticalPadding,
        horizontal: horizontalPadding,
      ),
      child: Column(
        mainAxisSize: .min,
        children: [
          Text(
            firstDesc,
            style: TextStyle(
              color: contextColor,
              fontWeight: .bold,
              fontSize: bobbleFontSize,
            ),
          ),
          Text(
            secondDesc,
            style: TextStyle(
              color: contextColor,
              fontWeight: .bold,
              fontSize: bobbleFontSize,
            ),
          ),
        ],
      ),
    );
  }
}

const constColor = Color(0xFF4F6F8F);

class _EntryContext extends StatelessWidget {
  const _EntryContext({
    required this.title,
    required this.firstDesc,
    required this.secondDesc,
    required this.contextColor,
  });
  final String title;
  final String firstDesc;
  final String secondDesc;
  final Color contextColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.buttonEntryVerticPadding,
        horizontal: Dimensions.buttonEntryHorizonPadding,
      ), ///////////////////// ATTENTION
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: Dimensions.buttonEntryTitleSize,
              color: contextColor,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                firstDesc,
                style: TextStyle(
                  color: constColor,
                  fontSize: Dimensions.buttonEntryDescSize,
                ),
              ),
              Text(
                secondDesc,
                style: TextStyle(
                  color: constColor,
                  fontSize: Dimensions.buttonEntryDescSize,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ButtonContext extends StatelessWidget {
  const _ButtonContext({
    required this.text,
    required this.iconPath,
    required this.color,
    required this.mode,
  });

  final String text;
  final String? iconPath;
  final Color color;
  final Mode mode;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Dimensions.buttonContextSize,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: mode == .selection ? 5 : 0),
        child: Flex(
          direction: mode == .normal ? .horizontal : .vertical,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            if (iconPath != null)
              SvgPicture.asset(
                iconPath!,
                height: mode == .selection ? Dimensions.buttonSvgHeight : null,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: switch (mode) {
                  .normal => FontWeight.bold,
                  .selection => iconPath == null ?
                    FontWeight.bold : FontWeight.normal,
                },
                fontSize: switch (mode) {
                  .normal => Dimensions.buttonNormalFontSize,
                  .selection => iconPath == null ?
                    Dimensions.buttonNormalFontSize : Dimensions.buttonSelectionFontSize,
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SelectionMother extends StatelessWidget {
  const SelectionMother({
    super.key,
    required this.children,
    required this.selectedIndex,
    required this.onToggle,
    this.isDisabled = false,
  });

  final List<SelectionOption> children;
  final int selectedIndex;
  final ValueChanged<int> onToggle;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) EmptyDivider(isVertical: true),
              children[i].buildOption(
                index: i,
                selectedIndex: selectedIndex,
                onToggle: onToggle,
                isDisabled: isDisabled,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class SelectionOption extends StatelessWidget {
  const SelectionOption({
    super.key,
    required this.text,
    this.iconPath,
  });

  final String text;
  final String? iconPath;

  Widget buildOption({
    required int index,
    required int selectedIndex,
    required ValueChanged<int> onToggle,
    required bool isDisabled,
  }) {
    return _SelectionButton(
      text: text,
      iconPath: iconPath,
      isSelected: index == selectedIndex,
      onPressed: () => onToggle(index),
      isDisabled: isDisabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class _SelectionButton extends StatelessWidget {
  const _SelectionButton({
    required this.text,
    required this.isSelected,
    required this.onPressed,
    required this.iconPath,
    this.isDisabled = false,
  });
  final String text;
  final bool isSelected;
  final VoidCallback onPressed;
  final String? iconPath;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: isSelected || isDisabled
          ? GreenButton(
              text: text,
              isDisabled: isDisabled,
              onPressed: onPressed,
              hasShadow: false,
              mode: .selection,
              iconPath: iconPath,
            )
          : WhiteButton(
              text: text,
              isDisabled: isDisabled,
              onPressed: onPressed,
              hasShadow: false,
              mode: .selection,
              iconPath: iconPath,
            ),
    );
  }
}
