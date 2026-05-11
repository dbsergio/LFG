package com.lfg.lfg.services;

import com.lfg.lfg.models.ChatRoom;
import com.lfg.lfg.models.Match;
import com.lfg.lfg.repositories.ChatRoomRepository;
import com.lfg.lfg.repositories.MatchRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Arrays;
import java.util.List;

@Service
@RequiredArgsConstructor
public class MatchService {

    private final MatchRepository matchRepository;
    private final ChatRoomRepository chatRoomRepository;

    public List<Match> findAllActive() {
        return matchRepository.findByActiveTrue();
    }

    public List<Match> findByGame(String game) {
        return matchRepository.findByGameAndActiveTrue(game);
    }

    public Match createMatch(Match match) {
        match.setActive(true);
        if (match.getCurrentPlayers() == 0) match.setCurrentPlayers(1);
        return matchRepository.save(match);
    }

    public Match joinMatch(String matchId, String userId) {
        return matchRepository.findById(matchId).map(match -> {
            if (match.getCurrentPlayers() < match.getMaxPlayers()) {
                match.setCurrentPlayers(match.getCurrentPlayers() + 1);
                Match updatedMatch = matchRepository.save(match);
                
                // Create a ChatRoom for this interaction
                ChatRoom chatRoom = ChatRoom.builder()
                        .participants(Arrays.asList(match.getCreatorId(), userId))
                        .matchId(matchId)
                        .build();
                chatRoomRepository.save(chatRoom);
                
                return updatedMatch;
            }
            throw new RuntimeException("Match is full");
        }).orElseThrow(() -> new RuntimeException("Match not found"));
    }

    public void deleteMatch(String id) {
        matchRepository.deleteById(id);
    }
}
