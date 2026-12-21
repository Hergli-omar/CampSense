import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/common_strings.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../user/user_api.dart';
import '../models/place.dart';
import '../models/trip.dart';
import '../providers/transport_provider.dart';
import '../services/geo_utils.dart';
import '../services/trip_format.dart';
import '../transport_strings.dart';
import '../widgets/transport_ui.dart';

/// Maquettes « Transport · créer un trajet » (trip == null) et
/// « Transport · modifier un trajet ».
class TripFormScreen extends StatefulWidget {
  final Trip? trip;
  const TripFormScreen({super.key, this.trip});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  Place? _from;
  Place? _to;
  late DateTime _departure;
  late final TextEditingController _seats;
  late final TextEditingController _price;
  late final TextEditingController _meeting;
  late final TextEditingController _outing;
  late final TextEditingController _notes;
  List<String> _passengerNames = [];
  bool _saving = false;
  bool _locating = false;
  String? _fromError;
  String? _toError;
  String? _dateError;

  Trip? get _orig => widget.trip;
  bool get _isEdit => _orig != null;

  @override
  void initState() {
    super.initState();
    final t = _orig;
    _type = t?.type ?? TripType.offer;
    if (t != null) {
      _from = Place(t.fromName, t.fromLat, t.fromLng);
      _to = Place(t.toName, t.toLat, t.toLng, isCampSpot: true);
    }
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _departure = t?.departure ??
        DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 7, 45);
    _seats = TextEditingController(text: '${t?.seats ?? 3}');
    _price = TextEditingController(text: t == null ? '' : _fmtNum(t.price));
    _meeting = TextEditingController(text: t?.meetingPoint ?? '');
    _outing = TextEditingController(text: t?.outingName ?? '');
    _notes = TextEditingController(text: t?.notes ?? '');

