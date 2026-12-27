import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/settings/settings.dart';
import '../../../manager/manager.dart';
import 'saved_city_card.dart';
import 'swipe_to_delete.dart';

/// Computers have a mouse, so they get a delete button instead of the swipe.
bool get _hasMouse => const {
  TargetPlatform.windows,
  TargetPlatform.macOS,
  TargetPlatform.linux,
}.contains(defaultTargetPlatform);

class SavedCitiesList extends StatelessWidget {
  const SavedCitiesList({super.key, required this.onCityChosen});

  /// Called after a city is chosen (the screen closes itself here).
  final VoidCallback onCityChosen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CitiesCubit, CitiesState>(
      builder: (context, state) {
        final canRemove = state.saved.length > 1;
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: state.saved.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) return _ListHeader(showHint: canRemove && !_hasMouse);

            final city = state.saved[index - 1];
            final isSelected = city == state.selected;

            // The selected city cannot be removed, so it is not swipeable.
            final card = SwipeToDelete(
              key: ValueKey('${city.latitude},${city.longitude}'),
              enabled: canRemove && !isSelected && !_hasMouse,
              onDelete: () => context.read<CitiesCubit>().remove(city),
              child: SavedCityCard(
                city: city,
                weather: state.weather[city],
                selected: isSelected,
                onTap: () async {
                  final settings = context.read<SettingsCubit>();
                  final chosen = context.read<CitiesCubit>().choose(city);
                  onCityChosen();
                  // A city picked by hand replaces "Use current location".
                  await chosen;
                  settings.disableCurrentLocation();
                },
              ),
            );
            if (!_hasMouse || !canRemove || isSelected) return card;
            return _HoverDelete(
              key: ValueKey(city),
              onDelete: () => context.read<CitiesCubit>().remove(city),
              child: card,
            );
          },
        );
      },
    );
  }
}

/// Shows a delete button on the card under the mouse.
class _HoverDelete extends StatefulWidget {
  const _HoverDelete({super.key, required this.child, required this.onDelete});

  final Widget child;
  final VoidCallback onDelete;

  @override
  State<_HoverDelete> createState() => _HoverDeleteState();
}

class _HoverDeleteState extends State<_HoverDelete> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: Stack(
      children: [
        widget.child,
        if (_hovered)
          PositionedDirectional(
            top: 12,
            end: 26,
            child: IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: widget.onDelete,
              icon: const Icon(Icons.close_rounded, size: 18),
              color: Colors.white,
              style: IconButton.styleFrom(
                backgroundColor: const Color(0x66000000),
              ),
            ),
          ),
      ],
    ),
  );
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.showHint});
  final bool showHint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(26, 0, 26, 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          context.l10n.savedCities,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        if (showHint)
          Text(
            context.l10n.swipeToRemove,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: .55),
            ),
          ),
      ],
    ),
  );
}
