import 'package:flutter/material.dart';
import 'package:learny/services/auth_service.dart'; // Importer le service
import 'package:learny/models/stagiaire.dart'; // Importer le modèle de données

class ProfileScreen extends StatefulWidget {  const ProfileScreen({super.key});

@override
State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Un Future qui contiendra les informations de l'utilisateur
  late Future<Stagiaire?> _userProfileFuture;

  @override
  void initState() {
    super.initState();
    // On lance la récupération des données au démarrage de l'écran
    _userProfileFuture = _loadUserProfile();
  }

  // Méthode qui appelle notre service pour charger les données
  Future<Stagiaire?> _loadUserProfile() async {
    final userData = await AuthService.getUser();
    if (userData != null) {
      // Si des données sont trouvées, on les transforme en un objet Profile
      return Stagiaire.fromJson(userData);
    }
    return null;
  }

  void _logout() async {
    await AuthService.logout();
    if (mounted) {
      // Remplace toutes les routes par /login pour que l'utilisateur ne puisse pas revenir en arrière
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        actions: [
          // Bouton de déconnexion
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: _logout,
          ),
        ],
      ),
      body: FutureBuilder<Stagiaire?>(
        future: _userProfileFuture,
        builder: (context, snapshot) {
          // 1. Pendant le chargement, on affiche un spinner
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. S'il y a une erreur
          if (snapshot.hasError) {
            return Center(child: Text("Erreur de chargement du profil: ${snapshot.error}"));
          }

          // 3. Si aucun utilisateur n'est trouvé
          final profile = snapshot.data;
          if (profile == null) {
            return const Center(child: Text("Aucun utilisateur connecté."));
          }

          // 4. Si tout va bien, on affiche les informations de l'utilisateur
          return RefreshIndicator(
            onRefresh: () {
              // Permet de rafraîchir les données en tirant vers le bas
              setState(() {
                _userProfileFuture = _loadUserProfile();
              });
              return _userProfileFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Center(
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        child: Icon(Icons.person, size: 50),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        profile.fullName,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        profile.email,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: const Text('Mes Formations'),
                  onTap: () {
                    Navigator.pushNamed(context, '/mes_formations');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Paramètres'),
                  onTap: () {
                    // TODO: Naviguer vers l'écran des paramètres
                  },
                ),
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.red[700]),
                  title: Text('Se déconnecter', style: TextStyle(color: Colors.red[700])),
                  onTap: _logout,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
