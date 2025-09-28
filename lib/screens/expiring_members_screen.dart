import 'package:flutter/material.dart';

class ExpiringMember {
  final String id;
  final String name;
  final String? photoUrl;
  final DateTime expiryDate;
  final bool isExpired;

  ExpiringMember({
    required this.id,
    required this.name,
    this.photoUrl,
    required this.expiryDate,
    required this.isExpired,
  });
}

class ExpiringMembersScreen extends StatelessWidget {
  final String title;
  final List<ExpiringMember> members;

  const ExpiringMembersScreen({
    super.key,
    required this.title,
    required this.members,
  });

  @override
  Widget build(BuildContext context) {
    // Sort members by expiry date (nearest first)
    final sortedMembers = List<ExpiringMember>.from(members)
      ..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: sortedMembers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.celebration,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No members found',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All members are up to date!',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 0.85,
              ),
              itemCount: sortedMembers.length,
              itemBuilder: (context, index) {
                return _buildMemberCard(context, sortedMembers[index]);
              },
            ),
    );
  }

  Widget _buildMemberCard(BuildContext context, ExpiringMember member) {
    final daysUntilExpiry = member.expiryDate.difference(DateTime.now()).inDays;
    final isExpired = member.isExpired;
    final isExpiringToday = daysUntilExpiry == 0 && !isExpired;
    
    Color statusColor;
    String statusText;
    
    if (isExpired) {
      statusColor = Colors.red;
      statusText = 'Expired ${-daysUntilExpiry} ${-daysUntilExpiry == 1 ? 'day' : 'days'} ago';
    } else if (isExpiringToday) {
      statusColor = Colors.orange;
      statusText = 'Expires Today';
    } else {
      statusColor = daysUntilExpiry <= 3 ? Colors.orange : Colors.green;
      statusText = 'Expires in $daysUntilExpiry ${daysUntilExpiry == 1 ? 'day' : 'days'}';
    }

    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide(
          color: statusColor.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Member Photo or Initials
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                shape: BoxShape.circle,
                border: Border.all(
                  color: statusColor.withOpacity(0.5),
                  width: 2.0,
                ),
                image: member.photoUrl != null
                    ? DecorationImage(
                        image: NetworkImage(member.photoUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: member.photoUrl == null
                  ? Center(
                      child: Text(
                        member.name
                            .split(' ')
                            .map((e) => e.isNotEmpty ? e[0] : '')
                            .join()
                            .toUpperCase(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    )
                  : null,
            ),
            
            // Member Name
            Text(
              member.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: statusColor.withOpacity(0.3),
                  width: 1.0,
                ),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            
            // Expiry Date
            Text(
              _formatDate(member.expiryDate),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${_getDayName(date.weekday)}, ${date.day} ${_getMonthName(date.month)} ${date.year}';
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
