// lib/screens/formations_screen.dart
import 'package:flutter/material.dart';
import '../services/formation_service.dart';
import '../models/formation.dart';
import 'package:intl/intl.dart';
import '../services/entreprise_service.dart';
import '../models/entreprise.dart';


class FormationsScreen extends StatefulWidget {
  const FormationsScreen({super.key});

  @override
  State<FormationsScreen> createState() => _FormationsScreenState();
}

class _FormationsScreenState extends State<FormationsScreen> {
  late Future<List<Formation>> _formationsFuture;
  final _formationService = FormationService();

  @override
  void initState() {
    super.initState();
    _formationsFuture = _formationService.getAllFormations();
  }

  // URL de base pour les images uploadées
  final String baseImageUrl = "http://172.16.29.58:3000";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Formations disponibles",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Formation>>(
        future: _formationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.indigo),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text("Connexion échouée", style: TextStyle(fontSize: 18, color: Colors.grey.shade700)),
                  Text("${snapshot.error}", style: const TextStyle(fontSize: 14, color: Colors.red)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _formationsFuture = _formationService.getAllFormations()),
                    icon: const Icon(Icons.refresh),
                    label: const Text("Réessayer"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                  ),
                ],
              ),
            );
          }

          // Filtrer uniquement les formations validées
          final formationsValidees = snapshot.data!
              .where((f) => f.status == 'Validée')
              .toList();

          if (formationsValidees.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book_outlined, size: 90, color: Colors.grey.shade400),
                  const SizedBox(height: 20),
                  const Text(
                    "Aucune formation disponible pour le moment",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const Text("Revenez plus tard !", style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            itemCount: formationsValidees.length,
            itemBuilder: (context, index) {
              final formation = formationsValidees[index];
              return _buildFormationCard(formation);
            },
          );
        },
      ),
    );
  }

  Widget _buildFormationCard(Formation f) {
    final dateDebut = f.dateDebut;
    final dateFin = f.dateFin;
    final formatter = DateFormat('dd MMM yyyy', 'fr_FR');

    final placesRestantes = f.nbPlaces;
    final estComplet = placesRestantes <= 0;

    final imageUrl = f.image != null && f.image!.isNotEmpty
        ? "$baseImageUrl${f.image}"
        : "https://via.placeholder.com/600x300/6366F1/FFFFFF?text=${Uri.encodeComponent(f.title)}";

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            Navigator.pushNamed(
              context,
              "/formation_detail",
              arguments: f,
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image avec badge "COMPLET" si nécessaire
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                    child: Image.network(
                      imageUrl,
                      height: 170,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (estComplet)
                    Container(
                      height: 170,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                        color: Colors.black.withOpacity(0.65),
                      ),
                      child: const Center(
                        child: Text(
                          "COMPLET",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Contenu texte
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      f.description.trim(),
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),

                    // === Afficher entreprise ===
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: f.entreprise.logo != null
                              ? NetworkImage("$baseImageUrl${f.entreprise.logo}")
                              : null,
                          child: f.entreprise.logo == null
                              ? const Icon(Icons.business, color: Colors.indigo)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          f.entreprise.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const SizedBox(height: 16),
                    // Dates + Durée
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _chip(Icons.calendar_today_rounded, "${formatter.format(dateDebut)} - ${formatter.format(dateFin)}"),
                        _chip(Icons.access_time, "${f.duration}h"),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Prix + Places
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("${f.price} TND", style: TextStyle(color: Colors.green.shade600, fontWeight: FontWeight.w600)),
                        _chip(
                          Icons.group,
                          placesRestantes > 0 ? "$placesRestantes places" : "Complet",
                          color: placesRestantes > 0 ? Colors.orange.shade700 : Colors.red,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, {Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 19, color: color ?? Colors.grey.shade600),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: color ?? Colors.grey.shade700, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}