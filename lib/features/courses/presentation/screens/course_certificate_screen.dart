import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/validators.dart';

class CourseCertificateScreen extends StatefulWidget {
  final int courseId;

  const CourseCertificateScreen({super.key, required this.courseId});

  @override
  State<CourseCertificateScreen> createState() =>
      _CourseCertificateScreenState();
}

class _CourseCertificateScreenState extends State<CourseCertificateScreen> {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _certificate;

  @override
  void initState() {
    super.initState();
    _loadCertificate();
  }

  Future<void> _loadCertificate() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _apiClient
          .get('${ApiConstants.courses}/${widget.courseId}/certificate');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        setState(() {
          _error = data['error']?.toString() ?? 'Failed to load certificate';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _certificate = data['certificate'] as Map<String, dynamic>?;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e
            .toString()
            .replaceAll('ApiException: ', '')
            .replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _copyCertificateCode() {
    final code = _certificate?['certificate_code']?.toString() ?? '';
    if (code.isEmpty) return;

    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Certificate code copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F3),
      appBar: AppBar(
        title: const Text('Course Certificate'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.workspace_premium_outlined,
                            size: 64, color: AppColors.primary),
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: AppColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadCertificate,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildCertificateView(),
    );
  }

  Widget _buildCertificateView() {
    final cert = _certificate ?? {};
    final childName = cert['child_name']?.toString() ?? 'Student';
    final courseName = cert['course_name']?.toString() ?? 'Course';
    final teacherName = cert['teacher_name']?.toString() ?? 'Teacher';
    final branchName = cert['branch_name']?.toString() ?? 'Pingoo College';
    final code = cert['certificate_code']?.toString() ?? '-';

    final issuedOnRaw = cert['issued_on']?.toString();
    final issuedOn = DateTime.tryParse(issuedOnRaw ?? '');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Congratulations',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$childName has successfully completed',
            style: const TextStyle(color: AppColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 460),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE8A13A), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.workspace_premium,
                    color: Color(0xFFE8A13A), size: 42),
                const SizedBox(height: 8),
                const Text(
                  'Pingoo College',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'CERTIFICATE OF COMPLETION',
                  style: TextStyle(
                    letterSpacing: 1,
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Presented to',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(
                  childName,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'for successfully completing',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(
                  courseName,
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _MetaTile(
                        title: 'Teacher',
                        value: teacherName,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MetaTile(
                        title: 'Issued On',
                        value: issuedOn != null
                            ? DateFormatters.formatDate(issuedOn)
                            : (issuedOnRaw ?? '-'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _MetaTile(
                  title: 'Branch',
                  value: branchName,
                ),
                const SizedBox(height: 8),
                _MetaTile(
                  title: 'Certificate Code',
                  value: code,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _copyCertificateCode,
              icon: const Icon(Icons.download_outlined),
              label: const Text('Copy Certificate Code'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaTile extends StatelessWidget {
  final String title;
  final String value;

  const _MetaTile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