    if (t?.id != null) {
      context.read<TransportProvider>().getReservations(t!.id!).then((r) {
        if (mounted) {
          setState(() => _passengerNames = r.map((e) => e.passengerName.split(' ').first).toList());
        }
      });
    }
  }

  static String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString().replaceAll('.', ',');

  @override
  void dispose() {
    _seats.dispose();
    _price.dispose();
    _meeting.dispose();
    _outing.dispose();
    _notes.dispose();
    super.dispose();
  }

  int get _seatsValue => int.tryParse(_seats.text.trim()) ?? 0;
  double get _priceValue =>
      double.tryParse(_price.text.trim().replaceAll(',', '.')) ?? 0;

  // ------------------------------------------------------------ actions

  Future<void> _useMyPosition() async {
    setState(() => _locating = true);
    final pos = await context.read<TransportProvider>().locateMe();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (pos != null) {
        final near = GeoUtils.nearestPlace(pos.lat, pos.lng);
        _from = Place(near.name, pos.lat, pos.lng);
        _fromError = null;
      }
    });
    if (pos == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(TransportStrings.gpsUnavailable)),
      );
    }
  }

  Future<void> _pickPlace({required bool isFrom}) async {
    final c = context.colors;
    final places = isFrom
        ? TransportPlaces.all
        : [
            ...TransportPlaces.all.where((p) => p.isCampSpot),
            ...TransportPlaces.all.where((p) => !p.isCampSpot),
          ];
    final picked = await showModalBottomSheet<Place>(
      context: context,
      backgroundColor: c.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (ctx, scroll) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: c.cardBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  isFrom ? TransportStrings.fromLabel : TransportStrings.toLabel,
                  style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: c.title),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                itemCount: places.length,
                itemBuilder: (ctx, i) {
                  final p = places[i];
                  return ListTile(
                    leading: IconSquare(
                      p.isCampSpot ? Icons.forest_outlined : Icons.location_city_outlined,
                      size: 36,
                    ),
                    title: Text(p.name, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                    onTap: () => Navigator.of(ctx).pop(p),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _from = picked;
          _fromError = null;
        } else {
          _to = picked;
          _toError = null;
        }
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _departure.isBefore(now) ? now : _departure,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (d != null) {
      setState(() {
        _departure = DateTime(d.year, d.month, d.day, _departure.hour, _departure.minute);
        _dateError = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_departure),
    );
    if (t != null) {
      setState(() => _departure =
          DateTime(_departure.year, _departure.month, _departure.day, t.hour, t.minute));
    }
  }

  Future<void> _submit(int? userId, String userName) async {
    setState(() {
      _fromError = _from == null ? TransportStrings.errorChoosePlace : null;
      _toError = _to == null
          ? TransportStrings.errorChoosePlace
          : (_from != null && _from!.lat == _to!.lat && _from!.lng == _to!.lng)
              ? TransportStrings.errorSamePlace
              : null;
      _dateError = (!_isEdit && _departure.isBefore(DateTime.now()))
          ? TransportStrings.errorPast
          : null;
    });
    final formOk = _formKey.currentState!.validate();
    if (!formOk || _fromError != null || _toError != null || _dateError != null) return;

    setState(() => _saving = true);
    final provider = context.read<TransportProvider>();
    final nowIso = DateTime.now().toIso8601String();
    final base = _orig;
    final trip = Trip(
      id: base?.id,
      userId: base?.userId ?? userId ?? 0,
      ownerName: base?.ownerName ?? userName,
      type: _type,
      fromName: _from!.name,
      fromLat: _from!.lat,
      fromLng: _from!.lng,
      toName: _to!.name,
      toLat: _to!.lat,
      toLng: _to!.lng,
      meetingPoint: _meeting.text.trim(),
      departureAt: _departure.toIso8601String(),
      seats: _seatsValue,
      price: _priceValue,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      outingName: _outing.text.trim().isEmpty ? null : _outing.text.trim(),
      driverLat: base?.driverLat,
      driverLng: base?.driverLng,
      driverUpdatedAt: base?.driverUpdatedAt,
      createdAt: base?.createdAt ?? nowIso,
      updatedAt: nowIso,
    );
    final ok = await provider.saveTrip(trip, currentUserId: userId);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? CommonStrings.errorGeneric)),
      );
    }
  }

  /// Encart de la maquette « modifier » : « 07 h 45 → 08 h 00 · 3 → 4 places ».
  Widget _changesNote() {
    final o = _orig!;
    final changes = <String>[];
    final od = o.departure;
    if (od.year != _departure.year || od.month != _departure.month || od.day != _departure.day) {
      changes.add('${TripFormat.date(od)} → ${TripFormat.date(_departure)}');
    }
    if (od.hour != _departure.hour || od.minute != _departure.minute) {
      changes.add('${TripFormat.time(od)} → ${TripFormat.time(_departure)}');
    }
    if (_seatsValue != o.seats && _seatsValue > 0) {
      changes.add('${o.seats} → $_seatsValue ${TransportStrings.placesLeft.split(' ').first}');
    }
    if (_priceValue != o.price) {
      changes.add('${GeoUtils.formatPrice(o.price)} → ${GeoUtils.formatPrice(_priceValue)}');
    }
    final who = _passengerNames.isEmpty
        ? TransportStrings.noPassengersYet
        : '${TripFormat.names(_passengerNames)} ${TransportStrings.passengersInformed}';
    return InfoNote(
      title: changes.isEmpty ? TransportStrings.noChangesTitle : TransportStrings.changesTitle,
      body: changes.isEmpty ? who : '${changes.join(' · ')}. $who',
    );
  }

  // ------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final userId = context.currentUserId;
    final userName = context.currentUser?.fullName ?? '';
    final owner = _orig?.ownerName ?? userName;
    final isOffer = _type == TripType.offer;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              TransportHeader(
                title: _isEdit ? TransportStrings.editTitle : TransportStrings.createTitle,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  TagChip(
                    '${isOffer ? TransportStrings.driverChip : TransportStrings.requesterChip} · $owner',
                  ),
                  const Spacer(),
                  _TypeToggle(
                    isOffer: isOffer,
                    onChanged: (offer) => setState(
                      () => _type = offer ? TripType.offer : TripType.request,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              TPicker(
                label: TransportStrings.fromLabel,
                value: _from?.name,
                placeholder: TransportStrings.chooseCity,
                errorText: _fromError,
                onTap: () => _pickPlace(isFrom: true),
                trailing: IconButton(
                  tooltip: TransportStrings.useMyPosition,
                  visualDensity: VisualDensity.compact,
                  onPressed: _locating ? null : _useMyPosition,
                  icon: _locating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.my_location_rounded, size: 18, color: c.primary),
                ),
              ),
              const SizedBox(height: 14),
              TField(
                label: TransportStrings.meetingLabel,
                controller: _meeting,
                hint: TransportStrings.meetingHint,
                validator: (v) => (v == null || v.trim().length < 3)
                    ? CommonStrings.errorFieldRequired
                    : null,
              ),
              const SizedBox(height: 14),
              TPicker(
                label: TransportStrings.toLabel,
                value: _to?.name,
                placeholder: TransportStrings.chooseCamp,
                errorText: _toError,
                trailingIcon: Icons.keyboard_arrow_down_rounded,
                onTap: () => _pickPlace(isFrom: false),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TPicker(
                      label: TransportStrings.dateLabel,
                      value: TripFormat.date(_departure),
                      errorText: _dateError,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TPicker(
                      label: TransportStrings.timeLabel,
                      value: TripFormat.time(_departure),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TField(
                      label: isOffer
                          ? TransportStrings.seatsLabel
                          : TransportStrings.seatsWantedLabel,
                      controller: _seats,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        return (n == null || n < 1 || n > 8) ? TransportStrings.errorSeats : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TField(
                      label: TransportStrings.priceLabel,
                      controller: _price,
                      hint: '0',
                      suffix: '${TransportStrings.currency} ${TransportStrings.perPerson}',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final t = (v ?? '').trim().replaceAll(',', '.');
                        if (t.isEmpty) return null;
                        final n = double.tryParse(t);
                        return (n == null || n < 0 || n > 1000) ? TransportStrings.errorPrice : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TField(
                label: TransportStrings.outingLabel,
                controller: _outing,
                hint: TransportStrings.outingHint,
              ),
              const SizedBox(height: 14),
              TField(
                label: TransportStrings.infoLabel,
                controller: _notes,
                hint: TransportStrings.infoHint,
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              if (_isEdit)
                _changesNote()
              else
                const InfoNote(
                  title: TransportStrings.gpsNoteTitle,
                  body: TransportStrings.gpsNoteBody,
                ),
              const SizedBox(height: 20),
              CsButtonPrimary(
                label: _isEdit ? TransportStrings.saveEdit : TransportStrings.publish,
                isLoading: _saving,
                onPressed: () => _submit(userId, userName),
              ),
              const SizedBox(height: 12),
              CsButtonSecondary(
                label: _isEdit ? TransportStrings.cancelEdit : TransportStrings.cancelCreate,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Petit sélecteur « Je propose / Je cherche » (Create : proposer ou demander).
class _TypeToggle extends StatelessWidget {
  final bool isOffer;
  final ValueChanged<bool> onChanged;
  const _TypeToggle({required this.isOffer, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget seg(String label, bool selected, bool value) => GestureDetector(
          onTap: () => onChanged(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? c.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? c.primaryText : c.textSecondary,
              ),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: fieldDecoration(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          seg(TransportStrings.typeOffer, isOffer, true),
          seg(TransportStrings.typeRequest, !isOffer, false),
        ],
      ),
    );
  }
}
