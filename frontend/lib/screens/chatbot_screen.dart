import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer';

import '../config/config.dart';
import '../services/token_service.dart';
import '../models/interaction_model.dart';
import '../services/interaction_service.dart';
import '../utils/snackbar_helper.dart';
import '../services/preferences_service.dart'; // ✅ NEW
import 'chat_list_screen.dart';

class ChatbotScreen extends StatefulWidget {
  final int? chatId;  // ✅ NEW: Optional chat ID

  const ChatbotScreen({Key? key, this.chatId}) : super(key: key);

  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final List<Interaction> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final InteractionService _interactionService = InteractionService();
  bool _isLoading = true;
  int? _currentChatId;  // ✅ NEW: Track current chat ID

  @override
  void initState() {
    super.initState();
    _currentChatId = widget.chatId;  // ✅ NEW: Initialize with provided chat ID
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      // Fetches messages from the backend for this specific chat
      final List<Interaction> history = await _interactionService.fetchInteractions(
        chatId: _currentChatId
      );

      // Clear the existing messages to prevent duplicates on hot reload.
      _messages.clear();

      // Format the history into a single list of user and AI messages.
      // The history is already in reverse chronological order, so no need to reverse again.
      List<Interaction> formattedHistory = [];
      for (var interaction in history) {
        // Add the AI's response
        formattedHistory.add(Interaction(
          sender: 'ai',
          symptomInput: interaction.symptomInput,
          aiResponse: interaction.aiResponse,
          aiDiagnosis: interaction.aiDiagnosis,
          aiSpecialty: interaction.aiSpecialty,
          aiMedication: interaction.aiMedication,
          aiConclusion: interaction.aiConclusion,
          hasConclusion: interaction.hasConclusion,
        ));

        // Add the user's message
        formattedHistory.add(Interaction(
          sender: 'user',
          symptomInput: interaction.symptomInput,
          aiResponse: interaction.aiResponse,
        ));
      }

      setState(() {
        // Add the formatted history to the messages list
        _messages.addAll(formattedHistory);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading history: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _sendMessage() async {
    String userText = _controller.text.trim();
    if (userText.isEmpty) return;

    // Add the user's message immediately for an instant feel.
    setState(() {
      _messages.insert(0, Interaction(sender: 'user', symptomInput: userText, aiResponse: ''));
    });
    _controller.clear();

    // ✅ Add a temporary "typing" message
    final typingIndicator = Interaction(sender: 'ai', symptomInput: 'typing_indicator', aiResponse: '...');
    setState(() {
      _messages.insert(0, typingIndicator);
    });

    try {
      // ✅ Get the saved LLM preference
      final llmProvider = PreferencesService.getDefaultLLMProvider();
      
      final newInteraction = await _interactionService.chatWithAI(
        userText,
        chatId: _currentChatId,
        llmProvider: llmProvider, // ✅ Use saved preference
      );
      
      // ✅ NEW: Update current chat ID if this was a new chat
      if (_currentChatId == null && newInteraction.chatId != null) {
        setState(() {
          _currentChatId = newInteraction.chatId;
        });
      }

      // ✅ Remove the typing indicator first
      setState(() {
        _messages.removeWhere((msg) => msg.symptomInput == 'typing_indicator');
      });

      // Then, add the AI's actual response
      setState(() {
        _messages.insert(0, newInteraction);
      });

    } catch (e) {
      debugPrint('Caught an exception: $e');
      // ✅ Make sure to remove the typing indicator on error as well
      setState(() {
        _messages.removeWhere((msg) => msg.symptomInput == 'typing_indicator');
        _messages.insert(0, Interaction(sender: 'ai', symptomInput: 'Error', aiResponse: 'An error occurred.'));
      });
    }
  }

  // The rest of the build methods remain the same
  Widget _buildConclusionCard(Interaction interaction) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      padding: EdgeInsets.all(16),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
      decoration: BoxDecoration(
        color: isDark ? Colors.blueGrey[800] : Colors.blueGrey.shade100,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            interaction.aiConclusion ?? interaction.aiResponse,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          SizedBox(height: 10),
          Divider(color: isDark ? Colors.white38 : Colors.black26),
          _buildInfoRow('Diagnosis:', interaction.aiDiagnosis ?? 'N/A'),
          _buildInfoRow('Specialty:', interaction.aiSpecialty ?? 'N/A'),
          _buildInfoRow('Medication:', interaction.aiMedication ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: TextSpan(
          style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
          children: [
            TextSpan(
              text: label,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: ' $value'),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(Interaction interaction) {
    // ✅ Check for the typing indicator
    if (interaction.symptomInput == 'typing_indicator') {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey[800]
                : Colors.grey.shade200,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(0),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Text(
            '...',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color,
              fontSize: 15,
            ),
          ),
        ),
      );
    }
    bool isUser = interaction.sender == 'user';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (interaction.hasConclusion == true) {
      return Align(
        alignment: Alignment.centerLeft,
        child: _buildConclusionCard(interaction),
      );
    }

    final bubbleColor = isUser
        ? theme.primaryColor
        : isDark
        ? Colors.grey[800]
        : Colors.grey.shade200;

    final textColor = isUser
        ? Colors.white
        : isDark
        ? Colors.white
        : Colors.black87;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 16),
          ),
        ),
        child: Text(
          isUser ? interaction.symptomInput : interaction.aiResponse,
          style: TextStyle(
            color: textColor,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        elevation: 4,
        toolbarHeight: 65,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Icon(Icons.smart_toy_rounded, color: Colors.white),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "HealthBot",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  "Your smart assistant",
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // ✅ NEW: Navigate to chat list
          Tooltip(
            message: "View all chats",
            child: IconButton(
              icon: Icon(Icons.chat_bubble_outline, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ChatListScreen()),
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                reverse: true,
                padding: EdgeInsets.symmetric(vertical: 10),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  return _buildMessage(message);
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 14),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    if (!isDark)
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      )
                  ],
                ),
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textCapitalization: TextCapitalization.sentences,
                        style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                        decoration: InputDecoration(
                          hintText: 'Type your message...',
                          hintStyle: TextStyle(color: isDark ? Colors.white60 : Colors.black54),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.send, color: theme.primaryColor),
                      onPressed: _sendMessage,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}