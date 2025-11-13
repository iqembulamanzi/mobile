import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import '../models/incident.dart';
import '../models/user.dart';
import '../config/api_config.dart';

class ApiService {
  static String get baseUrl => ApiConfig.baseUrl;

  // Authentication methods
  Future<Map<String, dynamic>> login(String email, String password) async {
    developer.log('Using baseUrl: $baseUrl', name: 'ApiService');
    final loginUri = Uri.parse('$baseUrl/login');
    developer.log('Login URI: $loginUri, host: ${loginUri.host}, port: ${loginUri.port}', name: 'ApiService');
    developer.log('Attempting login for email: $email', name: 'ApiService');
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      developer.log('Login response status: ${response.statusCode}', name: 'ApiService');
      developer.log('Login response body: ${response.body}', name: 'ApiService');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed: ${response.body}');
      }
    } catch (e) {
      developer.log('Login error: $e', name: 'ApiService', error: e);
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/submit'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(userData),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Registration failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Incident methods
  Future<List<Incident>> getIncidents() async {
    developer.log('Fetching incidents from: $baseUrl/incidents', name: 'ApiService');
    try {
      final response = await http.get(Uri.parse('$baseUrl/incidents'));

      developer.log('Get incidents response status: ${response.statusCode}', name: 'ApiService');
      developer.log('Get incidents response body: ${response.body}', name: 'ApiService');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final incidents = (data['incidents'] as List)
              .map((json) => Incident.fromJson(json))
              .toList();
          developer.log('Successfully parsed ${incidents.length} incidents', name: 'ApiService');
          return incidents;
        } else {
          throw Exception('Failed to load incidents');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      developer.log('Get incidents error: $e', name: 'ApiService', error: e);
      throw Exception('Network error: $e');
    }
  }

  Future<List<Incident>> getUnallocatedIncidents() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/incidents/unallocated'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return (data['incidents'] as List)
              .map((json) => Incident.fromJson(json))
              .toList();
        } else {
          throw Exception('Failed to load unallocated incidents');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<Incident>> getAllocatedIncidents() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/incidents/allocated'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return (data['incidents'] as List)
              .map((json) => Incident.fromJson(json))
              .toList();
        } else {
          throw Exception('Failed to load allocated incidents');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<Incident>> getIncidentsForMap() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/incidents/map'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return (data['data'] as List)
              .map((json) => Incident.fromJson(json))
              .toList();
        } else {
          throw Exception('Failed to load incidents for map');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> allocateIncident(String incidentId, String teamId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/incidents/$incidentId/allocate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'teamId': teamId}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to allocate incident: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> updateIncident(String incidentId, Map<String, dynamic> updates) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/incidents/$incidentId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updates),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to update incident: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getHeatmapData() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/incidents/heatmap'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load heatmap data: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Job Card methods
  Future<Map<String, dynamic>> allocateJobCard(String incidentId, String teamId, {
    String priority = 'P2',
    int estimatedDuration = 120,
    String? specialInstructions,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/job-cards/allocate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'incidentId': incidentId,
          'teamId': teamId,
          'priority': priority,
          'estimatedDuration': estimatedDuration,
          if (specialInstructions != null) 'specialInstructions': specialInstructions,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to allocate job card: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<dynamic>> getJobCardsForTeam(String teamId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/job-cards/team/$teamId'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception('Failed to load job cards');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> updateJobCardStatus(String jobCardId, String status, {
    String? notes,
    Map<String, double>? location,
  }) async {
    try {
      final body = <String, dynamic>{'status': status};
      if (notes != null) body['notes'] = notes;
      if (location != null) body['location'] = location;

      final response = await http.put(
        Uri.parse('$baseUrl/job-cards/$jobCardId/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to update job card: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<dynamic>> getAllJobCards({
    String? status,
    String? team,
    String? priority,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null) queryParams['status'] = status;
      if (team != null) queryParams['team'] = team;
      if (priority != null) queryParams['priority'] = priority;

      final uri = Uri.parse('$baseUrl/job-cards').replace(queryParameters: queryParams);

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception('Failed to load job cards');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getJobCard(String jobCardId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/job-cards/$jobCardId'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception('Failed to load job card');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // User methods
  Future<List<User>> getUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data as List).map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load users: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // WhatsApp integration (for future use)
  Future<Map<String, dynamic>> reportViaWhatsApp(Map<String, dynamic> incidentData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/whatsapp'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: incidentData,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('WhatsApp reporting failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Team management methods
  Future<List<dynamic>> getTeams() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/teams'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load teams: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> createTeam(Map<String, dynamic> teamData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/teams'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(teamData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create team: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> updateTeam(String teamId, Map<String, dynamic> updates) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/teams/$teamId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updates),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to update team: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> deleteTeam(String teamId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/teams/$teamId'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to delete team: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> addTeamMember(String teamId, String memberId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/teams/$teamId/members'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'memberId': memberId}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to add team member: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> removeTeamMember(String teamId, String memberId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/teams/$teamId/members/$memberId'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to remove team member: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> setTeamLeader(String teamId, String leaderId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/teams/$teamId/leader'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'leaderId': leaderId}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to set team leader: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> manuallyAssignIncident(String teamId, String incidentId, String reason) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/teams/$teamId/incidents/assign'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'incidentId': incidentId, 'reason': reason}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to assign incident: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getAvailableIncidentsForAllocation() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/job-cards/incidents/available'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load available incidents: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> allocateJobCardAuto(String incidentId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/job-cards/allocate/auto'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'incidentId': incidentId}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to auto-allocate job card: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> allocateJobCardsBatch(List<String> incidentIds) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/job-cards/allocate/batch'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'incidentIds': incidentIds}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to batch allocate job cards: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getTeamPerformance(String teamId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/teams/$teamId/performance'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load team performance: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }


  // Manager dashboard methods
  Future<Map<String, dynamic>> getTeamDashboardSummary() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/teams/dashboard-summary'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load dashboard summary: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getTeamStatistics() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/teams/statistics'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load team statistics: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<dynamic>> getAvailableUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/teams/available-users'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load available users: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<List<dynamic>> getTeamsBySpecialization(String specialization) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/teams/by-specialization/$specialization'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load teams by specialization: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> bulkAddTeamMembers(String teamId, List<String> memberIds) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/teams/$teamId/bulk-add-members'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'memberIds': memberIds}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to bulk add members: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> bulkRemoveTeamMembers(String teamId, List<String> memberIds) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/teams/$teamId/bulk-remove-members'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'memberIds': memberIds}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to bulk remove members: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Reporting and analytics methods
  Future<Map<String, dynamic>> getOperationalReport() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/reports/operational'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load operational report: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getWeeklySummary() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/reports/weekly-summary'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load weekly summary: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }


  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/reports/dashboard/stats'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load dashboard stats: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Progress tracking methods
  Future<Map<String, dynamic>> getIncidentsProgress() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/progress/incidents'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load incidents progress: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getIncidentProgress(String incidentId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/progress/incidents/$incidentId'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load incident progress: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> updateIncidentProgress(String incidentId, Map<String, dynamic> progressData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/progress/incidents/$incidentId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(progressData),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to update incident progress: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Debug methods
  Future<List<dynamic>> getDebugUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/debug/debug-users'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load debug users: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> testLogin(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/debug/test-login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Test login failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> resetUserPassword(String email, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/debug/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'newPassword': newPassword}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to reset password: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Health checks
  Future<Map<String, dynamic>> getHealthCheck() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Health check failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getCitizenHealthCheck() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/citizen/health'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Citizen health check failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> getNetworkInfo() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/network-info'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to get network info: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}