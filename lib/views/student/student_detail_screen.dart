import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/student.dart';
import '../../models/thesis.dart';
import '../../providers/thesis_provider.dart';
import '../../utils/date_formatters.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/student/student_card.dart';
import '../../widgets/thesis/thesis_status_chip.dart';

class StudentDetailScreen extends StatelessWidget {
  final Student student;
  
  const StudentDetailScreen({
    super.key,
    required this.student,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Détails de l\'étudiant',
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Modifier',
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/students/edit',
                arguments: student,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec avatar
            _buildProfileHeader(),
            
            const SizedBox(height: 24),
            
            // Navigation rapide
            _buildQuickActions(context),
            
            const SizedBox(height: 24),
            
            // Informations personnelles
            _buildPersonalInfoSection(),
            
            const SizedBox(height: 24),
            
            // Informations académiques
            _buildAcademicInfoSection(),
            
            const SizedBox(height: 24),
            
            // Informations sur le mémoire
            _buildThesisInfoSection(context),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
  
  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.blue[100],
            child: Text(
              student.firstName.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                fontSize: 48,
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            student.fullName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 8),
          
          Text(
            student.studentNumber ?? 'Aucun numéro',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          
          if (student.program != null && student.program!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  student.program!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Statut de l'étudiant
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getStatusColor(student.status),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _getStatusText(student.status),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: Icons.description,
              label: 'Mémoire',
              color: Colors.blue,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/students/thesis',
                  arguments: student,
                );
              },
            ),
          ),
          
          const SizedBox(width: 12),
          
          Expanded(
            child: _buildActionButton(
              icon: Icons.schedule,
              label: 'Soutenance',
              color: Colors.green,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/defenses/student',
                  arguments: student,
                );
              },
            ),
          ),
          
          const SizedBox(width: 12),
          
          Expanded(
            child: _buildActionButton(
              icon: Icons.grade,
              label: 'Notes',
              color: Colors.orange,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/students/grades',
                  arguments: student,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPersonalInfoSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informations personnelles',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildInfoRow(
                    icon: Icons.email,
                    label: 'Email',
                    value: student.email ?? 'Non renseigné',
                  ),
                  
                  const Divider(),
                  
                  _buildInfoRow(
                    icon: Icons.phone,
                    label: 'Téléphone',
                    value: student.phone ?? 'Non renseigné',
                  ),
                  
                  if (student.birthDate != null) ...[
                    const Divider(),
                    _buildInfoRow(
                      icon: Icons.cake,
                      label: 'Date de naissance',
                      value: DateFormatters.formatDate(student.birthDate!),
                    ),
                  ],
                  
                  if (student.cin != null) ...[
                    const Divider(),
                    _buildInfoRow(
                      icon: Icons.badge,
                      label: 'CIN/CNI',
                      value: student.cin!,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAcademicInfoSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informations académiques',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildInfoRow(
                    icon: Icons.school,
                    label: 'Programme',
                    value: student.program ?? 'Non spécifié',
                  ),
                  
                  const Divider(),
                  
                  _buildInfoRow(
                    icon: Icons.class_,
                    label: 'Niveau',
                    value: student.level ?? 'Non spécifié',
                  ),
                  
                  const Divider(),
                  
                  _buildInfoRow(
                    icon: Icons.calendar_today,
                    label: 'Année de promotion',
                    value: student.promotionYear?.toString() ?? 'Non spécifiée',
                  ),
                  
                  if (student.averageGrade != null) ...[
                    const Divider(),
                    _buildInfoRow(
                      icon: Icons.grade,
                      label: 'Moyenne générale',
                      value: student.averageGrade!.toStringAsFixed(2),
                    ),
                  ],
                  
                  if (student.registrationDate != null) ...[
                    const Divider(),
                    _buildInfoRow(
                      icon: Icons.date_range,
                      label: 'Date d\'inscription',
                      value: DateFormatters.formatDate(student.registrationDate!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildThesisInfoSection(BuildContext context) {
    final thesisProvider = Provider.of<ThesisProvider>(context, listen: false);
    final thesis = thesisProvider.getThesisByStudentId(student.id);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informations sur le mémoire',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (thesis != null) ...[
                    _buildInfoRow(
                      icon: Icons.title,
                      label: 'Titre',
                      value: thesis.title,
                      valueMaxLines: 3,
                    ),
                    
                    const Divider(),
                    
                    _buildInfoRow(
                      icon: Icons.description,
                      label: 'Statut',
                      value: '',
                      customWidget: ThesisStatusChip(status: thesis.status),
                    ),
                    
                    if (thesis.abstract != null && thesis.abstract!.isNotEmpty) ...[
                      const Divider(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.subject, size: 20, color: Colors.grey),
                              const SizedBox(width: 16),
                              const Text(
                                'Résumé',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.only(left: 36),
                            child: Text(
                              thesis.abstract!,
                              style: const TextStyle(color: Colors.grey),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    
                    if (thesis.submittedAt != null) ...[
                      const Divider(),
                      _buildInfoRow(
                        icon: Icons.upload,
                        label: 'Soumis le',
                        value: DateFormatters.formatDateTime(thesis.submittedAt!),
                      ),
                    ],
                    
                    if (thesis.defenseDate != null) ...[
                      const Divider(),
                      _buildInfoRow(
                        icon: Icons.schedule,
                        label: 'Soutenance prévue',
                        value: DateFormatters.formatDateTime(thesis.defenseDate!),
                      ),
                    ],
                  ] else ...[
                    const Center(
                      child: Column(
                        children: [
                          Icon(Icons.description, size: 60, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'Aucun mémoire enregistré',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Ajoutez un mémoire pour cet étudiant',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          if (thesis == null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/students/thesis/add',
                    arguments: student,
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un mémoire'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    int valueMaxLines = 1,
    Widget? customWidget,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              if (customWidget != null)
                customWidget
              else
                Text(
                  value,
                  style: const TextStyle(color: Colors.grey),
                  maxLines: valueMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
  
  Color _getStatusColor(StudentStatus status) {
    switch (status) {
      case StudentStatus.active:
        return Colors.green;
      case StudentStatus.inactive:
        return Colors.orange;
      case StudentStatus.graduated:
        return Colors.blue;
      case StudentStatus.suspended:
        return Colors.red;
      case StudentStatus.withdrawn:
        return Colors.grey;
    }
  }
  
  String _getStatusText(StudentStatus status) {
    switch (status) {
      case StudentStatus.active:
        return 'Actif';
      case StudentStatus.inactive:
        return 'Inactif';
      case StudentStatus.graduated:
        return 'Diplômé';
      case StudentStatus.suspended:
        return 'Suspendu';
      case StudentStatus.withdrawn:
        return 'Retiré';
    }
  }
}