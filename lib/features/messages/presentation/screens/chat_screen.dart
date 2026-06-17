import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Chat Screen
class ChatScreen extends StatefulWidget {
  final int teacherId;

  const ChatScreen({super.key, required this.teacherId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ApiClient _apiClient = ApiClient();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> _messages = [];
  Map<String, dynamic>? _threadUser;
  bool _isLoading = true;
  bool _isSending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadThread();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadThread() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final role = context.read<AuthProvider>().user?.role;
      final endpoint = role == 'teacher'
          ? '${ApiConstants.messages}/parent/${widget.teacherId}'
          : '${ApiConstants.messages}/teacher/${widget.teacherId}';

      final response = await _apiClient.get(endpoint);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        setState(() {
          _error = data['error']?.toString() ?? 'Failed to load messages';
          _isLoading = false;
        });
        return;
      }

      final userKey = role == 'teacher' ? 'parent' : 'teacher';
      final rawMessages = (data['messages'] as List?) ?? [];

      setState(() {
        _threadUser = data[userKey] as Map<String, dynamic>?;
        _messages = rawMessages
            .map((item) =>
                Map<String, dynamic>.from(item as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });

      _scrollToBottom();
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

  Future<void> _sendMessage() async {
    final content = _controller.text.trim();
    if (content.isEmpty || _isSending) return;

    setState(() => _isSending = true);

    try {
      final role = context.read<AuthProvider>().user?.role;
      final endpoint = role == 'teacher'
          ? '${ApiConstants.messages}/parent/${widget.teacherId}'
          : '${ApiConstants.messages}/teacher/${widget.teacherId}';

      final response =
          await _apiClient.post(endpoint, data: {'content': content});
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        _controller.clear();
        await _loadThread();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(data['error']?.toString() ?? 'Failed to send message')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  bool _isFromMe(Map<String, dynamic> message, String? role) {
    final isFromParent = message['is_from_parent'] == true;
    if (role == 'teacher') {
      return !isFromParent;
    }
    return isFromParent;
  }

  @override
  Widget build(BuildContext context) {
    final role = context.read<AuthProvider>().user?.role;
    final title = _threadUser?['full_name']?.toString() ?? 'Chat';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildBody(role),
          ),
          _buildComposer(),
        ],
      ),
    );
  }

  Widget _buildBody(String? role) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadThread,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_messages.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: AppColors.primary),
            SizedBox(height: 16),
            Text('No messages yet', style: AppTheme.fredokaMedium),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final isMe = _isFromMe(message, role);
        final createdAt = DateTime.tryParse(
          message['created_at']?.toString() ?? '',
        );

        return Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isMe ? AppColors.primary : AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(
                  message['content']?.toString() ?? '',
                  style: TextStyle(
                    color: isMe ? Colors.white : AppColors.onSurface,
                  ),
                ),
                if (createdAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    DateFormatters.formatDateTime(createdAt),
                    style: TextStyle(
                      fontSize: 10,
                      color: isMe ? Colors.white70 : AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildComposer() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Type your message',
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: _isSending ? null : _sendMessage,
              icon: const Icon(Icons.send, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
