import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import '../models/chat_message.dart';
import '../../../core/providers/auth_provider.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('group_chat');
  StreamSubscription<DatabaseEvent>? _subscription;
  StreamSubscription<User?>? _authSub;
  String? _lastError;
  int _unreadCount = 0;
  bool _isChatOpen = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  int get unreadCount => _unreadCount;
  String? get lastError => _lastError;

  ChatProvider() {
    // Firebase refuse la lecture tant que l'utilisateur n'est pas connecte :
    // on (re)demarre l'ecoute a chaque connexion, on l'arrete a la deconnexion.
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      _subscription?.cancel();
      _subscription = null;
      if (user != null) {
        _startListening();
      } else {
        _messages.clear();
        _unreadCount = 0;
        notifyListeners();
      }
    });
  }

  void _startListening() {
    _subscription = _dbRef.orderByChild('timestamp').onValue.listen((event) {
      _lastError = null;
      if (event.snapshot.value == null) {
        _messages.clear();
        notifyListeners();
        return;
      }

      final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
      final List<ChatMessage> newMessages = [];

      data.forEach((key, value) {
        newMessages.add(ChatMessage.fromJson(key.toString(), Map<dynamic, dynamic>.from(value)));
      });

      // Trier par timestamp
      newMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      // Vérifier les nouveaux messages
      if (_messages.isNotEmpty && newMessages.length > _messages.length && !_isChatOpen) {
        // Nouveaux messages reçus pendant que le chat est fermé
        _unreadCount += (newMessages.length - _messages.length);
      }

      _messages.clear();
      _messages.addAll(newMessages);
      notifyListeners();
    }, onError: (Object e) {
      _lastError = e is FirebaseException ? (e.code) : e.toString();
      debugPrint('[CHAT] Erreur Firebase : $e');
      notifyListeners();
    });
  }

  void setChatOpen(bool isOpen) {
    _isChatOpen = isOpen;
    if (isOpen) {
      _unreadCount = 0;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String content, AuthProvider auth) async {
    final newMsgRef = _dbRef.push();
    final message = ChatMessage(
      id: newMsgRef.key!,
      content: content,
      type: MessageType.technician,
      timestamp: DateTime.now(),
      senderName: auth.userName, // Prendre le vrai nom du technicien connecté
    );

    await newMsgRef.set(message.toJson());
  }
  
  // Cette méthode sera appelée par AlertsProvider pour envoyer une alerte IA
  Future<void> sendSystemAlert(String content) async {
    final newMsgRef = _dbRef.push();
    final message = ChatMessage(
      id: newMsgRef.key!,
      content: content,
      type: MessageType.ai,
      timestamp: DateTime.now(),
      senderName: 'NanoEdge AI',
    );

    await newMsgRef.set(message.toJson());
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
