// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:learny/models/formationStagiaire.dart';
import 'package:learny/services/formationStagiaire_service.dart';
import 'package:learny/services/auth_service.dart';
import 'package:learny/models/stagiaire.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Stagiaire?> _userProfileFuture;
  late Future<List<FormationStagiaire>> _mesFormationsFuture;

  @override
  void initState() {
    super.initState();
    _userProfileFuture = _loadUserProfile();
    _mesFormationsFuture = _loadMesFormations();
  }

  Future<List<FormationStagiaire>> _loadMesFormations() async {
    final allFormations = await FormationStagiaireService().getMesFormations();
    return allFormations.where((f) => f.etatInscription == "Validée").toList();
  }

  Future<Stagiaire?> _loadUserProfile() async {
    final userData = await AuthService.getUser();
    if (userData != null) {
      return Stagiaire.fromJson(userData);
    }
    return null;
  }

  Future<void> _refreshData() async {
    setState(() {
      _userProfileFuture = _loadUserProfile();
      _mesFormationsFuture = _loadMesFormations();
    });
  }

  void _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Learny", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildModernDrawer(context),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),
              const SizedBox(height: 32),
              const Text(
                "Mes formations en cours",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
              ),
              const SizedBox(height: 16),
              _buildFormationsList(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return FutureBuilder<Stagiaire?>(
      future: _userProfileFuture,
      builder: (context, snapshot) {
        String userName = "Apprenant";
        if (snapshot.hasData && snapshot.data != null) {
          // Utilise 'firstName' ou 'prenom' selon ce qui est défini dans votre modèle Stagiaire
          userName = snapshot.data!.firstName;
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo.shade600, Colors.indigo.shade800],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.indigo.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Bonjour, $userName !",
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Prêt à développer vos compétences ?",
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, "/formations"),
                      icon: const Icon(Icons.search),
                      label: const Text("Explorer les cours"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.indigo.shade700,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ],
                ),
              ),
              // Vous pouvez décommenter ceci si vous avez une image dans vos assets
              Image.network('https://thumbs.dreamstime.com/z/student-studying-books-notes-educational-learning-concept-illustration-surrounded-study-materials-representing-326456763.jpg',
                width: 110,
                height: 110,
              ),

              const SizedBox(width: 16),

            ],
          ),
        );
      },
    );
  }

  Widget _buildFormationsList() {
    return FutureBuilder<List<FormationStagiaire>>(
      future: _mesFormationsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Erreur de chargement: ${snapshot.error}"));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40.0),
              child: Text(
                "Vous n'êtes inscrit à aucune formation validée.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          );
        }

        final formations = snapshot.data!;
        return ListView.builder(
          itemCount: formations.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return _buildFormationCard(formations[index]);
          },
        );
      },
    );
  }

  Widget _buildFormationCard(FormationStagiaire formationStagiaire) {
    final formation = formationStagiaire.formation;
    final dateFormatter = DateFormat('dd MMM yyyy', 'fr_FR');
    final dateText = "${dateFormatter.format(formation.dateDebut)} au ${dateFormatter.format(formation.dateFin)}";

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shadowColor: Colors.indigo.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.pushNamed(context, '/formation_detail', arguments: formation);
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(color: Colors.indigo.shade50, borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.school_outlined, size: 32, color: Colors.indigo.shade700),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formation.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dateText,
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            FutureBuilder<Stagiaire?>(
              future: _userProfileFuture,
              builder: (context, snapshot) {
                String fullName = "Utilisateur";
                String email = "Non connecté";
                String initials = "U";

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const DrawerHeader(
                    decoration: BoxDecoration(color: Colors.indigo),
                    child: Center(child: CircularProgressIndicator(color: Colors.white)),
                  );
                }

                if (snapshot.hasData && snapshot.data != null) {
                  final user = snapshot.data!;
                  // === CORRECTION : Logique déplacée ici ===
                  fullName = '${user.firstName} ${user.lastName}';
                  email = user.email;
                  if (user.firstName.isNotEmpty && user.lastName.isNotEmpty) {
                    initials = (user.firstName[0] + user.lastName[0]).toUpperCase();
                  } else if (user.firstName.isNotEmpty) {
                    initials = user.firstName[0].toUpperCase();
                  }
                }

                return DrawerHeader(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.indigo.shade700, Colors.indigo.shade500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.white,
                        child: Text(
                          initials, // Utilisation des initiales calculées
                          style: TextStyle(fontSize: 28, color: Colors.indigo.shade700, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(fullName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(email, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
                    ],
                  ),
                );
              },
            ),
            _drawerItem(Icons.home_outlined, "Accueil", () => Navigator.pop(context)),
            _drawerItem(Icons.school_outlined, "Formations", () => Navigator.pushNamed(context, "/formations")),
            _drawerItem(Icons.person_outline, "Mon profil", () => Navigator.pushNamed(context, "/profile")),
            const Divider(height: 20, thickness: 1, indent: 16, endIndent: 16),
            _drawerItem(Icons.logout, "Déconnexion", () => _showLogoutDialog(context), color: Colors.red.shade600),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey.shade700, size: 26),
      title: Text(title, style: TextStyle(color: color ?? Colors.grey.shade800, fontWeight: FontWeight.w600, fontSize: 16)),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Déconnexion"),
        content: const Text("Voulez-vous vraiment vous déconnecter ?"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx);
              _logout();
            },
            child: const Text("Déconnexion", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
