import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'services/appointment_service.dart';
import 'models/appointment.dart';
import 'act_add_appointment.dart';
import '../../theme/bloom_theme.dart';

class ActDoctorAppointments extends StatelessWidget {
  const ActDoctorAppointments({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: BloomTheme.background,
        appBar: AppBar(
          backgroundColor: BloomTheme.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: BloomTheme.textPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Doctor Appointments',
            style: TextStyle(
              color: BloomTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          bottom: const TabBar(
            labelColor: BloomTheme.primary,
            unselectedLabelColor: BloomTheme.textSecondary,
            indicatorColor: BloomTheme.primary,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: Consumer<AppointmentService>(
          builder: (context, service, child) {
            return TabBarView(
              children: [
                _buildList(context, service.upcomingAppointments, true),
                _buildList(context, service.completedAppointments, false),
              ],
            );
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ActAddAppointment()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Add Appointment',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<DoctorAppointment> appointments, bool isUpcoming) {
    if (appointments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_busy,
                size: 80,
                color: BloomTheme.primary.withOpacity(0.5),
              ),
              const SizedBox(height: 24),
              Text(
                'No event data',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: BloomTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isUpcoming 
                  ? 'We have not done any appointments. You can start doing an appointment.'
                  : 'You have no completed appointments.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: BloomTheme.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 100),
      itemCount: appointments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        return _buildAppointmentCard(appointment);
      },
    );
  }

  Widget _buildAppointmentCard(DoctorAppointment appointment) {
    final dateStr = DateFormat('MMM dd, yyyy').format(appointment.dateTime);
    final timeStr = DateFormat('hh:mm a').format(appointment.dateTime);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: BloomTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('dd').format(appointment.dateTime),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: BloomTheme.primary,
                  ),
                ),
                Text(
                  DateFormat('MMM').format(appointment.dateTime),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: BloomTheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.doctorName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: BloomTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.local_hospital_outlined, size: 14, color: BloomTheme.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        appointment.hospitalName,
                        style: const TextStyle(
                          fontSize: 13,
                          color: BloomTheme.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: BloomTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      timeStr,
                      style: const TextStyle(
                        fontSize: 13,
                        color: BloomTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
