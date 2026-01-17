import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../controllers/messaging_controller.dart';
import '../widgets/message_list_widget.dart';
import '../widgets/message_input_widget.dart';

/// MessagingHomePage - Main messaging interface
/// Adaptive UI for iOS, macOS, iPad, and other platforms
class MessagingHomePage extends StatefulWidget {
  const MessagingHomePage({super.key});

  @override
  State<MessagingHomePage> createState() => _MessagingHomePageState();
}

class _MessagingHomePageState extends State<MessagingHomePage> {
  late final MessagingController _controller;
  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = MessagingController();
    _initializeController();
  }

  Future<void> _initializeController() async {
    await _controller.initialize();
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }

    // Listen to loading state
    _controller.loadingStream.listen((loading) {
      if (mounted) {
        setState(() {
          _isLoading = loading;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isApplePlatform {
    try {
      return Platform.isIOS || Platform.isMacOS;
    } catch (_) {
      return false;
    }
  }

  bool get _isMacOS {
    try {
      return Platform.isMacOS;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return _buildLoadingScreen();
    }

    // Use Cupertino style for iOS/macOS
    if (_isApplePlatform) {
      return _buildCupertinoUI();
    }

    return _buildMaterialUI();
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Loading messages...',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialUI() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fluxor Messaging'),
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _showOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          // Loading indicator
          if (_isLoading)
            LinearProgressIndicator(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),

          // Message list
          Expanded(
            child: MessageListWidget(
              messagesStream: _controller.messagesStream,
              initialMessages: _controller.messages,
            ),
          ),

          // Input area
          MessageInputWidget(
            onSendMessage: _controller.sendMessage,
            onImagePressed: _selectImage,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildCupertinoUI() {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Fluxor Messaging'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.ellipsis_circle),
          onPressed: _showCupertinoOptions,
        ),
        backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Loading indicator
            if (_isLoading)
              const LinearProgressIndicator(),

            // Message list
            Expanded(
              child: MessageListWidget(
                messagesStream: _controller.messagesStream,
                initialMessages: _controller.messages,
              ),
            ),

            // Input area
            _buildCupertinoInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildCupertinoInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 8,
        bottom: 8 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        border: Border(
          top: BorderSide(
            color: CupertinoColors.separator.resolveFrom(context),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CupertinoButton(
            padding: const EdgeInsets.all(8),
            onPressed: _isLoading ? null : _selectImage,
            child: Icon(
              CupertinoIcons.photo,
              color: CupertinoColors.activeBlue.resolveFrom(context),
            ),
          ),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: CupertinoColors.systemGrey6.resolveFrom(context),
                borderRadius: BorderRadius.circular(20),
              ),
              child: CupertinoTextField(
                placeholder: 'Type a message...',
                maxLines: null,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: null,
                enabled: !_isLoading,
                onSubmitted: (text) {
                  if (text.trim().isNotEmpty) {
                    _controller.sendMessage(text);
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CupertinoActivityIndicator(),
            )
          else
            CupertinoButton(
              padding: const EdgeInsets.all(8),
              onPressed: null, // Will be connected to text field
              child: Icon(
                CupertinoIcons.arrow_up_circle_fill,
                size: 32,
                color: CupertinoColors.activeBlue.resolveFrom(context),
              ),
            ),
        ],
      ),
    );
  }

  void _selectImage() {
    // Show image picker dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image'),
        content: const Text(
          'Image picker functionality will be available when running on a real device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Search messages'),
              onTap: () {
                Navigator.pop(context);
                _showSearchDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Clear all messages',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _confirmClearMessages();
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About'),
              onTap: () {
                Navigator.pop(context);
                _showAboutDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCupertinoOptions() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showSearchDialog();
            },
            child: const Text('Search messages'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _confirmClearMessages();
            },
            child: const Text('Clear all messages'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              _showAboutDialog();
            },
            child: const Text('About'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final searchController = TextEditingController();
        return AlertDialog(
          title: const Text('Search Messages'),
          content: TextField(
            controller: searchController,
            decoration: const InputDecoration(
              hintText: 'Enter search term...',
              prefixIcon: Icon(Icons.search),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final query = searchController.text.trim();
                if (query.isNotEmpty) {
                  final results = _controller.searchMessages(query);
                  Navigator.pop(context);
                  _showSearchResults(query, results);
                }
              },
              child: const Text('Search'),
            ),
          ],
        );
      },
    );
  }

  void _showSearchResults(String query, List results) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Results for "$query"'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: results.isEmpty
              ? const Center(child: Text('No messages found'))
              : ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final message = results[index];
                    return ListTile(
                      title: Text(
                        message.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(message.isSent ? 'Sent' : 'Received'),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _confirmClearMessages() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Messages'),
        content: const Text(
          'Are you sure you want to delete all messages? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              _controller.clearMessages();
            },
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Fluxor Messaging',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.message,
        size: 48,
        color: Colors.blue,
      ),
      children: [
        const Text(
          'A cross-platform messaging app built with Flutter.',
        ),
        const SizedBox(height: 8),
        const Text(
          'Supports iOS, macOS, iPad, and Android.',
        ),
      ],
    );
  }
}
