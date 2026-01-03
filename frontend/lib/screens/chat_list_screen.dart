import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';
import '../services/preferences_service.dart'; // ✅ NEW: Import PreferencesService
import '../utils/snackbar_helper.dart';
import 'chatbot_screen.dart';

class ChatListScreen extends StatefulWidget {
  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _chatService = ChatService();
  List<Chat> _chats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    try {
      final chats = await _chatService.fetchChats();
      setState(() {
        _chats = chats;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading chats: $e");
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        showCustomSnackBar(context, "Failed to load chats");
      }
    }
  }

  Future<void> _createNewChat() async {
    try {
      // ✅ Get the saved LLM preference
      final llmProvider = PreferencesService.getDefaultLLMProvider();
      
      final newChat = await _chatService.createChat(
        title: "New Chat",
        llmProvider: llmProvider, // ✅ Use saved preference
      );
      
      // Navigate to chatbot screen with the new chat
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatbotScreen(chatId: newChat.id),
          ),
        ).then((_) => _loadChats()); // Reload chats when returning
      }
    } catch (e) {
      debugPrint("Error creating chat: $e");
      if (mounted) {
        showCustomSnackBar(context, "Failed to create new chat");
      }
    }
  }

  Future<void> _deleteChat(int chatId) async {
    try {
      await _chatService.deleteChat(chatId);
      _loadChats(); // Reload the list
      if (mounted) {
        showCustomSnackBar(context, "Chat deleted successfully");
      }
    } catch (e) {
      debugPrint("Error deleting chat: $e");
      if (mounted) {
        showCustomSnackBar(context, "Failed to delete chat");
      }
    }
  }

  void _showDeleteConfirmation(Chat chat) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete Chat?"),
          content: Text("Are you sure you want to delete '${chat.title}'? This action cannot be undone."),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text("Delete", style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteChat(chat.id);
              },
            ),
          ],
        );
      },
    );
  }

  void _showEditTitleDialog(Chat chat) {
    final TextEditingController controller = TextEditingController(text: chat.title);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Edit Chat Title"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: "Enter new title",
              border: OutlineInputBorder(),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text("Save"),
              onPressed: () async {
                final newTitle = controller.text.trim();
                if (newTitle.isNotEmpty) {
                  try {
                    await _chatService.updateChatTitle(chat.id, newTitle);
                    Navigator.of(context).pop();
                    _loadChats();
                    if (mounted) {
                      showCustomSnackBar(context, "Title updated successfully");
                    }
                  } catch (e) {
                    debugPrint("Error updating title: $e");
                    if (mounted) {
                      showCustomSnackBar(context, "Failed to update title");
                    }
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildChatTile(Chat chat) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: theme.primaryColor.withOpacity(0.2),
          child: Icon(
            Icons.chat_bubble_outline,
            color: theme.primaryColor,
          ),
        ),
        title: Text(
          chat.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              _formatDate(chat.updatedAt),
              style: TextStyle(fontSize: 12),
            ),
            if (chat.interactionCount != null && chat.interactionCount! > 0)
              Text(
                "${chat.interactionCount} messages",
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showEditTitleDialog(chat);
            } else if (value == 'delete') {
              _showDeleteConfirmation(chat);
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Edit Title'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatbotScreen(chatId: chat.id),
            ),
          ).then((_) => _loadChats()); // Reload when returning
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return "Today ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
    } else if (difference.inDays == 1) {
      return "Yesterday";
    } else if (difference.inDays < 7) {
      return "${difference.inDays} days ago";
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        elevation: 4,
        title: Text(
          "My Chats",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _chats.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 80,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "No chats yet",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Tap the + button to start a new chat",
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadChats,
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    itemCount: _chats.length,
                    itemBuilder: (context, index) {
                      return _buildChatTile(_chats[index]);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNewChat,
        backgroundColor: theme.primaryColor,
        child: Icon(Icons.add, color: Colors.white),
        tooltip: "New Chat",
      ),
    );
  }
}
