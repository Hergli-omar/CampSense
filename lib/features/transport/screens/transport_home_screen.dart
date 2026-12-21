import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../user/user_api.dart';
import '../models/trip.dart';
import '../providers/transport_provider.dart';
import '../services/trip_format.dart';
import '../transport_routes.dart';
import '../transport_strings.dart';
import '../widgets/transport_ui.dart';
import '../widgets/trip_card.dart';

/// Écran racine de l'onglet « Trajets » — maquette « Transport · rechercher
/// un trajet » : formulaire de recherche, résultats, bouton « Proposer ».
class TransportHomeScreen extends StatefulWidget {
  const TransportHomeScreen({super.key});

  @override
  State<TransportHomeScreen> createState() => _TransportHomeScreenState();
}

class _TransportHomeScreenState extends State<TransportHomeScreen> {
  final _from = TextEditingController();
  final _to = TextEditingController();
  DateTime? _date;
  int? _userId;
  int? _loadedFor;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loaded = true;
      _loadedFor = _userId;
      context.read<TransportProvider>().load(userId: _userId);
    });
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (d != null) setState(() => _date = d);
  }

  void _search() {
    FocusScope.of(context).unfocus();
    context.read<TransportProvider>().search(
          from: _from.text,
          to: _to.text,
          date: _date,
          clearDate: _date == null,
        );
  }

  void _clear() {
    _from.clear();
    _to.clear();
    setState(() => _date = null);
    context.read<TransportProvider>().clearSearch();
  }

  Future<void> _openForm() async {
    final ok = await Navigator.of(context).pushNamed(TransportRoutes.form);
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(TransportStrings.created)),
      );
    }
  }

  void _openDetail(Trip t) =>
      Navigator.of(context).pushNamed(TransportRoutes.detail, arguments: t.id);

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransportProvider>();
    final c = context.colors;
    _userId = context.currentUserId;

    if (_loaded && _userId != _loadedFor) {
      _loadedFor = _userId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<TransportProvider>().load(userId: _userId);
      });
    }

    final trips = p.trips;
    TripRow row(Trip t) => TripRow(
          trip: t,
          isMine: t.isOwnedBy(_userId),
          isBooked: p.isBooked(t),
          onTap: () => _openDetail(t),
        );
    final featured = trips.where((t) => (t.outingName ?? '').isNotEmpty).toList();
    final others = trips.where((t) => (t.outingName ?? '').isEmpty).toList();

    return Scaffold(
      backgroundColor: c.background,
      body: RefreshIndicator(
        color: c.primary,
        onRefresh: () => p.load(userId: _userId),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const TransportHeader(
              title: TransportStrings.homeTitle,
              showBrand: false,
              showBack: false,
            ),
            const SizedBox(height: 20),

            // --- Formulaire de recherche
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TField(
                    label: TransportStrings.searchFrom,
                    controller: _from,
                    hint: TransportStrings.searchFromHint,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TField(
                    label: TransportStrings.searchTo,
                    controller: _to,
                    hint: TransportStrings.searchToHint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TPicker(
              label: TransportStrings.searchDate,
              value: _date == null ? null : TripFormat.date(_date!),
              placeholder: TransportStrings.searchAnyDate,
              onTap: _pickDate,
              trailing: _date == null
                  ? null
                  : IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.close_rounded, size: 18, color: c.textSecondary),
                      onPressed: () => setState(() => _date = null),
                    ),
            ),
            const SizedBox(height: 16),
            CsButtonPrimary(
              label: TransportStrings.searchButton,
              icon: Icons.search_rounded,
              onPressed: _search,
            ),
            const SizedBox(height: 26),

            // --- Résultats
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${trips.length} ${trips.length > 1 ? TransportStrings.resultsMany : TransportStrings.resultsOne}',
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                if (p.hasSearch)
                  TextButton(
                    onPressed: _clear,
                    style: TextButton.styleFrom(foregroundColor: c.primary),
                    child: const Text(TransportStrings.clearSearch),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (p.isLoading && trips.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (trips.isEmpty)
              const _Empty()
            else ...[
              for (final t in featured) ...[
                FeaturedTripCard(row: row(t), outing: t.outingName!),
                const SizedBox(height: 12),
              ],
              if (others.isNotEmpty) TripGroupCard(rows: others.map(row).toList()),
            ],
            const SizedBox(height: 20),
            CsButtonPrimary(
              label: TransportStrings.proposeTrip,
              icon: Icons.add_rounded,
              onPressed: _openForm,
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const IconSquare(Icons.directions_car_outlined, size: 52),
          const SizedBox(height: 14),
          Text(
            TransportStrings.emptyTitle,
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: c.title),
          ),
          const SizedBox(height: 6),
          Text(
            TransportStrings.emptyBody,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, height: 1.4, color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
