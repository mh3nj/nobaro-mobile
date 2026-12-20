import 'dart:async';
import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/pixel_pet_widgets.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/pixel_pets.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/sound_manager.dart';
import '../../data/session_state.dart';

class PixelPetScreen extends StatefulWidget {
  const PixelPetScreen({super.key});

  @override
  State<PixelPetScreen> createState() => _PixelPetScreenState();
}

class _PixelPetScreenState extends State<PixelPetScreen> {
  final SessionState _session = SessionState();
  Timer? _tickTimer;
  int _tick = 0;
  int _reactTick = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    _tickTimer = Timer.periodic(const Duration(milliseconds: 320), (_) {
      if (mounted) setState(() => _tick++);
    });
  }

  Future<void> _load() async {
    await _session.initialize();
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }

  Future<void> _patch({
    bool? petEnabled,
    String? petType,
    int? petSize,
    int? petSpeed,
  }) async {
    await _session.updatePlayer((p) {
      if (petEnabled != null) p.petEnabled = petEnabled;
      if (petType != null) p.petType = petType;
      if (petSize != null) p.petSize = petSize;
      if (petSpeed != null) p.petSpeed = petSpeed;
    });
    if (mounted) setState(() {});
  }

  void _cheer() {
    final petType = _session.player.petType;
    SoundManager.playPetChirp(petType);
    setState(() => _reactTick++);
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final title = Strings.t('pet_studio_title');
    if (_loading) {
      return RetroModal(title: title, child: const RetroLoading());
    }
    final player = _session.player;
    final petEnabled = player.petEnabled;
    final petType = player.petType;
    final petSize = player.petSize;
    final petSpeed = player.petSpeed;
    final speedNames = Strings.t('pet_speed_names').split(',');
    final speedLabel = (petSpeed >= 0 && petSpeed < speedNames.length)
        ? speedNames[petSpeed]
        : '$petSpeed';
    const sizeLabels = ['XS', 'S', 'M', 'L', 'XL'];

    return RetroModal(
      title: title,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: RetroCheckbox(
                    value: petEnabled,
                    label: Strings.t('pet_enabled_label'),
                    onChanged: (v) => _patch(petEnabled: v),
                  ),
                ),
                RetroButton(
                  label: Strings.t('pet_cheer_btn'),
                  primary: true,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  onTap: _cheer,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: p.bgEdit,
                border: Border.all(color: p.border),
              ),
              child: petEnabled
                  ? PixelPetRoamer(
                      petType: petType,
                      petSize: petSize,
                      petSpeed: petSpeed,
                      reactionSignal: _reactTick,
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        '[${Strings.t('pet_off')}]',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              '[ ${Strings.t('pet_type_label')} ]',
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: p.accent,
              ),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 210,
                mainAxisExtent: 62,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: PixelPets.all.length,
              itemBuilder: (context, i) {
                final def = PixelPets.all[i];
                final active = petType == def.id;
                return GestureDetector(
                  onTap: () {
                    _patch(petType: def.id, petEnabled: true);
                    SoundManager.playPetChirp(def.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: active ? p.bgBtnSel : p.bgEdit,
                      border: Border.all(color: active ? p.accent : p.border),
                    ),
                    child: Row(
                      children: [
                        PixelPetSprite(
                          petType: def.id,
                          palette: p,
                          pixelScale: 3,
                          frameIdx: _tick,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            Strings.t(def.nameKey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: kMono,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: active ? p.accent : p.fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.border)),
              ),
              child: Column(
                children: [
                  _sliderRow(
                    p,
                    label: '${Strings.t('pet_size_label')}:',
                    valueLabel: '${sizeLabels[(petSize - 1).clamp(0, 4)]} ($petSize/5)',
                    value: petSize.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    onChanged: (v) => _patch(petSize: v.round()),
                    onMinus: () => _patch(petSize: (petSize - 1).clamp(1, 5)),
                    onPlus: () => _patch(petSize: (petSize + 1).clamp(1, 5)),
                  ),
                  const SizedBox(height: 12),
                  _sliderRow(
                    p,
                    label: '${Strings.t('pet_speed_label')}:',
                    valueLabel: '$speedLabel ($petSpeed/5)',
                    value: petSpeed.toDouble(),
                    min: 0,
                    max: 5,
                    divisions: 5,
                    onChanged: (v) => _patch(petSpeed: v.round()),
                    onMinus: () => _patch(petSpeed: (petSpeed - 1).clamp(0, 5)),
                    onPlus: () => _patch(petSpeed: (petSpeed + 1).clamp(0, 5)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: RetroButton(
                label: Strings.t('close'),
                primary: true,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sliderRow(
    DesktopColors p, {
    required String label,
    required String valueLabel,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim)),
            const Spacer(),
            Text(
              valueLabel,
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: p.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            GestureDetector(
              onTap: onMinus,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(
                  color: p.bgBtn,
                  border: Border.all(color: p.border),
                ),
                child: Text('-', style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fg)),
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  activeTrackColor: p.accent,
                  inactiveTrackColor: p.bgEdit,
                  thumbColor: p.accent,
                  overlayColor: p.accent.withValues(alpha: 0.15),
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              ),
            ),
            GestureDetector(
              onTap: onPlus,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(
                  color: p.bgBtn,
                  border: Border.all(color: p.border),
                ),
                child: Text('+', style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fg)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
