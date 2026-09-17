import 'package:client_pilot/widgets/add_contact_form.dart';
import 'package:client_pilot/pages/client_detail_page.dart';
import 'package:client_pilot/data/app_data.dart';
import 'package:flutter/material.dart';
import 'package:client_pilot/theme/app_colors.dart';


class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {

  // Seeded from the shared list so contacts_page and tasks_page stay in sync.
  // New contacts added via the form are appended here at runtime.
  final List<Map<String, String>> clients = List.of(kContacts);

  String _getInitials(String name) {
    // remove extra spaces and split by space
    List<String> parts = name.trim().split(' ');
    
    // if only one word, just return the first two letters
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    
    // if two or more words, return first letter of first and last word
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }

  String searchQuery = ''; // A search query variable to track what the user is typing

  List<Map<String, String>> get filteredClients { //A filtered list that only shows clients matching the search
    if (searchQuery.isEmpty) {
      return clients;
    }
    return clients.where((client) {
      return client['name']!.toLowerCase().contains(searchQuery.toLowerCase()) ||
            client['service']!.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.0),
      child: Column(
        children: [

          // 1. PAGE HEADER
          Padding(
            padding: EdgeInsets.only(bottom: 16.0, top: 8.0),
            child: Row(
              children: [
                Text('Contacts',
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                Text('${clients.length} total',           //TO DO: MAKE DYNAMIC
                  style: TextStyle(
                    fontSize: 12.0,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),

          // 2. SEARCH BAR + ADD BUTTON
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 45.0,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                   // borderRadius: BorderRadius.circular(6.0),
                    border: Border.all(
                      color: AppColors.border,
                      width: 1.0,
                    ),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value; // update searchQuery when the user types
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search clients...',
                      hintStyle: TextStyle(
                        color: AppColors.muted,
                        fontSize: 14.0,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.muted,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.0),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.0),
              GestureDetector(
                onTap: () async {
                  // await waits for the form to close and return data
                  final newClient = await Navigator.push(
                    context,
                      MaterialPageRoute(
                        builder: (context) => AddContactForm(),
                      ),
                    );
                    // if a client was returned, add it to the list
                    if (newClient != null) {
                      setState(() {
                        clients.add(newClient);
                      });
                    }
                },
                child: Container(
                  height: 45.0,
                  width: 45.0,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6.0),
                  ),
                  child: Icon(
                    Icons.add,
                    color: AppColors.background,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.0),

          // 3. CLIENT LIST
          Expanded(
            child: ListView.builder(
              itemCount: filteredClients.length,
              itemBuilder: (context, index) {
                final client = filteredClients[index];
                return Container(
                  margin: EdgeInsets.only(bottom: 10.0),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(6.0),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6.0),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ClientDetailPage(client: client),
                          ),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: client['status'] == 'Paid'
                                ? AppColors.success.withValues(alpha: 0.12)
                                : client['status'] == 'Pending'
                                  ? AppColors.warning.withValues(alpha: 0.12)
                                  : AppColors.danger.withValues(alpha: 0.12),
                              child: Text(
                                _getInitials(client['name']!),
                                style: TextStyle(
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.bold,
                                  color: client['status'] == 'Paid'
                                    ? AppColors.success
                                    : client['status'] == 'Pending'
                                      ? AppColors.warning
                                      : AppColors.danger,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.0),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(client['name']!,
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(client['service']!,
                                  style: TextStyle(
                                    fontSize: 12.0,
                                    color: AppColors.muted,
                                  ),
                                ),
                                Text(client['schedule']!,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                            Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(client['price']!,
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4.0),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                                  decoration: BoxDecoration(
                                    color: client['status'] == 'Paid'
                                      ? AppColors.success.withValues(alpha: 0.12)
                                      : client['status'] == 'Pending'
                                        ? AppColors.warning.withValues(alpha: 0.12)
                                        : AppColors.danger.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20.0),
                                  ),
                                  child: Text(client['status']!,
                                    style: TextStyle(
                                      fontSize: 11.0,
                                      fontWeight: FontWeight.bold,
                                      color: client['status'] == 'Paid'
                                        ? AppColors.success
                                        : client['status'] == 'Pending'
                                          ? AppColors.warning
                                          : AppColors.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}