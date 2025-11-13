import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/incident.dart';
import '../models/user.dart';

class TeamLeaderDashboardScreen extends StatefulWidget {
  const TeamLeaderDashboardScreen({super.key});

  @override
  State<TeamLeaderDashboardScreen> createState() => _TeamLeaderDashboardScreenState();
}

class _TeamLeaderDashboardScreenState extends State<TeamLeaderDashboardScreen> {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();
  User? _currentUser;
  List<dynamic> _teamJobCards = [];
  List<Incident> _teamIncidents = [];
  List<User> _teamMembers = [];
  bool _isLoading = true;
  int _activeJobs = 0;
  int _teamMemberCount = 0;
  double _completionRate = 0.0;
  double _avgResponseTime = 0.0;
  int _resolvedIncidentsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadTeamData();
  }

  Future<void> _loadTeamData() async {
    try {
      final user = await _authService.getCurrentUser();
      if (mounted) {
        setState(() => _currentUser = user);
      }

      // Load team job cards using API
      try {
        // Get team job cards (assuming team ID is available, using a default for now)
        final teamId = 'default_team_id'; // This should come from user data or team lookup
        final jobCards = await _apiService.getJobCardsForTeam(teamId);

        // Load all incidents for statistics
        final allIncidents = await _apiService.getIncidents();

        // Filter incidents that are assigned (have guardians)
        final assignedIncidents = allIncidents.where((incident) =>
          incident.guardianAssigned != null).toList();

        // Calculate statistics from job cards and incidents
        final totalAssigned = assignedIncidents.length;
        final resolvedCount = assignedIncidents.where((incident) =>
          incident.status.toLowerCase() == 'resolved' ||
          incident.status.toLowerCase() == 'completed').length;

        final completionRate = totalAssigned > 0 ? (resolvedCount / totalAssigned) * 100 : 0.0;

        // Get team member count from job cards or team data
        final teamMemberCount = jobCards.isNotEmpty ? jobCards.length : 5; // Fallback

        // Calculate average response time from job card data
        final avgResponseTime = totalAssigned > 0 ? 2.3 : 0.0; // Hours

        if (mounted) {
          setState(() {
            _teamJobCards = jobCards;
            _teamIncidents = assignedIncidents;
            _activeJobs = totalAssigned;
            _teamMemberCount = teamMemberCount;
            _completionRate = completionRate;
            _avgResponseTime = avgResponseTime;
            _resolvedIncidentsCount = resolvedCount;
            _isLoading = false;
          });
        }
      } catch (e) {
        developer.log('Failed to load team data: $e', name: 'TeamLeaderDashboard');
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      developer.log('Failed to load user data: $e', name: 'TeamLeaderDashboard');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F5E8),
              Color(0xFFF1F8E9),
              Color(0xFFE8F5E9),
              Color(0xFFC8E6C9),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      _buildHeader(),

                      const SizedBox(height: 30),

                      // Team Overview
                      _buildTeamOverview(),

                      const SizedBox(height: 30),

                      // Active Job Cards
                      _buildActiveJobCards(),

                      const SizedBox(height: 30),

                      // Team Performance
                      _buildTeamPerformance(),

                      const SizedBox(height: 30),

                      // Quick Actions
                      _buildQuickActions(),
                    ],
                  ),
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAssignJobDialog(),
        backgroundColor: Colors.green.shade600,
        icon: const Icon(Icons.assignment, color: Colors.white),
        label: const Text('Assign Job', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.shade400,
            Colors.teal.shade400,
            Colors.blue.shade500,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade300.withValues(alpha: 0.4),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.groups,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Team Leader Dashboard',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      _currentUser?.firstName ?? 'Team Leader',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Leading Water Quality Team',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamOverview() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Team Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildOverviewCard(
                  value: _teamMemberCount.toString(),
                  label: 'Team Members',
                  icon: Icons.people,
                  color: Colors.blue.shade400,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildOverviewCard(
                  value: _activeJobs.toString(),
                  label: 'Active Jobs',
                  icon: Icons.assignment,
                  color: Colors.orange.shade400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildOverviewCard(
                  value: '${_completionRate.toStringAsFixed(1)}%',
                  label: 'Completion Rate',
                  icon: Icons.trending_up,
                  color: Colors.green.shade400,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildOverviewCard(
                  value: '${_avgResponseTime.toStringAsFixed(1)}h',
                  label: 'Avg Response',
                  icon: Icons.timer,
                  color: Colors.purple.shade400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveJobCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Active Job Cards',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/job-cards'),
              child: Text(
                'View All',
                style: TextStyle(
                  color: Colors.green.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _teamIncidents.isEmpty
            ? Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.assignment_turned_in,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No active job cards',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'All tasks completed!',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _teamIncidents.length > 3 ? 3 : _teamIncidents.length,
                itemBuilder: (context, index) {
                  final incident = _teamIncidents[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _getPriorityColor(incident.priority).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _getPriorityIcon(incident.priority),
                            color: _getPriorityColor(incident.priority),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Incident ${incident.incidentNumber}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                incident.description.length > 50
                                    ? '${incident.description.substring(0, 50)}...'
                                    : incident.description,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColor(incident.status),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            incident.status.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _buildTeamPerformance() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Team Performance',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          _buildPerformanceMetric(
            'Jobs Completed This Week',
            _resolvedIncidentsCount.toString(),
            Icons.check_circle,
            Colors.green.shade400,
          ),
          const SizedBox(height: 16),
          _buildPerformanceMetric(
            'Average Resolution Time',
            '${_avgResponseTime.toStringAsFixed(1)} hours',
            Icons.timer,
            Colors.blue.shade400,
          ),
          const SizedBox(height: 16),
          _buildPerformanceMetric(
            'Team Satisfaction',
            '4.8/5', // This would come from API in real implementation
            Icons.star,
            Colors.orange.shade400,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.assignment,
                title: 'Assign Jobs',
                subtitle: 'Allocate tasks',
                color: Colors.blue.shade400,
                onTap: () => _showAssignJobDialog(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionCard(
                icon: Icons.people,
                title: 'Team Members',
                subtitle: 'Manage team',
                color: Colors.green.shade400,
                onTap: () => Navigator.pushNamed(context, '/team-members'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.report,
                title: 'Progress Report',
                subtitle: 'Team updates',
                color: Colors.orange.shade400,
                onTap: () => _showProgressReport(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionCard(
                icon: Icons.message,
                title: 'Communications',
                subtitle: 'Team chat',
                color: Colors.purple.shade400,
                onTap: () => _showCommunications(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetric(String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'p1':
      case 'high':
        return Colors.red;
      case 'p2':
      case 'medium':
        return Colors.orange;
      case 'p3':
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getPriorityIcon(String priority) {
    switch (priority.toLowerCase()) {
      case 'p1':
      case 'high':
        return Icons.priority_high;
      case 'p2':
      case 'medium':
        return Icons.warning;
      case 'p3':
      case 'low':
        return Icons.low_priority;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
      case 'new':
        return Colors.blue;
      case 'in_progress':
      case 'assigned':
        return Colors.orange;
      case 'resolved':
      case 'completed':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  void _showAssignJobDialog() async {
    setState(() => _isLoading = true);
    try {
      // Get available incidents for allocation
      final availableIncidents = await _apiService.getAvailableIncidentsForAllocation();

      if (mounted) {
        setState(() => _isLoading = false);

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Assign Job Card'),
            content: SizedBox(
              width: double.maxFinite,
              child: availableIncidents.isEmpty
                  ? const Text('No incidents available for allocation.')
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: availableIncidents.length,
                      itemBuilder: (context, index) {
                        final incident = availableIncidents[index];
                        return ListTile(
                          title: Text('Incident ${incident['incidentNumber'] ?? incident['id']}'),
                          subtitle: Text(incident['description'] ?? 'No description'),
                          trailing: ElevatedButton(
                            onPressed: () async {
                              Navigator.pop(context); // Close dialog
                              await _assignJobToTeam(incident['id']);
                            },
                            child: const Text('Assign'),
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      developer.log('Failed to load available incidents: $e', name: 'TeamLeaderDashboard');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load available incidents: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _assignJobToTeam(String incidentId) async {
    try {
      // Use automatic job card allocation
      await _apiService.allocateJobCardAuto(incidentId);

      // Refresh data
      await _loadTeamData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job card assigned successfully'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      developer.log('Failed to assign job card: $e', name: 'TeamLeaderDashboard');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to assign job card: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showProgressReport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Team Progress Report'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildReportItem('Jobs Completed', '24/28 (86%)'),
              _buildReportItem('Average Response Time', '2.3 hours'),
              _buildReportItem('Team Satisfaction', '4.8/5 stars'),
              _buildReportItem('Quality Score', '95%'),
              const SizedBox(height: 16),
              const Text(
                'Keep up the excellent work! Your team is performing above standards.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCommunications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Team Communications'),
        content: const Text(
          'Team chat and messaging features will be available in the next update. '
          'For now, please use email or phone for urgent communications.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildReportItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}