import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:commons/commons.dart';
import '../../../di/service_locator.dart';
import '../../../ui/core/theme/app_tokens.dart';
import '../../../ui/navigation/app_routes.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../bloc/schedule_cubit.dart';
import '../models/turf_summary.dart';
import '../widgets/booking_confirmation_sheet.dart';
import '../widgets/booking_timeline.dart';
import '../widgets/date_strip.dart';
import '../widgets/day_stats_section.dart';
import '../widgets/turf_header.dart';

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key});

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  @override
  void initState() {
    super.initState();
    // The turf id arrives on the route (/schedule?turfId=...) from the
    // turf-selection screen; when absent the cubit falls back to its
    // constructor id (the router guards against the missing case).
    // GoRouterState.of must run after initState (it depends on ModalRoute).
    final ScheduleCubit cubit = context.read<ScheduleCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final String? turfId = GoRouterState.of(
        context,
      ).uri.queryParameters['turfId'];
      cubit.load(turfId: turfId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScheduleCubit, ScheduleState>(
      listenWhen: (ScheduleState previous, ScheduleState current) =>
          current.errorMessage != null &&
          current.errorMessage != previous.errorMessage &&
          current.slots.isNotEmpty,
      listener: (BuildContext context, ScheduleState state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage ?? 'Something went wrong.'),
          ),
        );
      },
      builder: (BuildContext context, ScheduleState state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Schedule'),
            actions: [
              // Testing aid: sign out and land on the login screen. The
              // session is also cleared from storage, so the next launch
              // starts logged out.
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await serviceLocator<AuthCubit>().logout();
                  if (context.mounted) {
                    context.goNamed(AppRoutes.login);
                  }
                },
              ),
            ],
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ScheduleState state) {
    final List<DateTime> dates = _generateDateRange();

    return RefreshIndicator(
      onRefresh: () {
        final ScheduleCubit cubit = context.read<ScheduleCubit>();
        final DateTime? date = cubit.state.selectedDate;
        return date == null
            ? cubit.load(turfId: cubit.state.turf?.id)
            : cubit.selectDate(date);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: <Widget>[
          const SizedBox(height: AppSpacing.sm),
          DateStrip(
            dates: dates,
            selectedDate: state.selectedDate ?? DateTime.now(),
            onDateSelected: (DateTime date) {
              context.read<ScheduleCubit>().selectDate(date);
            },
          ),
          SizedBox(
            height: 4,
            child: state.isLoading && state.slots.isNotEmpty
                ? const LinearProgressIndicator()
                : null,
          ),
          if (state.turf case final TurfSummary turf) TurfHeader(turf: turf),
          // Content slot — the loading/empty/error states render here, where
          // the timeline renders, so the date strip and header stay visible
          // instead of a state view replacing the whole body.
          if (state.isLoading && state.slots.isEmpty)
            const BookingTimelineSkeleton()
          else if (state.errorMessage case final String error
              when state.slots.isEmpty)
            ErrorView(
              message: error,
              onRetry: () => context.read<ScheduleCubit>().load(),
            )
          else if (!state.isLoading &&
              state.turf != null &&
              state.slots.isEmpty &&
              state.errorMessage == null)
            const Center(
              child: EmptyView(message: 'No slots available for this date.'),
            )
          else ...[
            if (state.slots.isNotEmpty) DayStatsSection(stats: state.dayStats),
            BookingTimeline(
              items: state.slots,
              onAvailableSlotTap: (item) async {
                // Booking requires a signed-in user. Send guests to login and
                // remember the current location so the auth flow lands them back
                // here (with the guard now passing).
                if (!serviceLocator<AuthCubit>().state.isAuthenticated) {
                  context.goNamed(
                    AppRoutes.login,
                    queryParameters: <String, String>{
                      'redirectTo': GoRouterState.of(context).uri.toString(),
                    },
                  );
                  return;
                }
                final ScheduleCubit cubit = context.read<ScheduleCubit>();
                final BookingResult? result =
                    await showFormBottomSheet<BookingResult>(
                      context: context,
                      builder: (_) => BookingConfirmationSheet(slot: item.slot),
                    );
                if (result case final BookingResult confirmed) {
                  await cubit.bookSlot(
                    item.slot.id,
                    customerName: confirmed.customerName,
                    customerPhone: confirmed.customerPhone,
                  );
                  if (context.mounted && cubit.state.errorMessage == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Slot booked')),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ],
      ),
    );
  }

  List<DateTime> _generateDateRange() {
    final DateTime today = DateTime.now();
    return List<DateTime>.generate(
      7,
      (int i) => DateTime(today.year, today.month, today.day + i),
    );
  }
}
