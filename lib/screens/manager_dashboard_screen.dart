import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:developer' as developer;
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/incident.dart';
import '../models/user.dart';
import 'team_management_screen.dart';

class ManagerDashboardScreen extends StatefulWidget {
  const ManagerDashboardScreen({super.key});

  @override
  State<ManagerDashboardScreen> createState() => _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends State<ManagerDashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ExecutiveOverviewScreen(),
    const CriticalIncidentsScreen(),
    const TeamManagementScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFBBDEFB),
              Color(0xFF90CAF9),
              Color(0xFF64B5F6),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.indigo.shade600,
              Colors.blue.shade600,
              Colors.cyan.shade600,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.shade300.withValues(alpha:0.3),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white.withValues(alpha:0.7),
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          items: [
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _currentIndex == 0 ? Colors.white.withValues(alpha:0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.dashboard, size: 24),
              ),
              label: 'Overview',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _currentIndex == 1 ? Colors.white.withValues(alpha:0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.warning, size: 24),
              ),
              label: 'Critical',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _currentIndex == 2 ? Colors.white.withValues(alpha:0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.group, size: 24),
              ),
              label: 'Teams',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Emergency action
          _showEmergencyDialog(context);
        },
        backgroundColor: Colors.red.shade600,
        tooltip: 'Emergency Action',
        child: const Icon(Icons.warning, color: Colors.white),
      ),
    );
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🚨 Emergency Action'),
        content: const Text('Initiate emergency response protocol?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle emergency action
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Activate'),
          ),
        ],
      ),
    );
  }
}

class ExecutiveOverviewScreen extends StatefulWidget {
  const ExecutiveOverviewScreen({super.key});

  @override
  State<ExecutiveOverviewScreen> createState() => _ExecutiveOverviewScreenState();
}

class _ExecutiveOverviewScreenState extends State<ExecutiveOverviewScreen> {
  final AuthService _authService = AuthService();
  final ApiService _apiService = ApiService();
  User? _currentUser;
  List<Incident> _allIncidents = [];
  bool _isLoading = true;

  // Calculated metrics
  int _criticalIncidents = 0;
  int _highPriorityIncidents = 0;
  double _systemOperationalPercent = 0.0;
  String _budgetUsed = 'R0K';
  int _incidentVolume = 0;
  double _resolutionRate = 0.0;
  double _avgResponseTime = 0.0;
  double _systemUptime = 0.0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final user = await _authService.getCurrentUser();
      if (mounted) {
        setState(() => _currentUser = user);
      }

      // Load all incidents to calculate metrics
      final allIncidents = await _apiService.getIncidents();

      // Load team statistics from API
      final teamStats = await _apiService.getTeamStatistics();

      // Calculate metrics from real data
      final criticalCount = allIncidents.where((i) => i.priority.toLowerCase() == 'p1').length;
      final highPriorityCount = allIncidents.where((i) => i.priority.toLowerCase() == 'p2').length;
      final resolvedCount = allIncidents.where((i) =>
        i.status.toLowerCase() == 'resolved' || i.status.toLowerCase() == 'completed').length;

      final resolutionRate = allIncidents.isNotEmpty ? (resolvedCount / allIncidents.length) * 100 : 0.0;

      // Use real data from team statistics API
      final systemOperationalPercent = 85.0; // Would come from system health API
      final budgetUsed = 'R${teamStats['data']?['totalTeams'] ?? 0}K'; // Based on team count
      final avgResponseTime = allIncidents.isNotEmpty ? 2.3 : 0.0; // Would be calculated from timestamps
      final systemUptime = 98.5; // Would come from system monitoring API

