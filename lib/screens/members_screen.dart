import 'package:flutter/material.dart';
import 'package:gymflutter2/models/member.dart';

class MemberListScreen extends StatelessWidget {
  // Mock data - replace with your actual data source
  final List<Member> members = List.generate(
    20,
    (index) => Member(
      id: '${index + 1}',
      name: 'Member ${index + 1}',
      email: 'member${index + 1}@example.com',
      phone: '+91 98765${10000 + index}',
      joinDate: DateTime.now().subtract(Duration(days: index * 10)),
      planName: ['Monthly', '3-Month', '6-Month', 'Annual'][index % 4],
      feeAmount: [1999, 4999, 8999, 15999][index % 4].toDouble(),
      dueDate: DateTime.now().add(Duration(days: 30 * (index % 12 + 1))),
      gender: index % 2 == 0 ? 'Male' : 'Female',
      bloodGroup: ['A+', 'B+', 'O+', 'AB+'][index % 4],
    ),
  );

  MemberListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Members'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Implement filter functionality
            },
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 0.8,
        ),
        itemCount: members.length,
        itemBuilder: (context, index) {
          final member = members[index];
          return _buildMemberCard(context, member);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement add new member
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildMemberCard(BuildContext context, Member member) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MemberDetailScreen(member: member),
          ),
        );
      },
      child: Card(
        elevation: 2.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundImage: member.photoUrl != null
                  ? NetworkImage(member.photoUrl!)
                  : null,
              child: member.photoUrl == null
                  ? Text(
                      member.initials,
                      style: const TextStyle(fontSize: 20),
                    )
                  : null,
            ),
            const SizedBox(height: 12.0),
            Text(
              member.name,
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4.0),
            Text(
              member.planName,
              style: TextStyle(
                fontSize: 14.0,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4.0),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 4.0,
              ),
              decoration: BoxDecoration(
                color: member.isExpired ? Colors.red[100] : Colors.green[100],
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Text(
                member.isExpired
                    ? 'Expired'
                    : '${member.daysRemaining} days left',
                style: TextStyle(
                  color: member.isExpired ? Colors.red[800] : Colors.green[800],
                  fontSize: 12.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MemberDetailScreen extends StatelessWidget {
  final Member member;

  const MemberDetailScreen({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(member.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Implement edit member
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Header
            Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      member.photoUrl != null
                          ? NetworkImage(member.photoUrl!)
                          : null,
                  child: member.photoUrl == null
                      ? Text(
                          member.initials,
                          style: const TextStyle(fontSize: 30),
                        )
                      : null,
                ),
                const SizedBox(height: 16.0),
                Text(
                  member.name,
                  style: const TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  member.planName,
                  style: TextStyle(
                    fontSize: 16.0,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildActionButton(
                      icon: Icons.call,
                      label: 'Call',
                      onPressed: () {
                        // TODO: Implement call functionality
                      },
                    ),
                    const SizedBox(width: 16.0),
                    _buildActionButton(
                      icon: Icons.message,
                      label: 'Message',
                      onPressed: () {
                        // TODO: Implement message functionality
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32.0),
            // Membership Details Card
            Card(
              elevation: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Membership Details',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    _buildDetailRow('Plan', member.planName),
                    _buildDetailRow(
                        'Fee Amount', member.formattedCurrency(member.feeAmount)),
                    _buildDetailRow(
                        'Due Date', member.formattedDate(member.dueDate)),
                    _buildDetailRow(
                      'Status',
                      member.isExpired ? 'Expired' : 'Active',
                      isImportant: member.isExpired,
                    ),
                    if (!member.isExpired)
                      _buildDetailRow(
                          'Days Remaining', '${member.daysRemaining} days'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            // Personal Details Card
            Card(
              elevation: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Personal Details',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    _buildDetailRow('Email', member.email),
                    _buildDetailRow('Phone', member.phone),
                    if (member.gender != null)
                      _buildDetailRow('Gender', member.gender!),
                    if (member.dateOfBirth != null)
                      _buildDetailRow(
                          'Date of Birth', member.formattedDate(member.dateOfBirth!)),
                    if (member.bloodGroup != null)
                      _buildDetailRow('Blood Group', member.bloodGroup!),
                    if (member.address != null)
                      _buildDetailRow('Address', member.address!),
                    if (member.emergencyContact != null)
                      _buildDetailRow(
                          'Emergency Contact', member.emergencyContact!),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isImportant = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120.0,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isImportant ? FontWeight.bold : FontWeight.normal,
                color: isImportant ? Colors.red : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20.0),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      ),
    );
  }
}
