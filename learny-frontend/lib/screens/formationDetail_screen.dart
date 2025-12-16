// lib/screens/formation_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/formation.dart';
import '../services/formationStagiaire_service.dart';
import '../services/auth_service.dart';

class FormationDetailScreen extends StatelessWidget {
  const FormationDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // === CORRECTION : VÉRIFICATION DES ARGUMENTS ===
    // Récupère les arguments de manière sécurisée.
    final arguments = ModalRoute.of(context)?.settings.arguments;

    // Si les arguments sont nuls ou ne sont pas du bon type (Formation),
    // on affiche un écran d'erreur au lieu de crasher l'application.
    if (arguments == null || arguments is! Formation) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Erreur"),
          backgroundColor: Colors.indigo.shade600, // Pour la cohérence du design
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Text(
              "Détails de la formation introuvables.\nVeuillez revenir en arrière et réessayer.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      );
    }
    // Si la vérification est passée, on peut utiliser l'objet `formation` en toute sécurité.
    final formation = arguments;
    // === FIN DE LA CORRECTION ===

    final dateFormatter = DateFormat('EEEE dd MMMM yyyy', 'fr_FR');
    final bool estComplet = formation.nbPlaces <= 0;

    final String imageUrl = formation.image != null && formation.image!.isNotEmpty
        ? "http://localhost:3000${formation.image}"
        : "https://via.placeholder.com/800x400/6366F1/FFFFFF?text=${Uri.encodeComponent(formation.title)}";

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: CustomScrollView(
        slivers: [
          // === APP BAR AVEC IMAGE HÉRO ===
          SliverAppBar(
            expandedHeight: 280,
            floating: false,
            pinned: true,
            backgroundColor: Colors.indigo.shade600,
            foregroundColor: Colors.white, // Assure que les icônes (retour, actions) soient blanches
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.symmetric(horizontal: 72, vertical: 16), // Ajustement du padding du titre
              centerTitle: true,
              title: Text(
                formation.title,
                style: const TextStyle(fontWeight: FontWeight.bold, shadows: [
                  Shadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 6)
                ]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) =>
                    progress == null ? child : const Center(child: CircularProgressIndicator(color: Colors.white)),
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.indigo.shade300,
                      child: const Icon(Icons.school, size: 80, color: Colors.white70),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.5, 1.0], // Dégradé plus prononcé en bas
                        colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                      ),
                    ),
                  ),
                  if (estComplet)
                    Container(
                      color: Colors.black54,
                      child: const Center(
                        child: Text(
                          "COMPLET",
                          style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold, letterSpacing: 3),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              IconButton(icon: const Icon(Icons.share), onPressed: () {}),
              IconButton(icon: const Icon(Icons.bookmark_border), onPressed: () {}),
            ],
          ),

          // === CONTENU PRINCIPAL ===
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // === PRIX + BADGE STATUT ===
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          "${formation.price} TND",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade800,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: formation.status == "Validée" ? Colors.green.shade600 : Colors.orange.shade600,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          formation.status,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // === DESCRIPTION ===
                  const Text("Description", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                  const SizedBox(height: 12),
                  Text(
                    formation.description.trim(),
                    style: TextStyle(fontSize: 16, height: 1.6, color: Colors.grey.shade800),
                  ),

                  const SizedBox(height: 28),

                  // === INFOS EN CARTES ===
                  _buildInfoCard(Icons.calendar_today_rounded, "Dates de formation",
                      "${dateFormatter.format(formation.dateDebut)} au ${dateFormatter.format(formation.dateFin)}"),
                  const SizedBox(height: 16),
                  _buildInfoCard(Icons.access_time, "Durée totale", "${formation.duration} heures"),
                  const SizedBox(height: 16),
                  _buildInfoCard(Icons.people_alt_outlined, "Places disponibles",
                      estComplet ? "Aucune place restante" : "${formation.nbPlaces} places restantes",
                      color: estComplet ? Colors.red.shade700 : Colors.orange.shade800),
                  const SizedBox(height: 16),
                  if (formation.planning != null && formation.planning!.trim().isNotEmpty) ...[
                    _buildInfoCard(Icons.schedule, "Planning", formation.planning!.trim(), isMultiline: true),
                    const SizedBox(height: 16),
                  ],

                  const SizedBox(height: 16),

                  // === BOUTON D'INSCRIPTION ===
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                                    onPressed: estComplet
                                    ? null
                        : () async {
                    try {
                    final service = FormationStagiaireService();
                    final result = await service.postulerFormation(formationId: formation.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                    content: Text(result['message']),
                    backgroundColor: Colors.indigo,
                    ),
                    );
                    } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                    content: Text('Erreur lors de l\'inscription: ${e.toString()}'),
                    backgroundColor: Colors.red,
                    ),
                    );
                    }
                    },
                    icon: const Icon(Icons.how_to_reg, size: 28),
                    label: Text(
                    estComplet ? "Formation complète" : "S'inscrire à la formation",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                    backgroundColor: estComplet ? Colors.grey : Colors.indigo.shade600,
                    foregroundColor: Colors.white,
                    elevation: 5,
                    shadowColor: Colors.indigo.withOpacity(0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    ),),


            const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String value, {Color? color, bool isMultiline = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.indigo.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Row(
        crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.indigo.shade600, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: color ?? Colors.grey.shade900),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
