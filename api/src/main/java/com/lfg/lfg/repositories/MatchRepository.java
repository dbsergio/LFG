package com.lfg.lfg.repositories;

import com.lfg.lfg.models.Match;
import org.springframework.data.mongodb.repository.MongoRepository;
import java.util.List;

public interface MatchRepository extends MongoRepository<Match, String> {
    List<Match> findByGameAndActiveTrue(String game);
    List<Match> findByActiveTrue();

    @org.springframework.data.mongodb.repository.Query("{ 'participantIds': ?0 }")
    List<Match> findByParticipantIdsContaining(String userId);
}