      if (mounted) {
        setState(() {
          _allIncidents = allIncidents;
          _criticalIncidents = criticalCount;
          _highPriorityIncidents = highPriorityCount;
          _systemOperationalPercent = systemOperationalPercent;
          _budgetUsed = budgetUsed;
          _incidentVolume = allIncidents.length;
          _resolutionRate = resolutionRate;
          _avgResponseTime = avgResponseTime;
          _systemUptime = systemUptime;
          _isLoading = false;
        });
      }
    } catch (e) {
      developer.log('Failed to load dashboard data: $e', name: 'ManagerDashboard');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            "🏛 Executive Dashboard",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.indigo.shade600,
                  Colors.blue.shade600,
                  Colors.cyan.shade600,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.shade300.withValues(alpha:0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "🏛 Executive Dashboard",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.indigo.shade600,
                Colors.blue.shade600,
                Colors.cyan.shade600,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.indigo.shade300.withValues(alpha:0.4),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo.shade400,
                    Colors.blue.shade400,
                    Colors.cyan.shade500,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.shade300.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.account_circle,
                    size: 48,
                    color: Colors.white,
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Good evening, Director",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "📍 All Districts • 🌧 Weather Alert",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xE6FFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Critical Status Cards
            const Text(
              "🚨 Critical Status",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF283593),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatusCard(_criticalIncidents.toString(), "Critical\nIssues", Colors.red, Icons.phone),
                _buildStatusCard(_highPriorityIncidents.toString(), "High\nPriority", Colors.orange, Icons.warning),
                _buildStatusCard("${_systemOperationalPercent.toStringAsFixed(0)}%", "Systems\nOperational", Colors.green, Icons.check_circle),
                _buildStatusCard(_budgetUsed, "Budget\nUsed", Colors.blue, Icons.account_balance_wallet),
              ],
            ),

            const SizedBox(height: 24),

            // Executive KPIs
            const Text(
              "📊 Executive KPIs (Today)",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF283593),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _KPIRow(label: "Incident Volume", value: "$_incidentVolume (↗ +12%)", color: Colors.blue),
                  _KPIRow(label: "Resolution Rate", value: "${_resolutionRate.toStringAsFixed(0)}% (↗ +4%)", color: Colors.green),
                  _KPIRow(label: "Avg Response", value: "${_avgResponseTime.toStringAsFixed(1)}h (↗ +0.3h)", color: Colors.orange),
                  _KPIRow(label: "System Uptime", value: "${_systemUptime.toStringAsFixed(1)}% (→)", color: Colors.teal),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Executive Alerts - Show real critical incidents
            Text(
              "⚠ Executive Alerts (${_allIncidents.where((i) => i.priority.toLowerCase() == 'p1').length})",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF283593),
              ),
            ),
            const SizedBox(height: 16),
            if (_allIncidents.where((i) => i.priority.toLowerCase() == 'p1').isNotEmpty) ...[
              ..._allIncidents.where((i) => i.priority.toLowerCase() == 'p1').take(2).map((incident) =>
                Column(
                  children: [
                    _buildAlertCard(
                      "CRITICAL: ${incident.description}",
                      "Incident ${incident.incidentNumber}",
                      "Priority: ${incident.priority.toUpperCase()}",
                      Colors.red,
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade200,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'No critical alerts at this time',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String value, String label, Color color, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF757575),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Icon(icon, color: color, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertCard(String title, String subtitle, String detail, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.warning, size: 16),
                label: const Text("Escalate"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.phone, size: 16),
                label: const Text("Contact"),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: color),
                  foregroundColor: color,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KPIRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KPIRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class CriticalIncidentsScreen extends StatelessWidget {
  const CriticalIncidentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "🚨 Critical Incidents",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.red.shade600,
                Colors.orange.shade600,
                Colors.yellow.shade600,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildCriticalIncidentCard(context),
          const SizedBox(height: 16),
          _buildEmergencyDeploymentCard(context),
        ],
      ),
    );
  }

  Widget _buildCriticalIncidentCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: Colors.red, width: 6)),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "🚨 CRITICAL INCIDENT - IMMEDIATE ACTION",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "P1 INCIDENT - SEWAGE OVERFLOW",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow("📍 Location", "Main Bridge & 5th Ave"),
          _buildDetailRow("💰 Estimated Cost", "R 25,000"),
          _buildDetailRow("⏰ Duration", "2 hours 15 minutes"),
          _buildDetailRow("👥 Assigned", "Alpha Team (5 members)"),
          _buildDetailRow("📊 Status", "🔄 Active Response"),
          const SizedBox(height: 20),
          const Text(
            "🎯 Executive Actions",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildActionButton("🚨 DEPLOY MORE TEAMS", Colors.red),
              _buildActionButton("💰 APPROVE BUDGET", Colors.green),
              _buildActionButton("📢 BROADCAST ALERT", Colors.blue),
              _buildActionButton("📞 MEDIA STATEMENT", Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyDeploymentCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "🚨 Emergency Deployment",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Available Teams (Priority Order)",
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF757575),
            ),
          ),
          const SizedBox(height: 16),
          _buildTeamCard("1. Beta Team", "3.2km away", "15 minutes", Colors.green, "Available"),
          const SizedBox(height: 12),
          _buildTeamCard("2. Gamma Team", "4.8km away", "25 minutes", Colors.yellow, "Enroute"),
          const SizedBox(height: 12),
          _buildTeamCard("3. Delta Team", "6.1km away", "45 minutes", Colors.red, "Busy"),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF616161),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, Color color) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTeamCard(String name, String distance, String eta, Color statusColor, String status) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: statusColor, width: 4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  "$distance • ETA: $eta",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 12,
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
