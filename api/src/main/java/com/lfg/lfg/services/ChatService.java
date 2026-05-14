package com.lfg.lfg.services;

import com.lfg.lfg.models.ChatRoom;
import com.lfg.lfg.models.ChatRoomDTO;
import com.lfg.lfg.models.Message;
import com.lfg.lfg.models.Match;
import com.lfg.lfg.models.User;
import com.lfg.lfg.repositories.ChatRoomRepository;
import com.lfg.lfg.repositories.MatchRepository;
import com.lfg.lfg.repositories.MessageRepository;
import com.lfg.lfg.repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ChatService {

    private final ChatRoomRepository chatRoomRepository;
    private final MessageRepository messageRepository;
    private final UserRepository userRepository;
    private final MatchRepository matchRepository;

    public ChatRoom createChatRoom(ChatRoom chatRoom) {
        return chatRoomRepository.save(chatRoom);
    }

    public List<ChatRoomDTO> getUserChats(String userId) {
        List<ChatRoom> rooms = chatRoomRepository.findByParticipantsContaining(userId);
        
        return rooms.stream().map(room -> {
            // Get participant usernames
            List<User> users = userRepository.findByIdIn(room.getParticipants());
            Map<String, String> names = users.stream()
                    .collect(Collectors.toMap(User::getId, User::getUsername));
            
            String matchCreatorId = null;
            String roomName = "Chat de Juego";

            if (room.getMatchId() != null) {
                Optional<Match> match = matchRepository.findById(room.getMatchId());
                if (match.isPresent()) {
                    roomName = match.get().getGame();
                    matchCreatorId = match.get().getCreatorId();
                } else {
                    roomName = "Partida LFG";
                }
            } else {
                // If private chat, name is the other person's name
                roomName = names.entrySet().stream()
                        .filter(e -> !e.getKey().equals(userId))
                        .map(Map.Entry::getValue)
                        .findFirst()
                        .orElse("Gamer Partner");
            }

            ChatRoomDTO dto = ChatRoomDTO.builder()
                    .id(room.getId())
                    .roomName(roomName)
                    .participants(room.getParticipants())
                    .participantNames(names)
                    .matchId(room.getMatchId())
                    .matchCreatorId(matchCreatorId)
                    .build();
            return dto;
        }).collect(Collectors.toList());
    }

    public Message sendMessage(Message message) {
        message.setTimestamp(LocalDateTime.now());
        return messageRepository.save(message);
    }

    public List<Message> getChatMessages(String chatRoomId) {
        return messageRepository.findByChatRoomIdOrderByTimestampAsc(chatRoomId);
    }
}
