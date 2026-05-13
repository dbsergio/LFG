package com.lfg.lfg.repositories;

import com.lfg.lfg.models.ChatRoom;
import org.springframework.data.mongodb.repository.MongoRepository;
import java.util.List;
import java.util.Optional;

public interface ChatRoomRepository extends MongoRepository<ChatRoom, String> {
    List<ChatRoom> findByParticipantsContaining(String userId);
    Optional<ChatRoom> findByMatchId(String matchId);
}
