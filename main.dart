import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'screens/auth_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/status_screen.dart';
import 'screens/business_profile_screen.dart';
import 'screens/contacts_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.initialize();
  runApp(const NexoraApp());
}

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXORA',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.green,
          elevation: 0.5,
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) {
            return const MainHomeScreen();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildChatsTab(),
      _buildCallsTab(),
      const StatusScreen(),
      _buildToolsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NEXORA',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.green),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined, color: Colors.black87),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black87),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              backgroundColor: Colors.green,
              child: const Icon(Icons.message, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ContactsScreen()),
                );
              },
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        indicatorColor: Colors.green[100],
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.call), label: 'Calls'),
          NavigationDestination(icon: Icon(Icons.update), label: 'Updates'),
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Tools'),
        ],
      ),
    );
  }

  Widget _buildChatsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        var users = snapshot.data!.docs.where((doc) => doc.id != currentUserId).toList();

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            var data = users[index].data() as Map<String, dynamic>;
            String pic = data['profilePic'] ?? '';
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green[100],
                backgroundImage: pic.isNotEmpty ? NetworkImage(pic) : null,
                child: pic.isEmpty
                    ? Text(
                        (data['name'] ?? 'U')[0].toUpperCase(),
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              title: Text(data['name'] ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(data['phone'] ?? ''),
              trailing: const Icon(Icons.circle, color: Colors.green, size: 10),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      receiverId: data['uid'],
                      receiverName: data['name'] ?? data['phone'],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildCallsTab() {
    return const Center(
      child: Text('কল হিস্ট্রি এখানে দেখা যাবে', style: TextStyle(color: Colors.grey)),
    );
  }

  Widget _buildToolsTab() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(currentUserId).snapshots(),
      builder: (context, snapshot) {
        String name = 'md Siraj mia';
        String phone = '01886815777';

        if (snapshot.hasData && snapshot.data!.exists) {
          var data = snapshot.data!.data() as Map<String, dynamic>;
          name = data['name'] ?? name;
          phone = data['phone'] ?? phone;
        }

        return ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.storefront, color: Colors.green, size: 30),
              title: const Text('Business Profile', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('$name • $phone'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BusinessProfileScreen()),
                );
              },
            ),
            const Divider(),
            const ListTile(
              leading: Icon(Icons.cloud_done_outlined, color: Colors.green, size: 30),
              title: Text('Cloud Server Connected', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Real-time messaging is active'),
            ),
          ],
        );
      },
    );
  }
}
