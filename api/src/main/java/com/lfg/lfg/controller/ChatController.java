package com.lfg.lfg.controller;

import com.lfg.lfg.models.ChatRoom;
import com.lfg.lfg.models.ChatRoomDTO;
import com.lfg.lfg.models.Message;
import com.lfg.lfg.services.ChatService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/chats")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class ChatController {

    private final ChatService chatService;

    @PostMapping("/rooms")
    public ResponseEntity<ChatRoom> createRoom(@RequestBody ChatRoom chatRoom) {
        return ResponseEntity.ok(chatService.createChatRoom(chatRoom));
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<List<ChatRoomDTO>> getUserChats(@PathVariable String userId) {
        return ResponseEntity.ok(chatService.getUserChats(userId));
    }

    @PostMapping("/messages")
    public ResponseEntity<Message> sendMessage(@RequestBody Message message) {
        return ResponseEntity.ok(chatService.sendMessage(message));
    }

    @GetMapping("/{roomId}/messages")
    public ResponseEntity<List<Message>> getMessages(@PathVariable String roomId) {
        return ResponseEntity.ok(chatService.getChatMessages(roomId));
    }
}
