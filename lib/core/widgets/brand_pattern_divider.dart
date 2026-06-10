import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Horizontal brand pattern strip used as a section divider between home
/// content blocks. Two variants match the official Visit Sharqia UI:
///
/// - [BrandPatternDivider.teal]  — teal crenellation bar (path2.svg)
/// - [BrandPatternDivider.band]  — dark-blue band with rosette row (path8.svg)
/// - [BrandPatternDivider.full]  — full composition: teal + blue + rosettes (path3.svg)
class BrandPatternDivider extends StatelessWidget {
  const BrandPatternDivider._({
    required String asset,
    required double height,
    this.color,
  })  : _asset = asset,
        _height = height;

  factory BrandPatternDivider.teal({Color? color}) => BrandPatternDivider._(
        asset: 'assets/images/patterns/path2.svg',
        height: 62,
        color: color,
      );

  factory BrandPatternDivider.band({Color? color}) => BrandPatternDivider._(
        asset: 'assets/images/patterns/path8.svg',
        height: 69,
        color: color,
      );

  factory BrandPatternDivider.full({Color? color}) => BrandPatternDivider._(
        asset: 'assets/images/patterns/path3.svg',
        height: 69,
        color: color,
      );

  final String _asset;
  final double _height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: _height,
      child: SvgPicture.asset(
        _asset,
        fit: BoxFit.cover,
        width: double.infinity,
        colorFilter: color != null
            ? ColorFilter.mode(color!, BlendMode.srcIn)
            : null,
      ),
    );
  }
}

/// A single rosette ornament from the Visit Sharqia brand asset set.
/// Use [RosetteOrnament.filled] (path4.svg) or [RosetteOrnament.outlined] (path6.svg).
class RosetteOrnament extends StatelessWidget {
  const RosetteOrnament._({
    required String asset,
    required this.size,
    this.color,
  }) : _asset = asset;

  factory RosetteOrnament.filled({double size = 60, Color? color}) =>
      RosetteOrnament._(
        asset: 'assets/images/patterns/path4.svg',
        size: size,
        color: color,
      );

  factory RosetteOrnament.outlined({double size = 60, Color? color}) =>
      RosetteOrnament._(
        asset: 'assets/images/patterns/path6.svg',
        size: size,
        color: color,
      );

  final String _asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      _asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      colorFilter: color != null
          ? ColorFilter.mode(color!, BlendMode.srcIn)
          : null,
    );
  }
}

/// The Sharqia Arch ornament (path26.svg), displayed in the footer area.
class SharqiaArchOrnament extends StatelessWidget {
  const SharqiaArchOrnament({super.key, this.size = 80, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/images/patterns/path26.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
      colorFilter: color != null
          ? ColorFilter.mode(color!, BlendMode.srcIn)
          : null,
    );
  }
}
