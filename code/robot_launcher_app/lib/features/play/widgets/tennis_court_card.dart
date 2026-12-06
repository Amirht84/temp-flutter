
import 'package:flutter/material.dart';
import 'package:robot_launcher_app/features/play/scenario_builder_view_model.dart';
import 'package:robot_launcher_app/features/play/scenario_model.dart';
import 'package:robot_launcher_app/features/play/widgets/auto_view_model.dart';
import 'package:robot_launcher_app/shared/constants/themes.dart';
import 'package:robot_launcher_app/shared/widgets/card.dart';
import 'package:tennis_court/tennis_court.dart';

class TennisCourtCard extends StatefulWidget {
  const TennisCourtCard({
    super.key,
    this.isDisabled = false,
    this.viewModel,
    required this.autoViewModel,
  });

  final ScenarioBuilderViewModel? viewModel;
  final bool isDisabled;
  final AutoViewModel autoViewModel;

  @override
  State<TennisCourtCard> createState() => _TennisCourtCardState();
}

class _TennisCourtCardState extends State<TennisCourtCard> {
  int? _selectedZone;
  int? _lastSyncedZone;

  @override
  void initState() {
    super.initState();

    widget.viewModel?.addListener(_onScenarioChanged);

    _syncFromScenario();
  }

  @override
  void didUpdateWidget(covariant TennisCourtCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel?.removeListener(_onScenarioChanged);
      widget.viewModel?.addListener(_onScenarioChanged);

      _syncFromScenario();
    }

    if (oldWidget.autoViewModel != widget.autoViewModel) {
      _lastSyncedZone = null;
      _syncCurrentZone();
    }
  }

  void _syncFromScenario() {
    final shot = widget.viewModel?.shot;

    if (shot is AutoShot) {
      _selectedZone = shot.zone;
      _syncCurrentZone();
    } else if (widget.viewModel == null) {
      _syncCurrentZone();
    }
  }

  void _onScenarioChanged() {
    final shot = widget.viewModel?.shot;

    if (shot is! AutoShot) return;

    setState(() {
      _selectedZone = shot.zone;
    });

    _syncCurrentZone();
  }

  void _syncCurrentZone() {
    final zone = widget.viewModel != null
        ? (widget.viewModel!.shot as AutoShot?)?.zone
        : _selectedZone;

    if (zone == null || zone == _lastSyncedZone) return;

    _lastSyncedZone = zone;
    widget.autoViewModel.selectZone(zone);
  }

  void _onZoneSelected(int? zone) {
    if (widget.isDisabled || zone == null) return;

    if (widget.viewModel != null) {
      widget.viewModel!.editAutoShot(zone: zone);
    } else {
      setState(() {
        _selectedZone = zone;
      });

      _syncCurrentZone();
    }
  }

  @override
  void dispose() {
    widget.viewModel?.removeListener(_onScenarioChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedZone = widget.viewModel != null
        ? (widget.viewModel!.shot as AutoShot?)?.zone
        : _selectedZone;

    return AppCard(
      child: TennisCourt(
        selectedId: selectedZone,
        padding: const EdgeInsets.all(15),
        borderRadius: BorderRadius.circular(
          Dimensions.circularRadius,
        ),
        colors: widget.isDisabled
            ? TennisCourtColors(
                court: Palet.disabled,
                selected: Colors.transparent,
              )
            : TennisCourtColors(),
        onToggleSelection: widget.isDisabled
            ? null
            : _onZoneSelected,
      ),
    );
  }
}
