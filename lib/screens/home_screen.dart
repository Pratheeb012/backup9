import 'package:flutter/material.dart';
import 'plans_screen.dart';
import 'members_screen.dart';
import 'qr_screen.dart';
import 'expiring_members_screen.dart';
import '../models/member.dart';
import '../models/expiring_member.da
  late int totalMembers = 124;
  late int expiringToday = 5;
  late int expiringIn10Days = 12;
  
  // Mock recent activities
  final List<Map<String, dynamic>> recentActivities = [
    {'member': 'John Doe', 'activity': 'Checked in', 'time': DateTime.now().subtract(const Duration(minutes: 10))},
    {'member': 'Jane Smith', 'activity': 'Paid membership fee', 'time': DateTime.now().subtract(const Duration(hours: 2))},
    {'member': 'Mike Johnson', 'activity': 'New membership', 'time': DateTime.now().subtract(const Duration(hours: 5))},
    {'member': 'Sarah Williams', 'activity': 'Plan renewed', 'time': DateTime.now().subtract(const Duration(days: 1))},
  ];

  final List<ExpiringMember> _expiringMembers = [];

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _updateCounts();
    _loadExpiringMembers();
    
    _screens = [
      _buildHomeContent(),
      const PlansScreen(),
      QrScreen(onMemberAdded: _handleMemberAdded),
    ];
  }

  void _handleMemberAdded(Member member) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${member.name} added successfully!'),
          backgroundColor: Colors.green[800],
        ),
      );
      _updateCounts();
    }
  }

  void _updateCounts() {
    // In a real app, you would fetch these from your database
    setState(() {
      // These are just mock values
      totalMembers = 124;
      expiringToday = 5;
      expiringIn10Days = 12;
    });
  }

  void _loadExpiringMembers() {
    // In a real app, you would fetch members from your database
    // For now, we'll create some mock data
    final mockMembers = [
      Member(
        id: '1',
        name: 'John Doe',
        email: 'john@example.com',
        phone: '1234567890',
        joinDate: DateTime.now().subtract(const Duration(days: 30)),
        planName: 'Premium',
        feeAmount: 1000,
        dueDate: DateTime.now().add(const Duration(days: 2)), // Expiring soon
      ),
      Member(
        id: '2',
        name: 'Jane Smith',
        email: 'jane@example.com',
        phone: '0987654321',
        joinDate: DateTime.now().subtract(const Duration(days: 15)),
        planName: 'Standard',
        feeAmount: 800,
        dueDate: DateTime.now().add(const Duration(days: 10)), // Expiring in 10 days
      ),
    ];

    setState(() {
      _expiringMembers.clear();
      _expiringMembers.addAll(mockMembers.map((member) => ExpiringMember(
        id: member.id,
        name: member.name,
        photoUrl: member.photoUrl,
        expiryDate: member.dueDate,
        isExpired: member.dueDate.isBefore(DateTime.now()),
      )).toList());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Color(0xFF1A0000),
              Colors.black,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          // Welcome Header
          const Text(
            'Welcome Back,',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          const Text(
            'Admin',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          
          // Stats Cards
          _buildStatsRow(),
          const SizedBox(height: 24),
          
          // Recent Activity Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Activity',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ExpiringMembersScreen(
                        title: 'Expiring Members',
                        members: _expiringMembers,
                      ),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red[400],
                ),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildRecentActivityList(),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Members',
            totalMembers.toString(),
            Icons.people,
            Colors.blue[900]!,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Expiring Today',
            expiringToday.toString(),
            Icons.warning,
            Colors.orange[900]!,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Expiring Soon',
            expiringIn10Days.toString(),
            Icons.access_time,
            Colors.red[900]!,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityList() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recentActivities.length,
        separatorBuilder: (context, index) => Divider(
          color: Colors.grey[800],
          height: 1,
          indent: 16,
          endIndent: 16,
        ),
        itemBuilder: (context, index) {
          final activity = recentActivities[index];
          final timeAgo = _getTimeAgo(activity['time'] as DateTime);
          
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: _getRandomColor(index),
              child: Text(
                activity['member'].toString().substring(0, 1),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              activity['activity'].toString(),
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            subtitle: Text(
              activity['member'].toString(),
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
            trailing: Text(
              timeAgo,
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          );
        },
      ),
    );
  }

  Color _getRandomColor(int index) {
    final colors = [
      Colors.red[900]!,
      Colors.blue[900]!,
      Colors.green[900]!,
      Colors.purple[900]!,
      Colors.orange[900]!,
    ];
    return colors[index % colors.length];
  }

  String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${(difference.inDays / 7).floor()}w ago';
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: Colors.black,
        selectedItemColor: Colors.red[400],
        unselectedItemColor: Colors.grey[600],
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Plans',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
        ],
      ),
    );
  }
}
