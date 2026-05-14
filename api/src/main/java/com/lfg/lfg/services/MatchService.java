package com.lfg.lfg.services;

import com.lfg.lfg.models.ChatRoom;
import com.lfg.lfg.models.Match;
import com.lfg.lfg.repositories.ChatRoomRepository;
import com.lfg.lfg.repositories.MatchRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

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
        if (match.getParticipantIds() == null) {
            match.setParticipantIds(new ArrayList<>(Arrays.asList(match.getCreatorId())));
        }
        return matchRepository.save(match);
    }

    public Match joinMatch(String matchId, String userId) {
        return matchRepository.findById(matchId).map(match -> {
            if (match.getParticipantIds() == null) {
                match.setParticipantIds(new ArrayList<>(Arrays.asList(match.getCreatorId())));
            }

            if (match.getParticipantIds().contains(userId)) {
                return match; // User already in match
            }

            if (match.getParticipantIds().size() < match.getMaxPlayers()) {
                match.getParticipantIds().add(userId);
                Match updatedMatch = matchRepository.save(match);
                
                // Find or Create a shared ChatRoom for this match
                ChatRoom chatRoom = chatRoomRepository.findByMatchId(matchId)
                        .orElseGet(() -> ChatRoom.builder()
                                .participants(new ArrayList<>(Arrays.asList(match.getCreatorId())))
                                .matchId(matchId)
                                .build());
                
                if (!chatRoom.getParticipants().contains(userId)) {
                    chatRoom.getParticipants().add(userId);
                    chatRoomRepository.save(chatRoom);
                }
                
                return updatedMatch;
            }
            throw new RuntimeException("Match is full");
        }).orElseThrow(() -> new RuntimeException("Match not found"));
    }

    public void deleteMatch(String id) {
        matchRepository.deleteById(id);
    }

    public List<Match> getMatchHistory(String userId) {
        List<Match> history = matchRepository.findByParticipantIdsContaining(userId);
        System.out.println(">>> [HISTORY] Buscando para " + userId + " - Encontrados: " + history.size());
        return history;
    }

    public Match finishMatch(String id) {
        return matchRepository.findById(id).map(match -> {
            match.setStatus("FINISHED");
            match.setActive(false);
            return matchRepository.save(match);
        }).orElseThrow(() -> new RuntimeException("Match not found"));
    }
}
