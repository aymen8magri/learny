// lib/screens/mes_formations_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/formationStagiaire.dart';
import '../services/formationStagiaire_service.dart';

class MesFormationsScreen extends StatefulWidget {
  const MesFormationsScreen({super.key});

  @override
  State<MesFormationsScreen> createState() => _MesFormationsScreenState();
}

class _MesFormationsScreenState extends State<MesFormationsScreen> {
  late Future<List<FormationStagiaire>> _mesFormationsFuture;
  final _service = FormationStagiaireService();

  final String baseImageUrl = "http://172.16.29.58:3000";

  @override
  void initState() {
    super.initState();
    _mesFormationsFuture = _service.getMesFormations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Mes formations", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: FutureBuilder<List<FormationStagiaire>>(
        future: _mesFormationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.indigo));
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 80, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text("Impossible de charger vos formations", style: TextStyle(fontSize: 18)),
                  Text("${snapshot.error}", style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _mesFormationsFuture = _service.getMesFormations()),
                    icon: const Icon(Icons.refresh),
                    label: const Text("Réessayer"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                  ),
                ],
              ),
            );
          }

          final inscriptions = snapshot.data!;
          if (inscriptions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book_outlined, size: 100, color: Colors.grey.shade400),
                  const SizedBox(height: 24),
                  const Text(
                    "Aucune candidature pour le moment",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text("Explorez les formations et postulez !", style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            itemCount: inscriptions.length,
            itemBuilder: (context, index) {
              final item = inscriptions[index];
              final formation = item.formation;
              final etat = item.etatInscription;

              return _buildInscriptionCard(formation, etat);
            },
          );
        },
      ),
    );
  }

  Widget _buildInscriptionCard(dynamic formation, String etat) {
    final dateFormatter = DateFormat('dd MMM yyyy', 'fr_FR');

    final Color statusColor = etat == "Validée"
        ? Colors.green
        : etat == "Refusée"
        ? Colors.red
        : Colors.orange;

    final IconData statusIcon = etat == "Validée"
        ? Icons.check_circle
        : etat == "Refusée"
        ? Icons.cancel
        : Icons.hourglass_top;

    final imageUrl = formation.image != null
        ? "$baseImageUrl${formation.image}"
        : "https://via.placeholder.com/600x300/6366F1/FFFFFF?text=${Uri.encodeComponent(formation.title)}";

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Optionnel : aller au détail
            Navigator.pushNamed(context, "/formation_detail", arguments: formation);
          },
          child: Row(
            children: [
              // Image à gauche
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
                child: Image.network(
                  imageUrl,
                  width: 120,
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 120,
                    height: 140,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.school, size: 50, color: Colors.grey),
                  ),
                ),
              ),

              // Contenu à droite
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formation.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formation.description.trim(),
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      // ...
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(
                            // CORRECTION : On passe directement l'objet DateTime au formatter
                            "${dateFormatter.format(formation.dateDebut)} - ${dateFormatter.format(formation.dateFin)}",
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),


                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(statusIcon, size: 20, color: statusColor),
                                const SizedBox(width: 6),
                                Text(
                                  etat,
                                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "${formation.price} TND",
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}