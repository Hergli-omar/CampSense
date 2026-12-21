import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/common_strings.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../user/user_api.dart';
import '../models/reservation.dart';
import '../models/trip.dart';
import '../providers/transport_provider.dart';
import '../services/geo_utils.dart';
import '../services/gps_service.dart';
import '../services/trip_format.dart';
import '../transport_routes.dart';
import '../transport_strings.dart';
import '../widgets/transport_ui.dart';
import '../widgets/trip_map.dart';

/// Détail d'un trajet (maquette « supprimer un trajet », écran sous la
/// fenêtre de confirmation) : carte, conducteur, passagers, actions.
class TripDetailScreen extends StatefulWidget {
  final int tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  Trip? _trip;
  List<Reservation> _reservations = [];
  bool _loading = true;
  bool _busy = false;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    _load();
    // Rafraîchit la position du conducteur toutes les 10 s.
    _refresh = Timer.periodic(const Duration(seconds: 10), (_) => _load());
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final p = context.read<TransportProvider>();
    final t = await p.getTrip(widget.tripId);
    final r = t == null ? <Reservation>[] : await p.getReservations(widget.tripId);
    if (!mounted) return;
    setState(() {
      _trip = t;
      _reservations = r;
      _loading = false;
    });
  }

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  // ------------------------------------------------------------ actions

  Future<void> _openTracking({bool start = false}) async {
    if (start) await context.read<TransportProvider>().startTracking(_trip!);
    if (!mounted) return;
    await Navigator.of(context).pushNamed(TransportRoutes.tracking, arguments: _trip!.id);
    _load();
  }

  Future<void> _edit() async {
    final ok = await Navigator.of(context).pushNamed(TransportRoutes.form, arguments: _trip);
    if (ok == true && mounted) {
      _toast(TransportStrings.updated);
      _load();
    }
  }

  Future<void> _delete(int? userId) async {
    final t = _trip!;
    final names = _reservations.map((r) => r.passengerName.split(' ').first).toList();
    final message = [
      '${t.fromName} → ${t.toName}, le ${TripFormat.date(t.departure)} à ${TripFormat.time(t.departure)}.',
      if (names.isNotEmpty) '${TripFormat.names(names)} ${TransportStrings.deleteLoseBooking}',
      if ((t.outingName ?? '').isNotEmpty) TransportStrings.deleteOutingKept,
    ].join(' ');

    await showDialog<void>(
      context: context,
      builder: (ctx) => CsConfirmDialog(
        icon: Icons.delete_outline_rounded,
        tileVariant: CsTileVariant.danger,
        title: TransportStrings.deleteTitle,
        message: message,
        confirmLabel: TransportStrings.deleteConfirm,
        cancelLabel: TransportStrings.deleteKeep,
        isDanger: true,
        onConfirm: () async {
          Navigator.of(ctx).pop();
          final ok = await context
              .read<TransportProvider>()
              .deleteTrip(t, currentUserId: userId);
          if (!mounted) return;
          if (ok) {
            _toast(TransportStrings.deleted);
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  Future<void> _reserve(int? userId, String name) async {
    final t = _trip!;
    final max = t.isOffer ? t.seatsLeft : t.seats;
    int seats = 1;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: context.colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final c = ctx.colors;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TransportStrings.howManySeats,
                    style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: c.title),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    children: List.generate(max, (i) {
                      final n = i + 1;
                      final sel = n == seats;
                      return ChoiceChip(
                        label: Text('$n'),
                        selected: sel,
                        showCheckmark: false,
                        labelStyle: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: sel ? c.primaryText : c.textPrimary,
                        ),
                        selectedColor: c.primary,
                        backgroundColor: c.tile,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        onSelected: (_) => setSheet(() => seats = n),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${TransportStrings.priceLabel} : ${GeoUtils.formatPrice(t.price * seats)}',
                    style: GoogleFonts.inter(fontSize: 14, color: c.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  CsButtonPrimary(
                    label: t.isOffer ? TransportStrings.reserve : TransportStrings.offerRide,
                    onPressed: () => Navigator.of(ctx).pop(true),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final p = context.read<TransportProvider>();
    final ok = await p.reserve(t, currentUserId: userId, passengerName: name, seats: seats);
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(ok ? TransportStrings.reservationDone : (p.errorMessage ?? CommonStrings.errorGeneric));
    _load();
  }

  Future<void> _cancelReservation(int? userId) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => CsConfirmDialog(
        icon: Icons.event_busy_outlined,
        tileVariant: CsTileVariant.amber,
        title: TransportStrings.cancelResTitle,
        message: TransportStrings.cancelResBody,
        confirmLabel: TransportStrings.cancelReservation,
        cancelLabel: TransportStrings.back,
        onConfirm: () async {
          Navigator.of(ctx).pop();
          await context
              .read<TransportProvider>()
              .cancelReservation(_trip!, currentUserId: userId);
          if (!mounted) return;
          _toast(TransportStrings.reservationCancelled);
          _load();
        },
      ),
    );
  }

  // ------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final provider = context.watch<TransportProvider>();
    final userId = context.currentUserId;
    final userName = context.currentUser?.fullName ?? '';
    final t = _trip;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (t == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text(TransportStrings.tripNotFound)),
      );
    }

    final isOwner = t.isOwnedBy(userId);
    final isTracking = provider.trackingTripId == t.id;
    final me = provider.myPosition;
    final GeoPoint? driver = isTracking && me != null
        ? me
        : (t.hasDriverPosition ? GeoPoint(t.driverLat!, t.driverLng!) : null);
    final mine = _reservations.where((r) => r.userId == userId).firstOrNull;
    final km = GeoUtils.roadKm(t.fromLat, t.fromLng, t.toLat, t.toLng);
    final passengerNames = _reservations
        .map((r) => r.userId == userId ? TransportStrings.yourTrip : r.passengerName)
        .toList();

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              TransportHeader(title: '${t.fromName} → ${t.toName}'),
              const SizedBox(height: 16),
              TripMap(
                from: GeoPoint(t.fromLat, t.fromLng),
                to: GeoPoint(t.toLat, t.toLng),
                driver: driver,
                me: isTracking ? null : me,
                height: 230,
              ),
              const SizedBox(height: 14),

              // Résumé du trajet
              TCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((t.outingName ?? '').isNotEmpty) ...[
                      TagChip('${TransportStrings.linkedTo} ${t.outingName}'),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      TripFormat.summary(
                        departure: t.departure,
                        seatsLeft: t.seatsLeft,
                        seats: t.seats,
                        isOffer: t.isOffer,
                        km: km,
                        withDate: true,
                      ),
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${TransportStrings.meetingAt} : ${t.meetingPoint} · ${GeoUtils.formatPrice(t.price)} ${TransportStrings.perPerson}',
                      style: GoogleFonts.inter(fontSize: 13, color: c.textSecondary),
                    ),
                    if ((t.notes ?? '').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        t.notes!,
                        style: GoogleFonts.inter(fontSize: 13, height: 1.4, color: c.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Conducteur + passagers (maquette)
              TCard(
                onTap: isOwner || driver != null ? () => _openTracking() : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const IconSquare(Icons.person_outline_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${t.ownerName} · ${t.isOffer ? TransportStrings.driverRole : TransportStrings.requesterRole}',
                                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: c.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isOwner
                                    ? '${TransportStrings.yourProposal} · ${t.reservedSeats} / ${t.seats} ${TransportStrings.seatsBooked}'
                                    : '${t.reservedSeats} / ${t.seats} ${TransportStrings.seatsBooked}',
                                style: GoogleFonts.inter(fontSize: 12.5, color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: c.textSecondary),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      passengerNames.isEmpty
                          ? TransportStrings.noPassengers
                          : '${TransportStrings.passengersPrefix} ${TripFormat.names(passengerNames)}',
                      style: GoogleFonts.inter(fontSize: 13, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Actions
              if (isOwner) ...[
                CsButtonPrimary(
                  label: isTracking ? TransportStrings.openTracking : TransportStrings.startTracking,
                  icon: Icons.navigation_outlined,
                  onPressed: () => _openTracking(start: !isTracking),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CsButtonSecondary(
                        label: TransportStrings.edit,
                        onPressed: _edit,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CsButtonSecondary(
                        label: TransportStrings.delete,
                        isDanger: true,
                        onPressed: () => _delete(userId),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                if (mine != null)
                  CsButtonSecondary(
                    label: TransportStrings.cancelReservation,
                    isDanger: true,
                    onPressed: () => _cancelReservation(userId),
                  )
                else
                  CsButtonPrimary(
                    label: t.isFull
                        ? TransportStrings.full
                        : (t.isOffer ? TransportStrings.reserve : TransportStrings.offerRide),
                    isLoading: _busy,
                    onPressed: t.isFull ? null : () => _reserve(userId, userName),
                  ),
                const SizedBox(height: 12),
                CsButtonSecondary(
                  label: TransportStrings.followDriver,
                  icon: Icons.navigation_outlined,
                  onPressed: () => _openTracking(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
